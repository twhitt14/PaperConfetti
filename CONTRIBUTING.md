# Contributing

Maintainers develop on `dev`; open pull requests against `dev`. Integrate into
`main` when preparing a release. Keep package releases separate from any app's
App Store version/build number.

## Local checks

Use the same entry point locally and on GitHub. The current pin in
`tools/ci.py` is Xcode 27.2 (27B52). The script checks both values before
building and leaves your system Xcode selection alone. Install the matching
Xcode and a compatible iOS Simulator runtime. No signing account is needed.

| When | Command | Coverage |
| --- | --- | --- |
| Before each push | `python3 tools/ci.py quick` | Swift package and benchmark tests, Python tooling tests |
| Before pushing a package or example change to `dev` | `python3 tools/ci.py check` | All quick checks, Release builds and resources, strict Swift 6 examples targeting iOS 16, iOS tests, example UI, public documentation and DocC |
| Before integration or a release | `python3 tools/ci.py full` | All development checks plus profiling and renderer comparison scenarios with one pass through the shared interaction tests |

A higher level includes the preceding checks. Run only the highest applicable
level. For visual changes, also run `python3 tools/capture-example.py` and
inspect shapes, controls during flight, repeated pops, cancellation and Reduce
Motion. The runner uses only the dedicated **PaperConfetti Example** simulator.
Keep generated reports in `.artifacts/` and out of source control.

## Testing another Xcode release

1. Check [GitHub's available toolchains](https://github.com/actions/runner-images/blob/main/images/macos/xcode-27-arm64-Readme.md).
   Install the candidate and run `python3 tools/ci.py full --candidate VERSION BUILD`,
   substituting both values from `xcodebuild -version`.
2. In Actions, choose **Package and example → Run workflow** on the same
   revision. Enter both candidate fields. An empty pair runs the pinned full
   suite. A candidate has a separate check name and cannot cancel a pinned
   run. For a new major image, test its runner label on a branch first.
3. Keep the existing requirement until the candidate passes locally and on
   GitHub. Record the exact revision, Xcode build and simulator runtime in
   `VALIDATION.md`. Then update `PIN`, the runner label if needed, and
   compatibility documentation together. Run the new pinned checks again.
   Preserve Swift tools 5.9 and iOS 16 throughout the 1.x series.

## Changes to protect

- Keep `confetti.pop()` an event. Repeated identical seeds intentionally repeat.
- Keep the controller free of per-frame published state. A new pop replaces the
  active burst; backgrounding/removal clears work rather than queuing surprises.
- Preserve transparent hit testing, accessibility hiding and Reduce Motion.
- Keep seeded physics deterministic and independent of frame rate. Shapes share
  a base descent speed; each piece has independent timing. Preserve soft blast edges
  and the staged native launch clock, including cancel-before-start safety.
- Keep the package independent of Wordie or any sibling repository. No account,
  Firebase, analytics, network or additional runtime dependency belongs here.
- Preserve attribution and both MIT notices. Add focused regressions for changed
  physics/lifecycle behavior; do not turn simulator metrics into FPS guarantees.

GitHub Actions uses read-only permissions and pinned actions. See the
[release workflow](PUBLISHING.md) for check requirements and failure handling.

## Stable API and documentation

Keep the documented 1.x API source compatible and preserve iOS 16. See the
[compatibility contract](Sources/PaperConfetti/PaperConfetti.docc/Compatibility.md).
Document public symbols, parameters, units, limits, and outcomes in DocC comments.
The validation command rejects undocumented source symbols and DocC warnings,
and compiles the complete guides as strict Swift 6 examples. Retain the privacy
manifest and attribution in the package resource bundle; update declarations if
actual runtime behavior changes.
