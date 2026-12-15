# Release workflow

PaperConfetti is a Git-hosted Swift package at
`https://github.com/twhitt14/PaperConfetti.git`. Its product/module is
`PaperConfetti`; SwiftPM derives the dependency identity `paperconfetti` from
that URL. It has no runtime dependencies.

The repository is public. Consumers use a semantic version tag from the GitHub
URL; no package registry or App Store upload is needed. Do not change repository
visibility as part of a release. [Apple's publishing guide](https://developer.apple.com/documentation/xcode/publishing-a-swift-package-with-xcode).

## Publish a version

1. Work on `dev`; inspect the worktree and preserve unrelated changes.
2. Review all tracked files and history for credentials, private app configuration,
   generated artifacts, licensing omissions and unpublished installation URLs.
   Preserve the MIT license and ConfettiSwiftUI notice in the resource bundle.
3. Update the changelog and installation examples for the requested version.
   Package tags are independent of the example app's central 0.1.0 (1) settings;
   do not change app versions just to publish a package.
4. Run `python3 tools/ci.py full` locally on the intended revision before
   pushing `dev`. Require the **Pinned Xcode** check for that exact commit.
   Pushes to `dev` and pull requests run `check` on the pinned toolchain.
5. Integrate `dev` into `main` with `mergemain`. Confirm local and remote
   branches agree and the worktree is clean. Require the full `main` check
   including both simulator benchmark protocols.
6. Create an annotated semantic version tag such as `1.1.0` on that verified
   commit, then push the tag. Never move an already-published version tag.
7. Wait for tag CI. It runs the core tests and installs the exact published tag
   in a fresh SwiftPM consumer, builds the iOS quick start in Release, checks
   both bundled resources and verifies the downloaded commit matches HEAD.
   To repeat locally, check out the exact tagged commit and run
   `python3 tools/ci.py tag --tag 1.1.0` with the published version.
8. Publish GitHub release notes describing features, requirements, actual
   validation and limitations. Verify the release points to the intended tag.

## What happens if a check fails

The Mac job has a 40-minute limit. GitHub retains evidence for seven days.
All tokens are read-only. No workflow creates a tag or release. The simulator
startup command retries one recognized service failure once. Builds, failed
assertions, timeouts, missing toolchains and configuration errors stop the run.

When GitHub reports that a push never received a Mac, **Recover unavailable
Mac** checks the first attempt, empty runner and steps, exact allocation error
and current branch or tag. It validates that same commit once in a separate
run. The original check stays visible. Confirm the recovery run's source
SHA and actual validation job succeeded. A skipped recovery is no evidence
of a pass. If a branch rule requires a green check on the original run,
rerun the original in Actions. There is no automatic recovery for PRs,
manual runs, superseded revisions, user cancellations or billing problems.

## Device validation and public discoverability

Simulator and CI tests establish behavior and compatibility for the tested
runtimes. They do not establish physical-device GPU/FPS or energy performance.
Before making device-performance claims, profile representative 60 Hz and 120 Hz
iPhones and an older supported device/OS with Instruments. Check rapid repeat and
cancel, background/resume, Reduce Motion, touch-through scrolling and cleanup.
Record these as device results separately from simulator measurements.

The public package uses `.spi.yml` for Swift Package Index documentation builds.
After release, check the index for the new version and its documentation; indexing
is separate from whether SwiftPM can resolve the Git tag.
Wordie's package dependency is a separate app change; a PaperConfetti release
does not change or deploy Wordie or any other application.

## CI configuration references

- [GitHub's Swift workflow guidance](https://docs.github.com/en/actions/tutorials/build-and-test-code/swift)
- [GitHub's Xcode 27 runner](https://blog.github.com/changelog/2026-10-15-xcode-27-runner-image-generally-available/)
- [Installed Xcode versions and builds](https://github.com/actions/runner-images/blob/main/images/macos/xcode-27-arm64-Readme.md)
