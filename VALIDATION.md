# Validation and release review

## Pinned CI policy — December 15, 2026

Local checks used Xcode 27.2 (27B52), Swift 6.4.2 and the dedicated
PaperConfetti Example simulator running iOS 27.2. The package still declares
Swift tools 5.9. Strict Swift 6 examples targeted iOS 16 at compile time.
Runtime coverage here is limited to the installed iOS 27.2 simulator.

- The development check and final quick check passed with 23 core tests,
  12 benchmark planning tests, 49 Python tooling tests, 62 iOS package tests
  and five example interaction tests. Release builds, both packaged resources,
  strict examples, all 108 public source symbols and DocC passed.
- The two additional full-suite protocols ran separately. All 16 benchmark
  interaction tests passed, including real taps during renderer switches and
  the 5,760-slot pixel checks. Both simulator scenario suites completed.
- A fresh iOS consumer resolved the published 1.1.0 tag to
  `78f190bcb81af7e264db5268400368a3315fa538`, built the public quick start
  in Release and verified the privacy manifest and third-party notices.
- Offline tests covered GitHub routing, capacity recovery and refusal to retry
  ordinary failures. Hosted execution of the new workflow remains unverified.
  The pinned image label follows [GitHub's runner announcement](https://blog.github.com/changelog/2026-10-15-xcode-27-runner-image-generally-available/).
  Actionlint 1.7.12 required an exception for this newer label.

Local evidence under `.artifacts/` includes `validation-20261215T214020Z`,
`profile-20261215T213315Z-f80aa5`, `study-20261215T214300Z-5e7ae6`,
`consumer-arpuu31y` and `ci-policy/`. These checks make no device performance
claim.

## 1.0.0 release review — November 6, 2026

The review covered the public API, all runtime source, resources and licensing,
DocC/README examples, tests, profiling fixtures, and publication tooling. The 0.4
API remains source compatible; the compiler symbol comparison found no removed
or changed declarations, and the UIKit decoding initializer is additive.
`ConfettiConfiguration` also gains `Sendable`. The documented 1.x contract
retains iOS 16 and Swift tools 5.9.

The review corrected color-space/pattern cache collisions, source-anchor loss
when a controller changes, UIKit decoding failure, unnecessary unused texture
preparation, extreme finite angle conversion, and invalid preview bounds.
Individual-shape benchmark fixtures now resolve explicit shape names; the former
enum-description lookup no longer worked after 0.4 made shapes a value type.
The texture audit now reconstructs used combinations for the shipping renderer,
with an explicit scope label instead of reporting the whole palette as allocated.

Local evidence uses Xcode 27.2 (27B52), Swift 6.4.2, and the dedicated standard
PaperConfetti Example / iOS 27.2 simulator:

- 19 macOS core tests and 57 iOS package tests passed. New regressions cover
  configuration boundaries, distinct-shape limits, resources, pattern/wide-gamut
  and adaptive colors, shared textures, custom holes, source movement/removal/
  controller replacement, deferred layout, and archive decoding.
- All five example interaction tests passed, including real taps through the
  public UIKit host, cancellation, and background/foreground behavior. The UIKit
  fixture is shared with the benchmark app so its reused tests exercise the same
  route, rather than falling into Visual Review. A repeated run caught a tap
  during the foreground transition; the test now waits for cancellation delivery
  and a hittable control. Five consecutive foreground repetitions then passed.
- Strict Swift 6 code generation targeting iOS 16 passed for the library and four
  complete public-API examples. All 102 authored public symbols have comments;
  DocC passed with warnings treated as errors. A fresh Release simulator app
  embeds byte-identical attribution and privacy resources.
- All 12 benchmark motion tests and 39 Python regression tests passed. The full
  profiling simulator smoke completed and all 16 benchmark interaction/pixel
  tests passed, including all five cannons at 5,760 pieces, delayed commit/replay,
  the negative birth-window control, and all 5,760 requested grid positions.
- Simulator screenshots of a normal burst, custom hearts and the top shower
  were inspected. Input pass-through and accessibility policy have automated
  coverage; screenshots are not frame-delivery measurements.
- A credential-pattern scan of reachable history plus manual source/manifest/
  licensing review found no publication issues. Original attribution is intact,
  the runtime still has no third-party dependencies, and app/example versions
  remain unchanged.

Primary evidence is ignored under `.artifacts/validation-20261106T072054Z/`,
`.artifacts/profile-20261106T072319Z-41f2f0/`, `.artifacts/review-1.0-*.log`,
`.artifacts/review-1.0-api/`, and `.artifacts/captures/`. Earlier failed regression
and harness attempts are retained separately; only the corrected results above
are passes. Hosted dev/main/tag CI and exact-tag fresh-consumer verification are
required separately and linked in the GitHub release.

This is not new physical-device performance profiling or an iOS 16 runtime run.
The README's device results keep their original version/device labels. Swift
Package Index indexing is separate from successful Git-tag resolution; DocC can
also be built locally with Xcode's Product → Build Documentation command.

## 0.4.0 release preflight — November 5, 2026

- Final package validation: `.artifacts/validation-20261106T025636Z/` on Xcode 27.2 / Swift 6.4.2. All 14 macOS core tests, 45 iOS package tests and four example interaction tests passed, along with strict Swift 6 compilation targeting iOS 16, Release builds and DocC. iOS 16 was the compilation minimum, not an installed runtime tested here.
- Added checks cover custom-path identity/complexity and tiny raster sizes, deterministic launch speed and full-width showers, natural shower cleanup, relative origins, pending/replacement outcomes, UIKit input pass-through, and custom-shape/shower interactions.
- The benchmark motion suite passed all 10 tests; profiling-tool Python tests passed all 37 checks. Simulator automation is separate from physical performance profiling.
- Inspected `simctl` screenshots of the normal burst, custom hearts and shower under `.artifacts/captures/`. The capture tool explicitly selects the primary display, including simulators with more than one display.
- The full benchmark smoke run passed its scenario, gesture, example and renderer-study checks, but two native pixel checks failed on an automatically selected dual-display runtime. Its screenshot coordinate assumptions merged the rightmost cannon into another column. After fixing runtime selection, all three native pixel tests passed on the standard iPhone 18 Pro / iOS 27.2 simulator, including five cannons at 5,760 pieces, delayed commit/replay, the negative control and all 5,760 grid slots. Evidence: `.artifacts/profile-20261106T030141Z-aadb8f/` (retained failure) and `.artifacts/api-native-pixel-tests.xcresult` (passing rerun). Two new runner tests protect runtime selection.
- This candidate retains the native flat/3D renderer and iOS 16 minimum. The published device-performance tables remain measurements of their labeled versions; no new physical profiling was performed for these API changes.
- Trevor authorized publication as 0.4.0. Hosted release checks, fresh-consumer verification and final release evidence are linked in the GitHub release. The example app version/build were not changed.

## 0.3.0 release preflight — November 4, 2026

The callback and button-origin sections below record the earlier, unreleased
review stages. Final tag/release verification is recorded in the GitHub release.

- Local Xcode 27.2 / Swift 6.4.2 validation passed again in
  `.artifacts/validation-20261104T205848Z/`: nine macOS tests, 33 iOS package
  tests, three example UI tests, strict Swift 6 library/examples, Release builds
  and DocC.
- Hosted Xcode 16.4 exposed a pre-existing comparison-app ambiguity between
  `CGFloat` and `Double`. Explicit coordinate conversion fixes it without
  changing values, the renderer, or package APIs. The corrected benchmark app
  builds locally; both hosted toolchains subsequently passed it.
- The next hosted run passed package/example/DocC validation and all 14 benchmark
  UI tests on **both** Xcode 16.4 and 26.6. Each job then reached the old
  25-minute ceiling during the second profiling interaction pass. That run is
  incomplete, not a release pass. The ceiling is now 40 minutes; test coverage,
  matrix, triggers, pinned Actions and permissions remain the same.
- Release evidence: initial compiler failure in Actions run `41912302385`;
  timed-out follow-up `41915169281`. Local logs and retained hosted evidence are
  under ignored `.artifacts/release-0.3.0/` and the dated release handoff in `/tmp`.


## Reviewed completion draft and button origins — November 4, 2026 (unreleased)

The reviewed callback design is unchanged. The readiness delegate now captures
its main-actor closure before starting a task, so the non-Sendable delegate itself
is not transferred. This fixes a pre-existing strict Swift 6 compilation error in
the renderer; it does not change the shared launch clock, physics or appearance.
The package retains its existing tools requirement and language mode.

The new [button-origin guide](Sources/PaperConfetti/PaperConfetti.docc/ButtonOrigin.md)
and `Examples/ButtonOrigin.swift` demonstrate the existing `pop(at:)` API. The
button publishes an anchor, and the full-size overlay host resolves its bounds
into local coordinates. No UnitPoint overload, anchor registry or second async
completion API was added.

Final local validation used Xcode 27.2 (27B52), Swift 6.4.2 and the dedicated
**PaperConfetti Example** iOS 27.2 simulator:

- `python3 tools/validate.py --device 62A2F2EC-39AF-4EB9-A6D5-E23329BE6BD7` passed:
  nine macOS physics tests, 33 iOS package tests, three example UI tests,
  macOS/iOS Release builds and DocC.
- The normal validation command now fully compiles/links the library with
  `-swift-version 6 -strict-concurrency=complete -warnings-as-errors`, targeting
  iOS 16, then compiles both standalone examples to object files. It also checks
  that the complete DocC recipe matches the standalone source. Compilers older
  than Swift 6 explicitly skip this additional check and record that fact.
- The exact README `CelebrationSheet` example also compiled to an object file
  against that strict Swift 6 library. The earlier draft's type-check-only result
  did not expose the delegate error; the new code-generation check does.
- Two isolated simulator tests compared the emitted origin with an independent
  UIKit measurement of the button center after insets/resizing and scrolling.
  Both passed. Only the button wrapper was instrumented to invoke its action and
  expose a geometry marker; the recipe's anchor/state/resolution/action code was
  retained. The scroll fixture keeps the reader and renderer outside its content.

Evidence: `.artifacts/validation-20261104T165715Z/` contains the complete validation
logs, xcresults, strict compiler artifacts and receipt. `.artifacts/origin-followup/`
contains the focused runtime fixtures/log/result, exact README extraction and
source hashes. The temporary test simulator was removed after validation.
This is simulator/compiler evidence, not a new physical-device frame-timing or
iOS 16 runtime result. Wordie, Disney Trivia, CI configuration, package/example
versions and release tags remain unchanged. The completion API is still unreleased.

## Completion callback draft — November 4, 2026 (unreleased)

The local draft adds completion overloads to the two controller `pop` methods and
one four-case `ConfettiOutcome`. Existing calls and typed method references keep
their original signatures. Appearance, motion configuration, physics, public
UIKit entry points, CI and app versions are unchanged. The callback API is the
recommended first step; a second async API would also need a documented
per-request task-cancellation contract and is intentionally deferred.

Validated with Xcode 27.2 (27B52), Swift 6.4.2 and the dedicated **PaperConfetti
Example** iOS 27.2 simulator:

- Nine macOS physics tests and the macOS Release build passed.
- All 33 iOS package tests passed, including 15 new completion tests covering
  natural cleanup, delayed cannons, Reduce Motion, unavailable/empty requests,
  replacement, callback reentrancy, repeated cancellation, pre-mount ownership,
  scene changes, teardown, failed readiness and original method-reference types.
- All three existing example UI tests passed. The Release simulator build and
  DocC build passed; DocC reported no documentation warnings.
- The final library and the exact new README example type-checked in Swift 6
  mode with complete concurrency checking and warnings treated as errors,
  targeting iOS 16.0. This does not claim a run on an iOS 16 device/runtime.

Policy tests drive the real controller bridge inputs and a real UIKit renderer;
SwiftUI's Reduce Motion environment value is read-only. The existing SwiftUI
mount/scene/detach and example interaction tests remain in the validation suite.
No simulator accessibility preferences were changed. New test code uses `weak
var` for compatibility with the package's older Swift tools requirement; this
installed compiler suggests `let` for those two test locals. Xcode also reports
its existing test-framework deployment-target and App Intents metadata notices.

Completion is deliberately conservative: `.finished` follows the existing
scheduled lifetime (including the quarter-second cleanup margin), not a GPU
last-pixel observation. `.reducedMotion` is separate from `.notPresented`, so an
inactive/missing host cannot masquerade as an accessible successful completion.
Already resolved outcomes are not rewritten by a later cancel. A pre-mount
request can remain pending until attachment/layout, replacement or cancellation;
callers must avoid retaining their owner through a pending callback. These are
lifecycle checks, not new physical-device performance or frame-timing claims.

Evidence is local and ignored: core logs in
`.artifacts/validation-20261104T082208Z/`; successful iOS tests, example tests,
Release/DocC builds and receipt in `.artifacts/validation-20261104T082443Z/`;
strict compiler checks, the extracted README example and source hashes in
`.artifacts/completion-api-draft/`. The first iOS attempt stopped at an invalid
test-only environment override; the corrected harness passed all 33 tests.
Those initial checks preceded the reviewed follow-up above; no package release was made.

## Native renderer 0.2.0 preflight — October 28, 2026

The package now uses native particles by default, with flat/3D appearances. Local
validation on Xcode 27.2 RC (27B48), Swift 6.4.2 and the dedicated iOS 27.2 simulator:

- Nine macOS physics tests; seventeen iOS package/renderer tests.
- Three example UI tests, including both appearances, real touch-through scrolling,
  navigation, Reduce Motion, cancellation and repeated pops.
- macOS/iOS Release builds and DocC passed. The example screenshot was recaptured
  from the running app and visually reviewed with its new 3D/Flat selector.
- Ten numerical benchmark tests and 33 Python runner/parser tests passed.
- The renderer-study simulator smoke suite completed its native/legacy cases and
  all interaction checks, including the three production pixel regressions.
- On the connected iPhone 18 Pro Max, iOS 27.0.1, all three production-native
  pixel regressions passed: six flat/3D cannon replays, all 5,760 occupied grid
  positions, and a negative control reproducing the old expired birth window.
  The grid edits diagnostic positions/size through public layer APIs; shipping
  cell creation, clock, and cancellation code are exercised directly.
- A later simulator repeat intermittently missed the last moving column. Five
  repeated runs then passed all 30 cannon replays. The diagnostic now holds
  position/opacity and lengthens visibility so slow screenshot transfers cannot
  miss falling particles; production birth timing is unchanged. Failure captures
  are retained. The revised original profiling smoke passed all 12 UI tests,
  including all 5,760 slots and the old-clock negative control. Evidence:
  `.artifacts/profile-20261028T193958Z-95c1d5/`. The optional physical repeat of
  this diagnostic-only adjustment stopped when the phone locked; the production
  renderer itself is unchanged from the successful physical run above.

Hosted preflight also found a Swift type-checker timeout in a long pixel-coordinate
expression, resolved by explicit intermediate values. Both toolchains then passed
package/example validation, but stress screenshots confirmed a later-cannon birth
miss (4,608/5,760 occupied slots on one run). The production renderer now births
cells in a shared protected window and delays only their visible flights; cell
lifetimes include that delay, and motion tracks own all translation. Three full
local pixel repetitions passed (18 cannon replays, three complete 5,760-slot
grids and three negative controls), followed by all 17 package tests, three
example UI tests, Release builds and DocC. Evidence: `.artifacts/Release02SharedBirth.xcresult`
and `.artifacts/validation-20261028T201322Z/`. All three physical pixel checks also
passed at this stage (`Release02DeviceSharedBirth.xcresult`). Hosted Xcode 26.6
then passed, but Xcode 16.4 still intermittently produced entirely empty bursts.

The final startup revision removes the short cell emission duration altogether.
The frozen parent starts at one 1,024-second emission period, and each cell emits
once per period. This puts the first birth at launch without a narrow deadline;
the second is beyond the longest bounded flight (under 305 seconds) and cleanup.
Cannon delays remain visible-flight delays. A regression checks the maximum
allowed flight against the next birth, alongside the delayed-cannon and lifecycle
checks. The three simulator pixel regressions passed with this clock, including
all 5,760 distinct occupied slots. The final local validation passed nine macOS
and 18 iOS tests, three example UI tests, Release builds and DocC
(`.artifacts/validation-20261028T204712Z/`). Final hosted/device receipts are recorded in
the release notes rather than claiming an older run covers the new clock.

Both hosted toolchains passed the revised native pixel tests. Xcode 26.6 then
exposed a separate interaction-test race: resolving and tapping Stop took over
seven seconds, longer than the ordinary five-second celebration. Benchmark UI
interaction tests now use a long-lived flight fixture, as the example tests
already do. Performance trials and the library are unchanged; stop/replay/tap
assertions remain intact and execute against live particles. All five study UI
tests passed locally (`.artifacts/Release02InteractionWindowFinal.xcresult`).

The subsequent hosted run passed the production pixel/interaction checks but
also missed the old-clock negative control's final cannon. That calibration now
uses a small population and a sustained final reference emission. The first
cannon retains the expired 60ms window and must remain absent; the live final
reference must appear. This avoids relying on the deliberately broken timing
being reliable for a different cannon. Full 5,760-slot/5-cannon production
coverage and its injected submission delay are unchanged. Three repeated local
runs passed all nine pixel checks (18 cannon replays, three grids and three
calibrated negative controls; `.artifacts/Release02CalibratedControl.xcresult`).

This physical evidence establishes emission correctness on the tested device,
not a general FPS/energy or all-device capacity guarantee. The historical 0.1 CPU
comparison is labeled accordingly; no new performance percentage is claimed.
Source has no runtime dependencies, network, analytics, private behaviors, test
launch arguments or project signing identity. SpriteKit was removed from active
code and scenarios. The original MIT attribution remains bundled. UIKit API names
and existing `pop()` calls remain source-compatible; seeded trajectories intentionally
change to the approved parabolic/soft-edge model in this minor release.

Generated local evidence: `.artifacts/validation-20261028T192425Z/`,
`.artifacts/release-0.2-core.log`, `.artifacts/release-0.2-motion.log`, and
`.artifacts/Release02DeviceEmission.xcresult`. Main/tag CI and an exact-tag consumer
are separately required by [PUBLISHING.md](PUBLISHING.md); their final receipts
belong in the [0.2.0 release](https://github.com/twhitt14/PaperConfetti/releases/tag/0.2.0).

## Hosted release preflight — October 26, 2026

[GitHub Actions run 40281541365](https://github.com/twhitt14/PaperConfetti/actions/runs/40281541365)
passed on the release source at `93f6ec0227cb4d8ec5d90e010e5fee9860ffb285`:

| Toolchain | macOS tests | iOS package tests | Example UI tests | Release builds / DocC |
| --- | --- | --- | --- | --- |
| Xcode 16.4 (16F6), Swift 6.1.2 | 8 passed | 14 passed | 2 passed | Passed |
| Xcode 26.6 (17F113), Swift 6.3.3 | 8 passed | 14 passed | 2 passed | Passed |

A fresh consumer also resolved the private GitHub `dev` branch, built the product
using identity `paperconfetti`, and imported `PaperConfetti` successfully. The
release workflow separately requires successful main/tag CI and an exact-version
consumer before publishing release notes. See the
[0.1.0 release](https://github.com/twhitt14/PaperConfetti/releases/tag/0.1.0)
for the final tag and CI evidence.

The release review covered all tracked source, the example, tooling, workflow,
licenses, and reachable Git history. No credentials, private service configuration,
signing material, personal Xcode state or generated build output were found.
The runtime has no network calls, analytics, persistence or third-party package
dependencies. Original vector silhouettes and the example screenshot are included;
no external reference artwork is redistributed. The original ConfettiSwiftUI MIT
notice is retained verbatim at the root and in the package resource bundle.

CI actions are pinned, checkout does not persist credentials, token permissions
are read-only, and logs/results are retained for seven days. CI cannot publish a
release. Repository visibility remains private; this release does not authorize
a visibility change.

## Local extraction validation — October 25, 2026

Validated October 25, 2026 on Apple silicon with Xcode 27.2 (27B48),
Swift 6.4.2, and the dedicated **PaperConfetti Example** iOS 27.2 simulator.

| Check | Result |
| --- | --- |
| macOS physics tests | 8 passed |
| macOS Release library build | Passed |
| iOS package tests | 14 passed: 8 physics + 6 UIKit/lifecycle |
| Example UI tests | 2 passed |
| Example Release simulator build | Passed for arm64 and x86_64 |
| iOS DocC build | Passed, no documentation warnings |
| Example Debug/Release version resolution | App and UI-test targets inherit 0.1.0 (1); no signing team |
| Workflow YAML | Parses; action references pinned to verified v6 commits |
| Clean staged-source export | Full validation passed without prior build products or Xcode workspace state |
| Example screenshots | Captured and visually reviewed; README includes the live burst |

The interaction test fires confetti, taps the underlying button and toggle,
scrolls to the last shape, cancels, and navigates while another burst is active.
The second test enables the example's Reduce Motion preview and confirms that
popping leaves no active particles. Renderer tests separately verify UIKit hit
routing, canceled/inactive hosts, window removal, initial pending events and
repeated seeded pops. These are behavioral checks, not FPS measurements.

The example UI tests use short, bounded scroll gestures to bring controls below
the navigation bar before tapping. A full swipe previously scrolled an expandable
control behind the translucent bar; the test now checks the visible viewport.
A subsequent CI repeat also caught a center-screen scroll drag being consumed
by a slider. Gestures now use the empty 24-point content gutter and stop without
momentum; the Reduce Motion test explicitly verifies the switch is enabled.
Both UI tests passed three consecutive local repetitions after this correction
(six executions, no failures), recorded in
`.artifacts/release-0.1.0/RepeatedUITests.xcresult`.

Local evidence is intentionally ignored:

- `.artifacts/validation-20261025T204553Z/core.log` and `core-release.log`.
- `.artifacts/validation-20261025T204802Z/`: successful iOS tests, Release build,
  DocC, xcresults, and machine-readable completion receipt.
- `.artifacts/fresh-source/.artifacts/validation-20261025T205102Z/`: full successful
  clean-export repeat (8 macOS tests, 14 iOS package tests, 2 example UI tests,
  Release builds and DocC).
- `.artifacts/capture-build.log` and `.artifacts/captures/`: final seeded capture
  route rebuild and screenshots.

The newest SDK warns that the example has no App Intents metadata to extract,
and its XCTest libraries have a newer deployment minimum than the app's iOS 16
setting. The app/package build and the installed-runtime tests succeed. Hosted
results for Xcode 16.4 and 26.6 are recorded above.

Physical 60 Hz/120 Hz profiling and a minimum-iOS runtime run remain follow-up
checks described in [PUBLISHING.md](PUBLISHING.md). The renderer targets iOS 16+, but simulator
tests do not establish device GPU/FPS, energy, or every supported OS behavior.

## Automated profiling suite — October 26, 2026

The independent benchmark app and `tools/profile.py` now provide the device
workflow documented in [PROFILING.md](Documentation/PROFILING.md). The public
library and its dependency-free package manifest are unchanged.

Local validation used Xcode 27.2 and the dedicated PaperConfetti Example iOS
27.2 simulator:

- Seven Python regression tests cover physical-device selection, certificate
  team selection, result identity/completeness, warm-up exclusion and reports.
- `swift test` and the full `tools/validate.py` suite passed, including the iOS
  renderer tests, real example gestures, Release build and DocC.
- The final `python3 tools/profile.py --simulator-smoke` command passed, including
  both renderers, checkpoint/report collection, the native protocol smoke test
  and the two real overlay interaction tests. Its evidence is in
  `.artifacts/profile-20261027T051610Z-d775f9/`.
- The benchmark app and UI-test target compiled in Release for a physical iPhone
  with signing disabled for this compile-only check.
- The full benchmark protocol completed all 36 timing trials and 24 memory
  cycles on the simulator. Natural completion and explicit cancellation left
  PaperConfetti inactive.
- Screenshots confirmed that both the new renderer and the pinned historical
  renderer emit particles. These visual checks are separate from performance
  claims; screenshots were never part of a reported physical-device session.
- The host notification handshake, a Time Profiler recording/export on a test
  process, and an Allocations recording/export on the simulator benchmark app
  were exercised successfully. CoreDevice launch JSON was also verified.

Evidence lives under ignored `.artifacts/validation-20261027T051442Z/`,
`.artifacts/full-protocol-validation/`,
`.artifacts/simulator-allocation-validation/`, and
`.artifacts/host-recorder-validation/cpu.trace`. Deliberate unsupported-platform
probes are retained alongside their error logs; they are not successful runs.

No physical phone was connected. Physical signing/install, CoreDevice container
file transfers, and Animation Hitches recording must still be confirmed on the
first iPhone run. Apple does not support Hitches on this simulator, and its
CoreDevice simulator surface does not support Transfer Files; the smoke command
uses `simctl` for those local operations. These checks establish working
benchmark automation and cleanup, not an iPhone speedup, hitch rate, energy
measurement, leak-proof certification, or Wordie integration performance.


## Physical profiling recovery — October 27, 2026

The first iPhone 18 Pro Max / iOS 27.0.1 run completed all 36 timing trials,
but the runner terminated Instruments after its old 90-second finalization
limit. Valid app samples were recovered into that run's report; the partial
recording remains explicitly incomplete. A short capture then proved that
30 seconds of playback could require about 149 seconds to record and save.

The runner now launches directly through Instruments (avoiding an observed
CoreDevice PID-attachment lookup failure), allows 15 minutes for finalization,
prints save progress, and retains independently validated samples on failure.
The app clearly distinguishes a saved pass from a finished suite. Only the
exact installed benchmark bundle is stopped; a waiting screen prevents
between-pass auto-lock without changing the phone's settings.

The full recovery session saved all three recordings and passed every device
interaction check. The phone was reconnected during timing finalization; the
CPU/memory passes and gesture tests subsequently completed normally:

| Check | Result |
| --- | --- |
| Animation timing trials | 36 completed; 3.2 GB trace saved after about 12 minutes of finalization |
| CPU trials | 18 completed; trace saved |
| Memory cycles | 24 completed; trace saved; PaperConfetti inactive after every settle/cancel |
| Physical iPhone protocol/gesture tests | 3 passed |
| Dedicated simulator protocol/gesture tests | 3 passed |
| Python runner regression tests | 12 passed |

The full run also revealed incomplete scenario labels with template defaults.
Afterward, explicit Points of Interest and a retention window covering the
entire recording limit were verified in separate 45-second simulator and
physical-phone captures: all three trial intervals remained available, including
the early intervals more than 30 seconds before capture end. Future exports
retain compact hitch/signpost tables; per-frame/GPU details stay in the trace.
Do not use the earlier full run for per-scenario hitch comparisons. Its complete
app measurements remain valid process-CPU/scheduling/memory diagnostics.

Ignored evidence:

- `.artifacts/profile-20261027T064016Z-c581c3/`: original partial recording and
  recovered samples; original reports backed up before recovery.
- `.artifacts/profile-20261027T071826Z-346a53/`: completed three-pass session,
  full raw measurements and physical `Interactions.xcresult`.
- `.artifacts/ProfileRecoveryInteractions.xcresult`: three simulator UI tests.
- `.artifacts/recording-recovery-20261027/direct-verified/`: successful short
  device launch/capture/export.
- `.artifacts/recording-recovery-20261027/device-full-window/` and
  `simulator-full-window/`: verified early-marker retention.
- `.artifacts/recording-recovery-20261027/completion-screen.png`: inspected
  completion messaging.

No production renderer or package API changed. These are one-phone diagnostics,
not a public FPS/energy benchmark or proof that the complete Wordie app has no
hitches. Repeat full sessions on cool 60 Hz and ProMotion devices before broader
performance claims.

## Controlled renderer study — October 27, 2026

The expanded [study](Documentation/RENDERER_STUDY.md) is implemented in the benchmark app only. Package source, dependencies, public API and version remain unchanged.

Local checks used Xcode 27.2 (27B48) and the dedicated PaperConfetti Example simulator:

- 22 Python tests passed, including matched-factor validation, fresh-process cold cases, missing/no-op result rejection, XML references, process filtering, overlap/clipping, duplicate/missing markers, and unknown hitch attribution.
- `swift test` and `python3 tools/validate.py` passed again: 8 macOS tests, 14 iOS package tests, 2 example UI tests, Release builds and DocC. Evidence: `.artifacts/validation-20261027T083904Z/`.
- The new runner completed the six-case renderer smoke matrix; separate runs exercised reduced/adaptive motion sampling, texture resolution, padded/trilinear filtering and three fresh-process cold trials.
- The memory smoke completed ten cycles across all five renderer configurations, exercising both explicit cancellation and natural completion. Evidence: `.artifacts/study-20261027T085613Z-b4f33c/`.
- Five benchmark UI tests passed, including the original protocol and accessibility/navigation tests, completion/cleanup of every new renderer, and actual taps counted while each overlay was active plus scrolling to visible content beneath it.
- The benchmark app compiled in Release for generic iOS with signing disabled (compile-only), in addition to simulator builds.
- A fresh 35-second Instruments Time Profiler + Points of Interest recording retained both new study intervals. The exported XML parser resolved real references and matched process IDs, labels and durations against the app results. Evidence: `.artifacts/study-trace-verification/verification.json`. This was a simulator marker/export test, not physical hitch evidence.
- Screenshots of shipping layers, adjustable layers, CAEmitterLayer, SpriteKit, atlas, padded textures, trilinear filtering and adaptive motion were captured and inspected under `.artifacts/study-visual-check/`.

The deterministic motion audit (720 particles, seed 1000) measured maximum sampled-trajectory error of 33.712 points with 49 uniform samples, 55.542 points with 25 uniform samples, and 0.534 points with 26–41 adaptive samples. This quantifies approximation of the underlying physics, **not frame delivery or a device speed improvement**. The adaptive candidate remains benchmark-only pending physical CPU/hitch and visual comparison. Evidence: `.artifacts/study-20261027T083201Z-50f20e/`.

The physical iPhone was disconnected during this work. No new physical renderer ranking, GPU result, or production optimization is claimed. Run `python3 tools/compare.py --suite all` on the connected phone to collect that evidence. The previous physical ConfettiSwiftUI comparison remains independently documented above.

## Device start-transfer recovery — October 28, 2026

The full comparison command exposed an intermittent CoreDevice startup failure:
`Failed to retrieve the file node for Documents/start-…`. Both benchmark modes
removed the start file as soon as it appeared, racing CoreDevice's final transfer
verification. They now wait for the complete matching run ID and leave the tiny,
unique receipt intact. Partial or stale contents do not start playback. No
package rendering code, API, dependency, or version changed.

- The optimized benchmark app built and installed on the physical iPhone.
- Five consecutive device launches completed their start transfers and control
  trials; each receipt was read back after playback and still matched its run ID.
  Evidence: `.artifacts/startup-regression-20261028T000743/verification.json`.
- All 22 existing Python runner/parser tests passed.
- The exact `python3 tools/compare.py --suite all` command was restarted with the
  fix under `.artifacts/study-20261028T061131Z-d9654e/`. Its first nine timing
  trials had complete process-attributed Instruments markers; consult that
  run's report for subsequent batch status, rather than treating app completion
  or saved measurements alone as proof that all trace evidence is available.
- The earlier investigative run retained independent samples, but its second
  trace omitted four early trial markers. Hitch attribution correctly remained
  unavailable for that batch; no zero-hitch or renderer-ranking claim is made.

## Interactive restart and native emitter motion — October 28, 2026

Visual Review now offers to stop the active repository-owned runner, waits for
its cleanup, and opens a fresh app session. `--restart` explicitly authorizes the
same handoff without a prompt; `--stop` stops without launching another run.
The original suite shares the ownership lock. PID/start-time/repository checks
and the existing lock inode prevent terminating unrelated processes or starting
two runners together. Opening the installed app without runner arguments now
enters Visual Review, starting with Native particles at 720.

The benchmark CAEmitterLayer implementation changed from constant-gravity
ballistic flight to shared PaperConfetti position/fade tracks. Cohorts contain at
most four particles, with independent native spin and small horizontal drift.
This preserves the launch, deceleration, shape-specific descent and late fade,
while retaining fewer layers/animations than the per-particle implementation.
It does not reproduce individual 3D tumble. This is **benchmark-only**; package
source, API, dependencies and versions remain unchanged. Old native-emitter
performance results do not establish the new implementation's performance.

Validation:

- 30 Python tests passed, including decline/accept/restart, stale receipts,
  reused PIDs, other repositories, changed owners and cleanup timeouts.
- A real simulator comparison was interrupted through the new interactive
  `--visual-review` prompt. The old run exited, its results remained saved,
  and the new session opened without sharing the lock/device with it.
- `swift test`: 8 tests passed. The required iOS package/example/Release/DocC
  checks passed under `.artifacts/validation-20261028T065314Z/`.
- Six renderer smoke trials and six benchmark UI tests passed under
  `.artifacts/study-20261028T065412Z-04e334/`, covering all renderer paths,
  cleanup, real taps during flight, scrolling, and stop/replay/switching.
- After adding direct app entry, two focused UI tests passed under
  `.artifacts/VisualReviewEntry-20261028.xcresult`, including normal launch
  into the native comparison and another stop/replay/switch check.
- The final benchmark compiled in Release for generic physical iOS with signing
  disabled; evidence: `.artifacts/emitter-review-device-compile.log`.
- The 720-particle fixture used 257 native cohorts and 8,836 shared position
  samples. Maximum shared-path interpolation error was 0.532 points; opacity
  error was 0.00391. These are numerical diagnostics, **not FPS or GPU results**.
- Launch, apex, descent and cleared-overlay screenshots were inspected under
  `.artifacts/emitter-motion-20261028/` and
  `.artifacts/emitter-motion-final-20261028/`.

The earlier full device study was stopped at the owner's request. Completed
batches remain under `.artifacts/study-20261028T061131Z-d9654e/`; incomplete
marker evidence remains unavailable. The iPhone disconnected before the new
visual build could be installed. Reconnect/unlock it and run
`python3 tools/compare.py --visual-review` to install and test the new motion.
No new physical performance improvement is claimed.
