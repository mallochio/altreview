# Development setup

altreview is a SwiftUI iOS app generated with XcodeGen and backed by a local Swift package, `Packages/AltReviewKit`.

## Build assumptions

| Item | Value |
| --- | --- |
| Xcode | 27.2 (Swift 6.4 compiler) |
| Swift language mode | Swift 6 (`SWIFT_VERSION: "6.0"`, complete concurrency checking) |
| Minimum iOS | 17.0 |
| Project generator | XcodeGen 2.49.1 (`project.yml` → `altreview.xcodeproj`) |
| App target | `altreview`, bundle id `com.altreview.app` (placeholder), sources in `App/Sources/altreview` |
| Local package | `Packages/AltReviewKit`, product `AltReviewKit` |
| Tests | Swift Testing in `Packages/AltReviewKit/Tests/AltReviewKitTests` |

`altreview.xcodeproj` is generated and gitignored. Edit `project.yml` instead of the project file.

## Toolchain and global tools

Install once on a Mac:

```bash
brew install xcodegen xcbeautify just jq gh
```

Install [SwiftLint 0.65.1](https://github.com/realm/SwiftLint/releases/tag/0.65.1)
and [SwiftFormat 0.64.8](https://github.com/nicklockwood/SwiftFormat/releases/tag/0.64.8)
on `PATH`. On Linux, use the static SwiftLint binary and point
`LINUX_SOURCEKIT_LIB_PATH` at the Swift toolchain's `usr/lib` directory if
SourceKit is not found. Install [just](https://github.com/casey/just), `jq`, and
the authenticated GitHub CLI on Linux as well.

Linux orbs cannot build or run iOS apps. `.agents/setup` installs Swiftly's Debian 12 prerequisites with apt, then installs the Swift 6.4.4 toolchain through Swiftly into the orb so the local package can be resolved and tested. No Mac runner was connected when this setup was created, so Xcode build and Simulator verification must run on macOS CI or a Mac runner.

## Check and sign off locally

```bash
gh extension install basecamp/gh-signoff --pin v0.4.1
just install-hooks
```

The hook runs strict lint and formatting on commits that touch app or package
sources or policy files. Stage or set aside other changes first so the hook
sees the intended commit. `just check` also verifies the baseline against
`origin/main` and runs the synthetic package tests.

Push the branch and run `just signoff` from its clean checkout. The recipe
reruns `just check` and posts `signoff/local` to that exact commit only after
every check passes. Run it again after each push that changes the PR head.
GitHub Actions still builds and tests the iOS app on a hosted Simulator for
PRs to `main`. Both the local signoff and the native check must pass to merge.

On a Mac with Xcode and an available iPhone Simulator, `just ios` checks for a
clean checkout, runs `xcodegen generate`, runs `just check`, runs the app tests
on the first available iPhone Simulator, and launches the sample feed in every
theme at default and accessibility-extra-large text sizes, saving screenshots
under the gitignored `build/ios/sample-feed/` directory. `just signoff ios`
runs the same verification and posts `signoff/ios` to that exact commit.
`just signoff` still runs `just check` and posts `signoff/local`; update the
`main` ruleset separately if it should require `signoff/ios`.

## Generate and build

```bash
xcodegen generate
xcrun simctl list devices available   # pick an iPhone UDID running iOS 17 or later
xcodebuild -project altreview.xcodeproj -scheme altreview \
  -destination "id=$UDID" -derivedDataPath build build | xcbeautify
```

Run package tests on any Swift 6.2+ toolchain:

```bash
swift test --package-path Packages/AltReviewKit
```

The app scheme runs the app-model tests on an iPhone Simulator:

```bash
xcodebuild -project altreview.xcodeproj -scheme altreview \
  -destination "id=$UDID" test
```

## Packages

Package choices come from the community-maintained [awesome-ios-for-agents](https://github.com/jeffy-w/awesome-ios-for-agents) catalog, refreshed 2026-12-14. Only packages that fit altreview's read-only, privacy-first scope are used.

| Package | Version | Why |
| --- | --- | --- |
| [swift-openapi-generator](https://github.com/apple/swift-openapi-generator) | 1.14.4 | Build-time client generation from OpenReview's official OpenAPI 3.1 definition (rank 1 OpenAPI tool, Swift tools 6.2, Swift 6 mode, minimum iOS 13) |
| [swift-openapi-runtime](https://github.com/apple/swift-openapi-runtime) | 1.13.4 | Runtime used by generated client code |
| [swift-openapi-urlsession](https://github.com/apple/swift-openapi-urlsession) | 1.4.0 | URLSession transport for the generated client |

The OpenReview API definition is vendored at `Packages/AltReviewKit/Sources/OpenReviewAPI/openapi.yaml` from <https://api2.openreview.net/docs/api.yml> (fetched 2026-12-16). The spec's MFA operations referenced an undefined `bearerAuth` scheme, so the vendored copy adds an HTTP bearer scheme; `openapi-generator-config.yaml` filters generation to the read-only operations altreview uses. The generator runs as a SwiftPM build plugin and writes Swift under `Packages/AltReviewKit/.build/plugins/outputs/altreviewkit/OpenReviewAPI/destination/OpenAPIGenerator/GeneratedSources/`, so generated Swift is not committed. To update the spec:

```bash
{ printf '# Vendored from https://api2.openreview.net/docs/api.yml on YYYY-MM-DD.\n'; \
  curl -fsSL https://api2.openreview.net/docs/api.yml; } \
  > Packages/AltReviewKit/Sources/OpenReviewAPI/openapi.yaml
```

### Apple-native first

To keep altreview lightweight and private, Apple frameworks cover the remaining needs without third-party packages:

- Networking/JSON: `URLSession` + `Codable` through the generated OpenReview client.
- Local storage: SwiftData (iOS 17) for saved papers, followed venues, and deadlines.
- Credentials: Keychain Services (`Security`) for OpenReview session tokens.
- Reminders: `UserNotifications` and EventKit for device-only deadline alerts and calendar export.
- State: Observation (`@Observable`).
- Text: `AttributedString(markdown:)` for Markdown content; add an HTML parser only if OpenReview fields require it.
- Logging: `os.Logger`.
- Tests: Swift Testing.

No analytics, crash-reporting, backend-as-a-service, push-provider, or dependency-injection/architecture packages are included: altreview has no analytics, no server storage, and the read-only scope does not need them. Image caching (Kingfisher/Nuke) and Markdown/HTML rendering libraries are deferred until the API data shows a concrete need; the catalog's native-first rule selects `AsyncImage` and `AttributedString(markdown:)` for now.

## Skills installed globally

Two reviewed MIT skills are installed in mallochio's personal Amp skills repository (`@mallochio/-/skills`):

- `ios-starter` from [jeffy-w/awesome-ios-for-agents](https://github.com/jeffy-w/awesome-ios-for-agents): catalog-driven iOS library selection and verified project recipes.
- `swiftui-pro` from [twostraws/SwiftUI-Agent-Skill](https://github.com/twostraws/SwiftUI-Agent-Skill): the catalog's top-ranked SwiftUI review/writing skill (Swift 6.4, iOS 27, accessibility, performance).

Both are text-only copies (no scripts or MCP servers). Binary assets and editor plugin manifests were omitted so Amp can serve the whole skill.

## Persistent vs temporary

- Persistent: the two skills in the personal skills repository, the project files and `Package.resolved` committed here, `.swift-version` pinning Swift 6.4.4, and the Swift toolchain installed into the orb by `.agents/setup`.
- Project dependencies: `Packages/AltReviewKit/Package.swift` and `Package.resolved` pin the three Apple OpenAPI packages; `project.yml` links the local package.
- Temporary orb downloads: review clones under `/tmp/ios-review` and the toolchain tarball under `/tmp/swift-toolchain` are not part of the repository and disappear with the orb.
