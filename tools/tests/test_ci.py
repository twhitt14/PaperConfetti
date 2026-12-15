import contextlib
import io
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import textwrap
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import ci
import validate


class PolicyTests(unittest.TestCase):
    def test_pin_matches_exact_build_and_docs(self):
        version, build = ci.PIN
        self.assertIn(f'Xcode {version} ({build})', (ci.ROOT / 'README.md').read_text())
        with contextlib.redirect_stdout(io.StringIO()), patch.dict(os.environ), \
                patch('ci.subprocess.check_output') as read:
            read.return_value = f'Xcode {version}\nBuild version {build}\n'
            ci.select_xcode(*ci.PIN)
            read.return_value = f'Xcode {version}\nBuild version {build}a\n'
            with self.assertRaisesRegex(SystemExit, 'Expected'):
                ci.select_xcode(*ci.PIN)
            with self.assertRaises(SystemExit):
                ci.select_xcode('latest', build)

    def test_candidate_only_runs_full_and_first_failure_stops(self):
        with patch.object(ci, 'select_xcode') as select, patch('ci.subprocess.run') as run:
            with patch.object(sys, 'argv', ['ci.py', 'quick', '--candidate', '27.3', '27C1']):
                with contextlib.redirect_stderr(io.StringIO()), self.assertRaises(SystemExit):
                    ci.main()
            select.assert_not_called()
            run.side_effect = subprocess.CalledProcessError(1, 'test')
            with patch.object(sys, 'argv', ['ci.py', 'full', '--candidate', '27.3', '27C1']):
                with contextlib.redirect_stdout(io.StringIO()), self.assertRaises(subprocess.CalledProcessError):
                    ci.main()
            select.assert_called_once_with('27.3', '27C1')
            self.assertEqual(run.call_count, 1)

    def test_smoke_runs_each_scenario_suite_and_shared_interactions_once(self):
        quick = list(ci.commands('quick'))
        check = list(ci.commands('check'))
        full = list(ci.commands('full'))
        self.assertEqual(quick[0], ['swift', 'test'])
        self.assertEqual(check[0][1:], ['tools/validate.py'])
        self.assertEqual(full[:len(check)], check)
        self.assertEqual([step[1:] for step in full[len(check):]], [
            ['tools/profile.py', '--simulator-smoke'],
            ['tools/compare.py', '--simulator-smoke', '--scenarios-only']])
        self.assertEqual(list(ci.commands('tag')), [['swift', 'test']])

    def test_workflow_routes_branches_tags_and_manual_candidates(self):
        workflow = (ci.ROOT / '.github/workflows/ci.yml').read_text()
        step = workflow.split('shell: bash\n        run: |\n')[1].split('\n      - name:')[0]
        # Run the workflow switch with a stand-in for Python. No builds or downloads.
        script = 'set -eu\nfunction python3() { echo "$@"; }\n' + textwrap.dedent(step)
        for event, ref, version, build, expected in [
            ('push', 'refs/heads/dev', '', '', 'check'),
            ('pull_request', 'refs/pull/7/merge', '', '', 'check'),
            ('push', 'refs/heads/main', '', '', 'full'),
            ('push', 'refs/tags/1.1.0', '', '', 'tag --tag 1.1.0'),
            ('workflow_dispatch', 'refs/heads/dev', '', '', 'full'),
            ('workflow_dispatch', 'refs/heads/dev', '27.3', '27C1', 'full --candidate 27.3 27C1'),
            ('workflow_run', 'refs/heads/dev', '', '', 'check'),
            ('workflow_run', 'refs/tags/1.1.0', '', '', 'tag --tag 1.1.0'),
        ]:
            with self.subTest(event=event, ref=ref, version=version):
                env = dict(GITHUB_EVENT_NAME=event, SOURCE_REF=ref,
                           CANDIDATE_VERSION=version, CANDIDATE_BUILD=build)
                actual = subprocess.check_output(['/bin/bash', '-c', script], env=env, text=True)
                self.assertEqual(actual.strip(), 'tools/ci.py ' + expected)

    def test_tag_rejects_ranges_and_wrong_commit(self):
        with self.assertRaises(SystemExit):
            ci.verify_install('1.x')
        with tempfile.TemporaryDirectory() as temp, patch.object(ci, 'ROOT', Path(temp)), \
                patch('ci.shutil.copyfile'), patch('ci.command'), \
                patch('ci.subprocess.check_output', side_effect=['other', 'expected']), \
                self.assertRaisesRegex(SystemExit, 'not the tested commit'):
            ci.verify_install('1.1.0')

    def test_strict_swift_gate_cannot_be_skipped(self):
        with patch('validate.subprocess.check_output', return_value='Apple Swift version 5.9'), \
                self.assertRaisesRegex(SystemExit, 'Swift 6 compiler'):
            validate.compile_examples(None)

    def test_boot_only_retries_a_service_outage_once(self):
        failed = subprocess.CompletedProcess([], 1, 'CoreSimulatorService connection became invalid')
        ok = subprocess.CompletedProcess([], 0, '')
        with contextlib.redirect_stdout(io.StringIO()), patch('validate.time.sleep'), \
                patch('validate.subprocess.run') as run:
            run.side_effect = [failed, ok]
            validate.boot_simulator('phone')
            self.assertEqual(run.call_count, 2)
            run.reset_mock()
            run.side_effect = [failed, failed, ok]
            with self.assertRaises(SystemExit):
                validate.boot_simulator('phone')
            self.assertEqual(run.call_count, 2)
            run.reset_mock()
            run.side_effect = [subprocess.CompletedProcess([], 1, 'invalid device'), ok]
            with self.assertRaises(SystemExit):
                validate.boot_simulator('phone')
            self.assertEqual(run.call_count, 1)


class RecoveryTests(unittest.TestCase):
    def setUp(self):
        # Execute the actual allocation check offline. No network or GitHub credentials.
        workflow = (ci.ROOT / '.github/workflows/recover.yml').read_text()
        code = workflow.split('shell: python\n        run: |\n')[1].split('\n  retry:')[0]
        self.code = textwrap.dedent(code)
        self.job = dict(id=17, name='Pinned Xcode', runner_name='', steps=[], conclusion='cancelled')
        self.reason = 'The job was not acquired by Runner of type hosted even after multiple attempts'
        self.revision = 'abc'
        self.attempt = 1

    def check(self, branch='dev'):
        def read(args):
            self.assertEqual(args[:2], ['gh', 'api'])
            response = {
                'repos/example/project/actions/runs/42/attempts/1/jobs': {'jobs': [self.job]},
                'repos/example/project/check-runs/17/annotations': [{'message': self.reason}],
                'repos/example/project/commits/refs/heads/dev': {'sha': self.revision},
                'repos/example/project/commits/refs/tags/1.1.0': {'sha': self.revision},
                'repos/example/project/actions/runs/42': {'run_attempt': self.attempt},
            }
            return json.dumps(response[args[2]])
        with tempfile.TemporaryDirectory() as temp:
            event = Path(temp) / 'event'
            output = Path(temp) / 'outputs'
            event.write_text(json.dumps({'workflow_run': dict(id=42, head_branch=branch, head_sha='abc')}))
            with patch.dict(os.environ, GITHUB_REPOSITORY='example/project',
                            GITHUB_EVENT_PATH=str(event), GITHUB_OUTPUT=str(output)), \
                    patch('subprocess.check_output', side_effect=read), contextlib.redirect_stdout(io.StringIO()):
                exec(self.code, {})
            return output.read_text().strip() if output.exists() else ''

    def test_explicit_capacity_error_before_checkout(self):
        self.assertEqual(self.check(), 'ref=refs/heads/dev')
        self.assertEqual(self.check('1.1.0'), 'ref=refs/tags/1.1.0')
        self.assertEqual(self.check('feature'), '')

    def test_no_recovery_after_a_started_job_manual_cancel_or_billing_error(self):
        self.job.update(steps=[{'name': 'Run tests'}], conclusion='failure')
        self.assertEqual(self.check(), '')
        self.job.update(steps=[], runner_name='Hosted Mac')
        self.assertEqual(self.check(), '')
        self.job.update(runner_name='', conclusion='cancelled')
        for self.reason in ['The operation was canceled.', 'XCTest failed', 'Billing error', 'Timed out']:
            self.assertEqual(self.check(), '')

    def test_skip_stale_source_and_manual_reruns(self):
        self.revision = 'new'
        self.assertEqual(self.check(), '')
        self.revision, self.attempt = 'abc', 2
        self.assertEqual(self.check(), '')
