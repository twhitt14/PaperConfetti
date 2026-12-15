#!/usr/bin/env python3
"""PaperConfetti's pinned local and GitHub validation entry point."""
import argparse
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

from validate import ROOT, command, verify_resources

# Promote only after the candidate passes a full independent run.
PIN = ('27.2', '27B52')


def select_xcode(version, build):
    if not re.fullmatch(r'\d+\.\d+(?:\.\d+)?', version) or not re.fullmatch(r'\d+[A-Z]\d+[a-z]?', build):
        raise SystemExit('Specify the exact Xcode version and Apple build number.')
    expected = f'Xcode {version}\nBuild version {build}'
    # GitHub's images and Xcodes.app use different names. Never change xcode-select.
    locations = [f'/Applications/Xcode_{version}.app', f'/Applications/Xcode-{version}.app',
                 f'/Applications/Xcode-{version}.0.app']
    for location in locations:
        developer = Path(location) / 'Contents/Developer'
        if developer.is_dir():
            os.environ['DEVELOPER_DIR'] = str(developer)
            break
    actual = subprocess.check_output(['xcodebuild', '-version'], text=True).strip()
    if actual != expected:
        raise SystemExit(f'Expected {expected}, found {actual}. Install or select the exact tested toolchain.')
    print(actual, flush=True)


def verify_install(tag):
    if not re.fullmatch(r'\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?', tag):
        raise SystemExit('Expected an exact semantic version tag, e.g. 1.1.0.')
    artifacts = ROOT / '.artifacts'
    artifacts.mkdir(exist_ok=True)
    output = Path(tempfile.mkdtemp(prefix='consumer-', dir=artifacts))
    consumer = output / 'SmokeConsumer'
    sources = consumer / 'Sources/SmokeConsumer'
    sources.mkdir(parents=True)
    (consumer / 'Package.swift').write_text(f"""// swift-tools-version: 5.9
import PackageDescription
let package = Package(
    name: "SmokeConsumer",
    platforms: [.iOS(.v16)],
    products: [.library(name: "SmokeConsumer", targets: ["SmokeConsumer"])],
    dependencies: [.package(url: "https://github.com/twhitt14/PaperConfetti.git", exact: "{tag}")],
    targets: [.target(name: "SmokeConsumer", dependencies: [
        .product(name: "PaperConfetti", package: "paperconfetti")
    ])]
)
""")
    shutil.copyfile(ROOT / 'Examples/QuickStart.swift', sources / 'QuickStart.swift')
    packages = output / 'Packages'
    derived = output / 'DerivedData'
    command(['xcodebuild', '-scheme', 'SmokeConsumer', '-configuration', 'Release',
             '-destination', 'generic/platform=iOS Simulator', '-derivedDataPath', str(derived),
             '-disablePackageRepositoryCache', '-clonedSourcePackagesDirPath', str(packages),
             'CODE_SIGNING_ALLOWED=NO', 'build'], output / 'install.log', cwd=consumer)
    git = ['/usr/bin/git', 'rev-parse', 'HEAD']
    resolved = subprocess.check_output(git, cwd=packages / 'checkouts/PaperConfetti', text=True).strip()
    if resolved != subprocess.check_output(git, cwd=ROOT, text=True).strip():
        raise SystemExit(f'Remote tag {tag} resolved to {resolved}, not the tested commit.')
    verify_resources(derived / 'Build/Products/Release-iphonesimulator')
    print(f'Installed PaperConfetti {tag} at {resolved} from GitHub. Evidence in {output}')


def commands(suite):
    python = sys.executable
    if suite in ('quick', 'tag'):
        yield ['swift', 'test']
    else:
        yield [python, 'tools/validate.py']
    if suite != 'tag':
        yield ['swift', 'test', '--package-path', 'Benchmarks']
        yield [python, '-m', 'unittest', 'discover', '-s', 'tools/tests', '-v']
    if suite == 'full':
        yield [python, 'tools/profile.py', '--simulator-smoke']
        yield [python, 'tools/compare.py', '--simulator-smoke', '--scenarios-only']


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('suite', choices=['quick', 'check', 'full', 'tag'])
    parser.add_argument('--candidate', nargs=2, metavar=('VERSION', 'BUILD'))
    parser.add_argument('--tag', help='Published version to install and compare with HEAD')
    args = parser.parse_args()
    if args.candidate and args.suite != 'full':
        parser.error('Candidate toolchains must run the full suite.')
    if (args.suite == 'tag') != (args.tag is not None):
        parser.error('Use tag --tag VERSION for a published release.')
    select_xcode(*(args.candidate or PIN))
    for step in commands(args.suite):
        print('+', *step, flush=True)
        subprocess.run(step, cwd=ROOT, check=True)
    if args.suite == 'tag':
        verify_install(args.tag)


if __name__ == '__main__':
    main()
