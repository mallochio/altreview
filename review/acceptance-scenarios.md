# altreview acceptance scenarios (independent review)

Reviewer: thread `T-01a2806c-59f5-770e-bde0-41dedfed3382`.
Canonical product spec: [`docs/altreview-spec.md`](../docs/altreview-spec.md).
All scenarios use synthetic fixtures and mocked services only. No personal OpenReview
accounts, no real API writes, uploads, deletions, or submissions.

## Evidence on the integration branch

- The Linux package suite exercises feed search/filtering, note and PDF access, retry policy,
  reply and submission preview/confirm/replay, attachment slots, and default Live gates.
- The AppModel checks with fake OS services exercise discussion refresh past page one, delayed
  reminder scheduling across modes, failed scheduling or disk writes, mode-scoped clear before
  startup, failed clear without notification cancellation, deadline selection, and the private
  one-hour `.ics` payload.
- These checks do not exercise SwiftUI interactions, native notifications, Calendar import or
  EventKit permissions. Hosted build and simulator evidence are tracked in
  [PR #1](https://github.com/mallochio/altreview/pull/1).

## Status legend

- PENDING: not yet exercised against an integrated build.
- PASS / FAIL: recorded with the exact revision and reproduction steps.
- BLOCKED-XCODE: requires Xcode, iOS Simulator, or a signed device build.
- BLOCKED-APPROVAL: requires OpenReview authorization or venue/Apple approval.

## 1. Front feed

| ID | Scenario | Expected | Status |
| --- | --- | --- | --- |
| FF-1 | Launch with mock front feed fixture | Feed renders title, authors, venue, and summary for each synthetic paper; no placeholder-only screen. | PENDING |
| FF-2 | Empty feed fixture | Empty state explains there is nothing to show and offers a refresh/retry action; no crash or blank screen. | PENDING |
| FF-3 | Loading and error fixtures (offline, 429 with `Retry-After`, 500) | Loading indicator appears; errors are human-readable and retryable; rate-limit response respects backoff and does not hammer the mock. | PENDING |
| FF-4 | Search and topic filter | Search matches title/authors/topic/venue/gist; topic chips filter; combined search+filter works; no-results state offers one reset action. | PENDING |
| FF-5 | Sample/demo mode separation | Synthetic sample data is clearly labeled as sample mode and visually/semantically separate from any live-data path; sample data never appears as real OpenReview content. | PENDING |
| FF-6 | Source/privacy posture | No developer backend, analytics, tracking SDK, or external requests to non-mocked hosts; OpenReview attribution and "not affiliated" disclaimer visible where appropriate. | PENDING |

## 2. Private reading and saved papers

| ID | Scenario | Expected | Status |
| --- | --- | --- | --- |
| RD-1 | Open a paper from feed | Detail shows title, authors, venue, gist/summary, body/abstract, key points, and next-step/reminder card; back navigation preserves feed state. | PENDING |
| RD-2 | Respect `readers` / `nonreaders` from mock | Content the mock marks non-readable is not shown or is replaced with an access explanation; no hidden fields leaked in UI or logs. | PENDING |
| RD-3 | Bookmark toggle and persistence | Toggling bookmark updates UI immediately and survives relaunch via local storage; no account required. | PENDING |
| RD-4 | Local saved-papers list | Saved papers are listed and openable; unbookmarking removes them; state stays consistent with detail screen. | PENDING |
| RD-5 | Malformed/HTML/Markdown content | Markdown/HTML renders safely without script execution or layout breakage; long titles and author lists wrap without clipping. | PENDING |
| RD-6 | Reading accessibility | Text is selectable, Dynamic Type scales without clipping key actions, and controls meet 44 pt touch targets. | PENDING |

## 3. Threaded replies

| ID | Scenario | Expected | Status |
| --- | --- | --- | --- |
| RP-1 | View mock thread with nested replies | Replies show author, body, timestamp, and nesting/indentation or thread grouping; ordering is stable and comprehensible. | PENDING |
| RP-2 | Compose a reply against mock service | Composer shows preview, audience/readership, and requires explicit confirmation before send; cancel leaves no write. | PENDING |
| RP-3 | Duplicate prevention | Double-tapping confirm or retrying after a slow mock response creates exactly one reply (idempotency or in-flight/disabled state). | PENDING |
| RP-4 | Failed send | Mock error preserves draft, shows retryable error, and does not falsely add the reply to the thread. | PENDING |
| RP-5 | Empty/invalid reply | Empty or whitespace-only reply cannot be confirmed; validation is inline and accessible. | PENDING |
| RP-6 | Live write gating | Any real OpenReview write path is disabled or gated behind explicit official authorization; only mocked/synthetic writes are enabled by default. | PENDING |

## 4. Task alerts and completion

| ID | Scenario | Expected | Status |
| --- | --- | --- | --- |
| TK-1 | Pending tasks from mock | Pending tasks show title, context, deadline, and pending-count badge; completed tasks are in a collapsible Completed section. | PENDING |
| TK-2 | Complete a task | Checkbox completes the task, updates pending count and next-reminder state, and persists across relaunch. | PENDING |
| TK-3 | Complete all tasks | Empty/all-clear state appears and links back to Browse/Read. | PENDING |
| TK-4 | Deadline reminder sheet | Presets (in 3 hours, tomorrow 9 AM, in 3 days) fill date/time; past times show inline accessible error; save updates task row, next-reminder card, and bell state; edit and remove work. | PENDING |
| TK-5 | Local notification permission and scheduling | Device-only local notification is scheduled for known deadlines after explicit opt-in; denial does not block task use; notification copy is content-free and reveals no paper/task/venue details. | PENDING |
| TK-6 | Calendar export | Exported `.ics` is one hour starting at the deadline, has a 15-minute display alarm, and uses only generic "altreview reminder" text with no paper/author/task details. | PENDING |
| TK-7 | New-task alerts | No claim of reliable new-task push without official OpenReview support; any unsupported live alert feature is clearly gated/disabled and explained. | PENDING |
| TK-8 | Reminder accessibility | Sheet traps focus, closes on Escape/scrim, returns focus to trigger, and controls are labeled for VoiceOver. | PENDING |

## 5. Conference submissions

| ID | Scenario | Expected | Status |
| --- | --- | --- | --- |
| CF-1 | Conference selection | Mock venue list shows venue names/groups and allows selecting a venue; selection persists and drives venue-specific submission form. | PENDING |
| CF-2 | Venue-specific form | Selecting different mock venues shows the correct venue-specific fields, required/optional markers, validation, and deadlines from the fixture. | PENDING |
| CF-3 | Attachments | Adding a synthetic attachment shows filename/type/size, allows removal, and validates unsupported/oversized files before submission. | PENDING |
| CF-4 | Preview and audience | Before submission, a preview shows title, authors, abstract, attachments, target venue, and intended audience/readers; explicit confirmation is required. | PENDING |
| CF-5 | Duplicate submission prevention | Double confirmation or retry creates exactly one mock submission; the app shows submitted state and prevents accidental resubmission. | PENDING |
| CF-6 | Validation errors and failure handling | Missing required fields, invalid attachment, or mock server error block submission with actionable messages and preserve entered data. | PENDING |
| CF-7 | Live submission gating | Real OpenReview submission/write endpoints are unreachable/disabled without explicit official authorization and explicit user confirmation; default builds only use mock services. | PENDING |
| CF-8 | Accessibility of long forms | Form fields are labeled, errors announced, keyboard/focus order is logical, and content scrolls with keyboard visible. | PENDING |

## 6. Three themes

| ID | Scenario | Expected | Status |
| --- | --- | --- | --- |
| TH-1 | Switch themes | Margin (editorial daylight), Nocturne (dark night lab), Tempo (sunny tactile) are all selectable and visibly distinct on identical content. | PENDING |
| TH-2 | Theme persistence and shared state | Theme choice persists across relaunch; bookmarks, task completion, and reminders are shared across themes and remain correct after switching. | PENDING |
| TH-3 | Theme completeness | Every screen/state (feed, read, replies, tasks, reminders, submission, empty/error/loading) is styled in all three themes with readable contrast (4.5:1 body, 3:1 large text). | PENDING |
| TH-4 | Branding | App name is altreview with its own mark; no OpenReview logo/wordmark implies endorsement; "not affiliated" wording present. | PENDING |

## 7. Native accessible motion

| ID | Scenario | Expected | Status |
| --- | --- | --- | --- |
| MO-1 | Standard motion | Screen entrance, sheet rise, toast, and state transitions use native SwiftUI animation in the documented 0.3-0.42 s range with ease-out/spring curves; micro-feedback 0.15-0.2 s on transform/color. | PENDING |
| MO-2 | Reduce Motion | With Reduce Motion enabled, entrance/sheet/toast/transition animations are disabled or effectively instant across all themes; no functional state depends on animation completion. | PENDING |
| MO-3 | Reduce Motion live toggle | Toggling Reduce Motion while app is running updates behavior without relaunch. | BLOCKED-XCODE |
| MO-4 | VoiceOver and accessibility tree | Tab order, labels, traits, hints, focus management for sheets, and error announcements are correct; dynamic type and contrast pass. | BLOCKED-XCODE |
| MO-5 | Motion audit | No `transition: all`, no layout-property animation, no external motion assets; animations limited to transform/opacity where applicable. | PENDING |

## 8. Cross-cutting safety and quality

| ID | Scenario | Expected | Status |
| --- | --- | --- | --- |
| XC-1 | Synthetic/mock isolation | Tests and app run with fixtures/mocks only; no live network calls to OpenReview hosts during review; no credentials or personal data in repo/logs. | PENDING |
| XC-2 | No real writes | Static and runtime audit confirms no live POST/PUT/DELETE/submission/upload/delete paths are reachable without explicit authorization gates. | PENDING |
| XC-3 | Spec traceability | Every behavior above matches `docs/altreview-spec.md`; any spec gap is reported to integration. | PENDING |
| XC-4 | Build and tests | `swift test --package-path Packages/AltReviewKit` passes; `swiftlint lint --strict --baseline .swiftlint-baseline.json` and `swiftformat --lint .` pass when tools are available. | PENDING |
| XC-5 | Docs honesty | Spec/README/report clearly separate verified behavior from unverified items and list Xcode/OpenReview approval dependencies. | PENDING |

## Checks requiring Xcode or Apple tooling (cannot run in this Linux orb)

- iOS Simulator build, launch, and UI interaction for SwiftUI screens.
- Real Reduce Motion toggle, VoiceOver, Dynamic Type, touch target measurement, and sheet focus behavior on iOS.
- Local notification permission prompt/delivery and EventKit calendar import.
- Keychain and SwiftData persistence behavior on device/simulator.
- `xcodebuild test` and app scheme build; `.ics` file opening in iOS Calendar.

## Checks requiring OpenReview (or Apple) approval

- OIDC sign-in client registration and any real account authentication.
- Live OpenReview API reads against personal accounts; anonymous public reads (not available without OpenReview support).
- Real task feeds, refreshable/revocable task authorization, and push/webhook new-task alerts.
- Any live reply posting, submission, upload, edit, or deletion.
- Use of OpenReview name/logo/wordmark or wording implying endorsement; written confirmation that an independent client is permitted.
- Apple Push Notifications capability/APNs provider arrangement if remote task alerts are ever added.
