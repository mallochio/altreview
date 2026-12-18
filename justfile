default: check

lint:
    @test "$(swiftlint version)" = 0.65.1 || { echo 'Install SwiftLint 0.65.1.' >&2; exit 1; }
    @test "$(swiftformat --version)" = 0.64.8 || { echo 'Install SwiftFormat 0.64.8.' >&2; exit 1; }
    swiftlint lint --strict --baseline .swiftlint-baseline.json
    swiftformat --lint .

baseline:
    #!/usr/bin/env bash
    set -euo pipefail
    base=$(mktemp)
    trap 'rm -f "$base"' EXIT
    git fetch --quiet origin main
    git show FETCH_HEAD:.swiftlint-baseline.json > "$base"
    .github/scripts/verify-baseline.sh .swiftlint-baseline.json "$base"

test:
    swift test --package-path Packages/AltReviewKit

check: lint baseline test

ios:
    #!/usr/bin/env bash
    set -euo pipefail
    if [[ -n $(git status --porcelain --untracked-files=all) ]]; then
        echo 'Commit or set aside all changes before verifying iOS.' >&2
        exit 1
    fi
    head=$(git rev-parse HEAD)
    derived=$(mktemp -d "${TMPDIR:-/tmp}/altreview-ios.XXXXXX")
    screenshots=build/ios/sample-feed
    device=
    original_size=
    cleanup() {
        if [[ -n "$device" && -n "$original_size" ]]; then
            xcrun simctl ui "$device" content_size "$original_size" >/dev/null 2>&1 || true
        fi
        rm -rf "$derived"
    }
    trap cleanup EXIT
    xcodegen generate
    just check
    device=$(xcrun simctl list devices available -j | jq -r '[.devices | to_entries[] | select(.key | contains("iOS")) | .value[] | select(.name | startswith("iPhone"))] | first | .udid // empty')
    if [[ -z "$device" ]]; then
        echo 'No available iPhone Simulator found.' >&2
        exit 1
    fi
    original_size=$(xcrun simctl ui "$device" content_size 2>/dev/null || true)
    xcodebuild -project altreview.xcodeproj -scheme altreview \
        -destination "platform=iOS Simulator,id=$device" \
        -derivedDataPath "$derived" \
        -skipPackagePluginValidation -parallel-testing-enabled NO CODE_SIGNING_ALLOWED=NO test
    xcrun simctl bootstatus "$device" -b
    app="$derived/Build/Products/Debug-iphonesimulator/altreview.app"
    test -d "$app"
    xcrun simctl install "$device" "$app"
    mkdir -p "$screenshots"
    for size in large accessibility-extra-large; do
        xcrun simctl ui "$device" content_size "$size"
        for theme in margin nocturne tempo; do
            xcrun simctl launch --terminate-running-process "$device" com.altreview.app -altreview.theme.v1 "$theme" >/dev/null
            sleep 3
            shot="$screenshots/$theme-$size.png"
            xcrun simctl io "$device" screenshot "$shot" >/dev/null
            test -s "$shot"
        done
    done
    if [[ $(git rev-parse HEAD) != "$head" || -n $(git status --porcelain --untracked-files=all) ]]; then
        echo 'The checkout changed during verification. Run ios again.' >&2
        exit 1
    fi
    echo "iOS verification passed on Simulator $device. Screenshots: $screenshots"

install-hooks:
    @current=$(git config --get core.hooksPath || true); test -z "$current" || test "$current" = .githooks || { echo "Existing core.hooksPath: $current. Add .githooks/pre-commit to your hooks manually." >&2; exit 1; }
    git config --local core.hooksPath .githooks

signoff mode='local':
    #!/usr/bin/env bash
    set -euo pipefail
    mode={{quote(mode)}}
    head=$(git rev-parse HEAD)
    if [[ -n $(git status --porcelain --untracked-files=all) ]]; then
        echo 'Commit or set aside all changes before signing off.' >&2
        exit 1
    fi
    case "$mode" in
        local)
            just check
            ;;
        ios)
            just ios
            ;;
        *)
            echo "Unknown signoff mode: $mode (expected local or ios)." >&2
            exit 2
            ;;
    esac
    if [[ $(git rev-parse HEAD) != "$head" || -n $(git status --porcelain --untracked-files=all) ]]; then
        echo 'The checkout changed during verification. Run signoff again.' >&2
        exit 1
    fi
    gh signoff --commit "$head" "$mode"
