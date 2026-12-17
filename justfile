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

install-hooks:
    @current=$(git config --get core.hooksPath || true); test -z "$current" || test "$current" = .githooks || { echo "Existing core.hooksPath: $current. Add .githooks/pre-commit to your hooks manually." >&2; exit 1; }
    git config --local core.hooksPath .githooks

signoff:
    #!/usr/bin/env bash
    set -euo pipefail
    head=$(git rev-parse HEAD)
    if [[ -n $(git status --porcelain --untracked-files=all) ]]; then
        echo 'Commit or set aside all changes before signing off.' >&2
        exit 1
    fi
    just check
    if [[ $(git rev-parse HEAD) != "$head" || -n $(git status --porcelain --untracked-files=all) ]]; then
        echo 'The checkout changed during verification. Run signoff again.' >&2
        exit 1
    fi
    gh signoff --commit "$head" local
