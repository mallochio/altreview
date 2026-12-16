# altreview product and acceptance spec

Status: canonical for the native iOS app (integration, `Packages/AltReviewKit`, `App/Themes`).
Owner: integration thread. Changes to public interfaces below must be reflected here and sent to
the data and theme threads before they are consumed.

## 1. Product

altreview is a lightweight, native SwiftUI reader for OpenReview. It is an independent client:
own name, own page-and-check mark, no OpenReview logo, and the line "Independent reader for
OpenReview. Not affiliated with or endorsed by OpenReview." wherever attribution appears.

The app covers one reading loop end to end:

1. Browse the front feed and search papers.
2. Select a conference (venue) and filter the feed by it.
3. Read a paper safely, save it locally, and see its threaded discussion.
4. See pending tasks, complete them, and set private on-device deadline reminders.
5. Write a reply or submit a paper through venue-specific forms with attachments, only through a
   preview, an explicit audience, and an explicit confirmation step.

The three design directions from the design study (`T-01a28015`) are switchable at runtime:
**Margin** ("Editorial daylight"), **Nocturne** ("Night lab"), and **Tempo** ("Sunny and tactile").
They are directions of the same altreview product, not separate apps.

Out of scope for this build: developer-run backend, accounts of our own, analytics, crash
reporting, ads, tracking, remote push, a people directory, chat, bulk export/offline archive, and
any real write, upload, deletion, or submission against OpenReview.

## 2. Modes and data separation

The app has two explicit modes. Mode is chosen by the user and shown on every primary screen.

| | Sample mode (default) | Live mode |
| --- | --- | --- |
| Data | Synthetic fixtures only | OpenReview API only, when officially authorized |
| Network | Never; no URLSession traffic | Only the official API hosts, with a token |
| Label | "Sample mode · synthetic data" | "Live · read-only" plus gated notices |
| Storage | `sample/` namespace | `live/` namespace |
| Writes | Mock preview/confirm receipts, nothing sent | Gated behind official approval; disabled in this build |

Rules:

- Sample fixtures never appear in live mode and live data never appears in sample mode. The
  namespaces are separate on disk, in notification identifiers, and in calendar/reminder data.
- Sample mode is explicit: the root and primary screens carry a visible mode label and the
  Settings screen explains what sample mode is. Switching modes requires a confirmation dialog
  and keeps both namespaces intact; switching never merges data.
- No code path may contact a real OpenReview host in sample mode, in tests, or in previews.
- No personal OpenReview data is accessed in this build. No real write, upload, deletion, or
  submission is ever performed by this build or its tests.

## 3. Approval gates and safety constraints

From the approval research (`T-01a28009`):

- **OpenReview**: OIDC client registration, API use, and any write/upload/submission/notification
  scope need written confirmation. OIDC scopes are only `openid`, `profile`, `email`; tokens last
  1 hour; no refresh tokens; PKCE, `state`, and `nonce` are required. OpenReview notes require a
  token; unauthenticated reads must not be assumed to work. Native clients may hit bot challenges.
- **Brand/trademark**: own altreview branding; nominative "OpenReview" only with the independence
  line. No OpenReview icon or logo. Written approval is required before prominent OpenReview use.
- **Venues**: venues are data controllers for their works; their limits on notifications, server
  processing, offline copies, and redistribution apply. Local reading cache is allowed; bulk
  export is not.
- **Apple**: no push in this build (local notifications only). Privacy policy URL is required for
  App Store submission and is not yet published; that remains an external gap. UGC safeguards
  (reporting, moderation contact) apply if replies become writable live. No people directory.
- **Live writes**: submission, replies, attachments, task completion against OpenReview, and live
  task sync stay behind capability flags that default to off. Live reads also stay behind the
  official-authorization flag. The app never presents a gated feature as working.

API behavior the package must implement:

- Reads retry `429` honoring `Retry-After` and retry `500/502/503/504` with capped backoff.
  Non-idempotent writes are never retried automatically.
- Every read enforces OpenReview `readers` / `nonreaders`: notes whose readers do not include the
  signed-in identity are excluded; restricted fields are never exposed.
- Attachment/PDF downloads enforce a byte cap and PDF type check before parsing.
- No passwords or authenticator secrets are stored by the app; live credentials, when approved,
  live in Keychain only.

## 4. Data contract (`Packages/AltReviewKit`)

The package is self-contained, Swift 6 concurrency-safe, and depends only on Foundation plus the
existing OpenAPI packages. All models are `Sendable` and `Hashable`; persisted models are `Codable`.
Tests use synthetic fixtures and a mocked transport only; no live network.

### 4.1 Modes, capabilities, errors

```swift
public enum AppMode: String, CaseIterable, Codable, Sendable { case sample, live }

public enum Feature: String, CaseIterable, Codable, Sendable, Hashable {
    case feed, search, paperReading, paperPDF, discussionReading
    case reply, taskList, taskCompletion, liveTaskSync
    case notifications, calendarExport
    case venueList, submissionForm, submission, attachments
}

public enum CapabilityState: Equatable, Sendable {
    case supported
    case localOnly(note: String)
    case requiresOfficialApproval(reason: String)
    case unsupported(reason: String)
}

public struct Capability: Equatable, Sendable {
    public let feature: Feature
    public let state: CapabilityState
}

public struct CapabilityMatrix: Equatable, Sendable {
    public let capabilities: [Feature: Capability]
    public func state(for feature: Feature) -> CapabilityState
    public func isSupported(_ feature: Feature) -> Bool
}
```

Sample mode: feed, search, paperReading, paperPDF, discussionReading, reply, taskList,
taskCompletion, notifications, calendarExport, venueList, submissionForm, submission, attachments
are `.supported` against synthetic fixtures (writes are mock receipts). `liveTaskSync` is
`.unsupported` (OpenReview has no documented task endpoint). Live mode with default build flags:
reads and all writes are `.requiresOfficialApproval`; `liveTaskSync` is `.unsupported`;
notifications and calendarExport are `.localOnly` (on-device, generic content).

```swift
public enum AltReviewError: Error, Equatable, LocalizedError, Sendable {
    case capabilityUnavailable(Feature, CapabilityState)
    case unauthenticated
    case accessDenied
    case rateLimited(retryAfterSeconds: Int?)
    case serverUnavailable
    case invalidInput(String)
    case previewExpired
    case confirmationInvalid
    case duplicateRequest
    case payloadTooLarge(limitBytes: Int)
    case unsupportedContentType(String)
    case malformedResponse
    case cancelled
}
```

### 4.2 Models

```swift
public struct Paper: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let forumID: String?
    public let title: String
    public let authors: [String]
    public let abstract: String
    public let venue: String
    public let venueID: String?
    public let keywords: [String]
    public let primaryArea: String?
    public let submissionNumber: Int?
    public let publishedDate: Date?
    public let pdfAvailable: Bool
    public let readers: [String]
    public let nonreaders: [String]
    public let editorial: PaperEditorial?   // sample-only synthetic presentation fields
}

public struct PaperEditorial: Hashable, Codable, Sendable {
    public let topic: String
    public let gist: String
    public let abstractParagraphs: [String]
    public let keyPoints: [String]
    public let readingMinutes: Int
    public let coverIndex: Int
}

public struct FeedQuery: Equatable, Sendable {
    public var venueID: String?
    public var searchText: String?
    public var topic: String?
    public var limit: Int
    public var cursor: String?
    public init(venueID: String? = nil, searchText: String? = nil, topic: String? = nil,
                limit: Int = 20, cursor: String? = nil)
}

public struct Page<Item: Hashable & Sendable>: Sendable {
    public let items: [Item]
    public let totalCount: Int?
    public let nextCursor: String?
}

public struct CommentNode: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let forumID: String
    public let parentID: String?
    public let author: String
    public let body: String        // plain text or safe Markdown; never HTML
    public let createdAt: Date
    public let isAuthorDeleted: Bool
    public let replies: [CommentNode]
    public let isMock: Bool
}

public struct Venue: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let name: String
    public let shortName: String?
    public let groupID: String
    public let description: String?
    public let submissionDeadline: Date?
    public let acceptsSubmissions: Bool
}

public struct VenueForm: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let venueID: String
    public let title: String
    public let instructions: String
    public let fields: [VenueFormField]
    public let attachments: [AttachmentRequirement]
    public let audienceSummary: String
}

public struct VenueFormField: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let label: String
    public let helpText: String?
    public let kind: FieldKind
    public let isRequired: Bool
    public let defaultValue: String?
    public let choices: [String]
    public let maxLength: Int?
}

public enum FieldKind: String, Codable, Sendable {
    case singleLine, longText, singleChoice, multipleChoice, authors, consent
}

public enum FieldValue: Hashable, Codable, Sendable {
    case text(String)
    case choices([String])
    case authors([String])
    case consent(Bool)
    public var displayText: String
}

public struct AttachmentRequirement: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let label: String
    public let isRequired: Bool
    public let allowedExtensions: [String]
    public let maxBytesPerFile: Int
    public let maxFileCount: Int
    public let helpText: String?
}

public struct DraftAttachment: Identifiable, Hashable, Sendable {
    public let id: UUID
    public let requirementID: String?
    public let fileName: String
    public let contentType: String
    public let byteCount: Int
    public let data: Data
}

public struct SubmissionDraft: Hashable, Sendable {
    public let venueID: String
    public var values: [String: FieldValue]
    public var attachments: [DraftAttachment]
}

public struct TaskItem: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let title: String
    public let paperID: String?
    public let paperTitle: String?
    public let dueDate: Date?
    public let kind: TaskKind
    public let source: TaskSource
    public var isCompleted: Bool
}

public enum TaskKind: String, Codable, Sendable { case read, annotate, write, decide, review }
public enum TaskSource: String, Codable, Sendable { case sample, local, liveAssignment }
```

### 4.3 Write-shaped flows

Every reply, submission, or live task completion must pass through: draft -> prepare (server
validates and returns a `WritePreview` carrying a single-use confirmation token and an
idempotency key) -> app shows preview with exact content and audience -> user explicitly confirms
-> confirm. No confirm call without a preview. Preview tokens expire (15 minutes).

```swift
public enum WriteKind: String, Codable, Sendable { case reply, submission, taskCompletion }

public struct WriteAudience: Hashable, Codable, Sendable {
    public let identifier: String
    public let displayName: String
    public let detail: String
}

public struct PreviewField: Hashable, Codable, Sendable {
    public let label: String
    public let value: String
}

public struct PreviewAttachment: Hashable, Codable, Sendable {
    public let name: String
    public let byteCount: Int
    public let contentType: String
    public let requirementLabel: String?
}

public struct WritePreview: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let kind: WriteKind
    public let title: String
    public let summary: String
    public let destination: String
    public let audience: WriteAudience
    public let fields: [PreviewField]
    public let attachments: [PreviewAttachment]
    public let warnings: [String]
    public let confirmationToken: String
    public let idempotencyKey: String
    public let expiresAt: Date
    public let isMock: Bool
}

public struct WriteReceipt: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let kind: WriteKind
    public let acceptedAt: Date
    public let destination: String
    public let audience: WriteAudience
    public let idempotencyKey: String
    public let isMock: Bool
    public let message: String
}

public struct ReplyDraft: Hashable, Sendable {
    public let forumID: String
    public let parentID: String?
    public let body: String
    public let audience: WriteAudience
}
```

Confirmation rules enforced by the service and tested:

- `confirm*` rejects a token that is unknown, wrong kind, expired, or already consumed
  (`confirmationInvalid` / `previewExpired`).
- Replaying a confirm with the same idempotency key returns the original receipt and performs no
  second side effect; concurrent duplicate confirms return `duplicateRequest` or the same receipt,
  never two objects.
- Sample mode confirm creates only a mock receipt (and, for replies, a mock `CommentNode` marked
  `isMock: true` in the in-memory sample overlay). It never performs network I/O.
- Live confirm is unreachable while the corresponding capability is not `.supported`.

### 4.4 Service interface

```swift
public protocol AltReviewService: Sendable {
    var mode: AppMode { get }
    func capabilities() async -> CapabilityMatrix
    func feed(_ query: FeedQuery) async throws -> Page<Paper>
    func paper(id: String) async throws -> Paper
    func discussion(forumID: String, cursor: String?) async throws -> Page<CommentNode>
    func paperPDF(id: String) async throws -> Data
    func venues() async throws -> [Venue]
    func submissionForm(venueID: String) async throws -> VenueForm
    func replyAudiences(forumID: String) async throws -> [WriteAudience]
    func tasks() async throws -> [TaskItem]
    func prepareReply(_ draft: ReplyDraft) async throws -> WritePreview
    func confirmReply(_ preview: WritePreview) async throws -> WriteReceipt
    func prepareSubmission(_ draft: SubmissionDraft) async throws -> WritePreview
    func confirmSubmission(_ preview: WritePreview) async throws -> WriteReceipt
    func prepareTaskCompletion(taskID: String) async throws -> WritePreview
    func confirmTaskCompletion(_ preview: WritePreview) async throws -> WriteReceipt
}

public struct ServiceConfiguration: Sendable {
    public var liveReadsApproved: Bool
    public var liveWritesApproved: Bool
    public var liveTasksApproved: Bool
    public var attachmentUploadsApproved: Bool
    public static let disabledLive: ServiceConfiguration
}

public enum AltReviewServiceFactory {
    public static func make(mode: AppMode,
                            configuration: ServiceConfiguration = .disabledLive) -> any AltReviewService
}
```

- `feed` and search share `FeedQuery`; `searchText` searches title, authors, keywords, abstract,
  venue, and editorial gist. `topic` filters by editorial topic or keyword; `venueID` filters by
  venue. Results are deterministic and stable.
- `tasks()` returns synthetic sample tasks in sample mode. In live mode it throws
  `capabilityUnavailable(.liveTaskSync, ...)`; the app keeps local tasks in its own store.
- `paperPDF` returns synthetic PDF bytes in sample mode (valid single-page PDF for every sample
  paper, or `.unsupported` if not available) and is gated in live mode.
- `AltReviewServiceFactory.make(mode: .live, configuration: .disabledLive)` returns a gated
  service whose reads/writes throw `capabilityUnavailable` with `.requiresOfficialApproval` and
  whose `capabilities()` reports that state. It must not construct or touch a network transport.

### 4.5 Synthetic fixtures

`SampleFixtures` (or equivalent public fixture source) must provide:

- Six synthetic papers matching the design study:
  1. Small Models, Long Contexts — Efficiency — MERIDIAN 2026
  2. Calibrating Uncertainty in Multi-Agent Debate — Agents — Cognition & Systems 2026
  3. What Makes a Retrieval Good? — Retrieval — Systems 2026
  4. The Quiet Cost of Always-On Assistants — HCI — Human Factors 2026
  5. Sparse Memory for Long-Horizon Agents — Agents — MERIDIAN 2026
  6. Interfaces That Wait: Designing for Reflection — HCI — Cognition & Systems 2026

  Each has fictional authors (synthetic names, no real people or institutions), a gist, three
  abstract paragraphs, three key points, reading minutes, and a cover index 0–4. The abstract
  field joins the three paragraphs. No real paper text, no real author names.
- Topics: All, Efficiency, Agents, Retrieval, HCI.
- Six tasks, one per paper: pending `t1` Skim & annotate, `t2` Write your take, `t3` Decide: cite or
  skip; done `t4`–`t6`. `source: .sample`.
- Four fictional venues: MERIDIAN 2026, Cognition & Systems 2026, Human Factors 2026, Systems 2026.
- Venue-specific submission forms for at least two venues with different fields and attachment
  rules, for example:
  - MERIDIAN 2026: title, abstract (long text), authors, keywords, primary area (choice), PDF
    (required, `.pdf`, max 20 MB), consent checkbox.
  - Cognition & Systems 2026: title, abstract, authors, track (choice), artifact link (optional),
    PDF (required, max 10 MB), supplementary material (optional, up to 2 files, `.pdf`/`.zip`,
    max 20 MB each), consent checkbox.
- Threaded discussions for every paper: at least one top-level comment with nested replies,
  synthetic authors, safe plain/Markdown bodies, deterministic dates. No real names or content.
- Reply audiences for sample forums: e.g. "Everyone" (`readers:everyone`) and "Paper readers"
  (`readers:paperReaders`) with distinct identifiers and details.
- Valid minimal synthetic PDF bytes for each sample paper, clearly marked as synthetic sample
  content, for exercising the safe PDF reader.

## 5. Theme contract (`App/Themes`)

The theme layer owns only `App/Themes`. It must build without importing app screens and expose:

```swift
public enum Theme: String, CaseIterable, Codable, Sendable, Identifiable {
    case margin, nocturne, tempo
    public var id: String { rawValue }
    public var displayName: String      // Margin, Nocturne, Tempo
    public var tagline: String
    public var palette: ThemePalette
    public var typography: ThemeTypography
    public var layout: ThemeLayout
    public var motion: ThemeMotion
}

@MainActor @Observable public final class ThemeStore {
    public var theme: Theme
    public init(defaults: UserDefaults = .standard)
}
```

- `ThemeStore` persists to one UserDefaults key (`altreview.theme.v1`) and defaults to `.margin`.
- The active theme is available through `EnvironmentValues.theme` (with a `.theme(_:)` view
  modifier or root injection) and `ThemeStore` is injected with `.environment(themeStore)`.
- `ThemePalette` exposes semantic `Color` tokens covering all three design studies: background,
  surface, surfaceSecondary, textPrimary, textSecondary, textMuted, accent, accentForeground,
  highlight, line, danger, success, stage, toastBackground, toastForeground, checkLine, focusRing,
  and cover colors (5). No screen hard-codes hex colors.
- `ThemeTypography` exposes Dynamic Type–relative `Font` tokens for display, large title, title,
  headline, body, serif body/abstract, callout, subheadline, footnote, caption, mono/metadata,
  row title, read title, and sheet title. Fonts are bundled OFL files (Literata + Manrope;
  Bricolage Grotesque + Geist + JetBrains Mono; Gabarito + Onest) and registered so they render.
- `ThemeLayout` exposes spacing scale, content inset, card/sheet/control corner radii, search
  height, primary button height, minimum tap target (44), tab bar style (Tempo floating dock vs
  standard), and grid/list metrics.
- `ThemeMotion` exposes native SwiftUI animations/transitions for screen entrance, press
  feedback, toast, sheet, and numeric content transitions, all honoring Reduce Motion:
  `screenAnimation(reduceMotion:)`, `pressAnimation(reduceMotion:)`, `toastAnimation(reduceMotion:)`,
  `screenTransition(reduceMotion:)` (identity/no animation when reduced).
- `ThemePickerView` is an accessible picker (segmented/list/cards) for Margin, Nocturne, Tempo
  with name, tagline, and palette preview; 44pt targets; VoiceOver labels and selected trait.
- `AltReviewMark` and `WordmarkView` render the original altreview page-and-check mark and the
  "altreview" wordmark in the active theme.
- Shared themed components used by app screens (props are plain values/closures; theme layer may
  import `AltReviewKit` for `Paper`/`TaskItem`):
  - `ThemedSearchField(text: Binding<String>, placeholder: String)` — accessible search field,
    48pt height, clear button.
  - `TopicChip(title: String, isSelected: Bool, action: () -> Void)` — selected accessibility trait.
  - `CoverStoryCard(paper: Paper, isSaved: Bool, onOpen: () -> Void, onToggleSaved: () -> Void)`.
  - `PaperRow(paper: Paper, index: Int?, isSaved: Bool, onOpen: () -> Void, onToggleSaved: () -> Void)`
    and `PaperShelfTile(paper: Paper, isSaved: Bool, onOpen: () -> Void, onToggleSaved: () -> Void)`
    for Tempo's two-column shelf.
  - `GistCard(text: String)` (Margin highlighter / Nocturne signal / Tempo lilac panel),
    `AbstractSection(paper: Paper)` (safe text only; Margin drop-cap; Nocturne numbered
    paragraphs; Tempo body), `KeyPointsCard(points: [String])`.
  - `NextStepCard(task: TaskItem?, isCompleted: Bool, reminderDate: Date?, onToggleComplete: () -> Void, onSetReminder: () -> Void, onAddToCalendar: (() -> Void)?)`.
  - `UpcomingReminderCard(taskTitle: String, paperTitle: String?, reminderDate: Date, countdown: String, onEdit: () -> Void, onAddToCalendar: () -> Void)`.
  - `TaskRow(task: TaskItem, reminderDate: Date?, countdown: String?, onToggle: () -> Void, onBell: () -> Void)`.
  - `ThemedButton(title: String, systemImage: String?, style: .primary/.secondary/.destructive, isLoading: Bool, isEnabled: Bool, action: () -> Void)`.
  - `ThemedFormField` primitives for single-line, long text, picker/multiple choice, authors, and
    consent, plus `AttachmentRow(name: String, detail: String, onRemove: (() -> Void)?)`.
  - `ThemedSheetScaffold(title: String, onCancel: () -> Void, onConfirm: (() -> Void)?, confirmTitle: String, confirmEnabled: Bool, isLoading: Bool, content: () -> Content)`.
  - `ModeBadge(text: String, isSample: Bool)` for the explicit sample/live label.
  - `ToastView(message: String, style: .info/.success/.error)`.
  - `CountdownText(date: Date)` — updates and uses numeric content transition only when Reduce
    Motion is off.
- If a component is not ready, integration may compose screens from tokens directly; names above
  are the preferred contract so integration can consume the layer with minimal changes.

`project.yml` integration adds `App/Themes` to the app target sources and bundles
`App/Themes/Fonts` as resources. Font registration is handled by the theme layer or via Info.plist
keys supplied by the theme thread.

## 6. App integration (`App/Sources/altreview`)

### 6.1 Navigation and screens

- Root: `TabView` with two tabs, **Read** and **Tasks** (pending-count badge), each with its own
  `NavigationStack`. Root injects `ThemeStore`, theme environment, and `AppModel`.
- Read (Feed): wordmark, mode badge, settings button; search field; topic chips (All, Efficiency,
  Agents, Retrieval, HCI) and saved filter; conference/venue selector entry; featured cover story
  plus remaining papers (Margin/Nocturne rows, Tempo shelf tiles); loading skeleton, error state
  with retry, no-results empty state with reset, and "Load more" pagination when a next cursor
  exists. Search covers title, authors, keywords, venue, gist. Topic and venue filters combine.
- Reading: pushed paper screen hides the tab bar; sticky top bar with back, "Reading", and
  bookmark toggle; metadata (topic, read time, venue, pages/date); title; authors; gist (if
  editorial); safe abstract; key points (if any); PDF open button when `pdfAvailable` and the
  capability is supported (opens a PDFKit view with size/type checks); "Next step" card with
  linked task completion and reminder set/edit/calendar export; "Discussion" entry with count.
- Discussion: threaded comments with indentation, collapse/expand, deleted-author handling,
  mock badges on sample-authored replies, and a Reply button. Reply composer requires non-empty
  body and an explicitly chosen audience (no silent default). Preview shows destination, parent,
  body, audience, mock/live label, and warnings; Confirm requires an explicit confirmation dialog
  repeating audience and that sample mode sends nothing; button disabled while in flight;
  duplicate confirms are prevented; receipt shown and thread refreshed.
- Tasks: pending count; next-reminder card; pending task rows with checkbox, title, linked paper,
  due/reminder meta, bell; collapsible Completed group; empty state with "Browse papers"; "Add
  task" for a local task (title, optional paper, optional due date). Sample tasks are seeded in
  sample mode. Live assignment tasks are not fetched; task completion of live assignments is
  gated. Local task completion toggles local state. Completion is undoable.
- Reminder sheet: task/paper context; presets "In 3 hours", "Tomorrow, 9 AM", "In 3 days"; date
  and time pickers (48pt); validation rejects past times with inline error and keeps sheet open;
  local-only note; Save/Update schedules a private local notification with generic copy
  ("altreview reminder", no paper or task details); Remove cancels the notification and clears the
  reminder. Notification permission is requested only when saving a reminder and is never
  required to use the app; denied permission shows a non-blocking note and keeps the on-device
  reminder visible in the app.
- Calendar export has two equivalent paths, both matching the design study's constraints: (a)
  write-only EventKit export of one event titled "altreview reminder" starting at the deadline and
  lasting one hour with a 15-minute display alarm and generic notes "altreview reminder"; and
  (b) a generated `.ics` file (`PRODID:-//altreview//Reader//EN`, UID
  `altreview-reminder-<exportID>-<ts>@altreview.local`, one-hour `VEVENT`, `VALARM` display trigger
  `-PT15M`, SUMMARY and DESCRIPTION "altreview reminder", filename
  `altreview-reminder-<exportID>.ics`) shared via the system share sheet. Both start at the task's
  deadline or, if it has no deadline, the saved reminder time. The file uses a fresh, opaque export
  identifier. Neither path may include paper, author, task, venue, or account details.
- Venues (conference selection): list of venues with deadline/accepting state; selecting a venue
  filters the feed by it; each venue with a form offers "Submit paper". Venues screen reachable
  from the Read header and from submission entry points. Empty/error/loading states.
- Submission: dynamic venue-specific form rendered from `VenueForm` (all `FieldKind`s), inline
  validation for required fields/limits, attachment picker (`.fileImporter`) enforcing allowed
  extensions, per-file byte cap, and max count, with clear errors. Preview screen lists every
  field value, audience summary, attachment names/sizes, warnings, and mock/live label. Confirm
  is an explicit confirmation dialog; disabled while in flight; duplicate prevention via
  idempotency key and single-use token; receipt screen states clearly whether anything was sent
  (sample: nothing sent). Live submission shows the capability gate instead of the form when not
  supported. Drafts are kept in memory per venue while the flow is open.
- Settings (sheet): Theme picker; mode selector (Sample / Live) with confirmation and explanation;
  capability matrix (supported, local-only, requires approval, unsupported with reasons);
  privacy statement (no analytics, no developer server, on-device data, direct OpenReview
  requests only when live and authorized); brand/independence line; clear-local-data action with
  confirmation scoped to the current mode namespace.

### 6.2 Local storage and separation

- `LocalStore` persists per-mode state under Application Support `altreview/<mode>/`:
  saved paper IDs, tasks (including local tasks and completion state), reminder metadata, and
  mock receipts/replies needed to keep sample state coherent. Theme preference lives in
  UserDefaults via `ThemeStore`; no other preferences are required.
- The app never writes to a shared namespace: sample and live stores are distinct instances and
  switching mode swaps the active store and service. Live mode starts empty.
- No analytics, telemetry, crash reporting, developer backend, cookies, or third-party network
  calls. `URLSession` is used only by the live OpenReview service when authorized; sample mode
  and previews make zero network requests.

### 6.3 Safe content rendering

- Paper titles, abstracts, comments, and form values are untrusted text. Render with SwiftUI
  `Text` / `AttributedString(markdown:)`; never inject HTML, never use `WKWebView` or
  `UIWebView`, never execute scripts, never auto-load remote images.
- Sanitize control characters and cap displayed text length; links, if present, are limited to
  `https` and opened externally only after confirmation.
- PDFs are loaded with PDFKit from bounded `Data` after type/size checks; no remote PDF loading
  in sample mode.

### 6.4 Motion and accessibility

- Use native SwiftUI motion (`withAnimation`, `Animation.spring/snappy/smooth`, transitions,
  `matchedGeometryEffect` where useful, `contentTransition`, symbol effects) through
  `ThemeMotion`. Every animation and transition checks `accessibilityReduceMotion`; with Reduce
  Motion on, transitions are identity/instant and countdown/numeric effects do not animate.
- 44pt minimum targets, Dynamic Type support through theme fonts, VoiceOver labels/hints for all
  controls (including icon-only buttons and custom checks/chips), selected/expanded/checked
  traits, accessible error announcements, focus order in sheets, and a visible focus state for
  custom controls. Color is never the only state indicator.

## 7. Acceptance criteria

Safety and separation:

- AC1 Sample mode is the default, visibly labeled on primary screens, and makes zero network
  requests; fixtures are synthetic.
- AC2 Live mode is explicit, requires confirmation to switch, never shows sample data, starts
  with its own empty local namespace, and reports capability gates accurately.
- AC3 With default build flags, live reads/writes throw capability-unavailable errors and no
  network transport is created; live task sync is reported unsupported.
- AC4 No analytics, developer backend, third-party SDK, remote push, or people directory exists.
- AC5 Sample reply/submission/task-completion confirmations create mock receipts only and clearly
  state that nothing was sent.

Write safety:

- AC6 Reply, submission, and live task completion each require a preview carrying content,
  destination, audience, warnings, confirmation token, and idempotency key.
- AC7 Confirm rejects expired, unknown, wrong-kind, and reused tokens; replay with the same
  idempotency key returns the same receipt with no duplicate side effect; concurrent confirms
  cannot create duplicates; UI disables confirm while in flight.
- AC8 Submission forms are venue-specific; required fields, field limits, attachment extensions,
  per-file size, and file count are validated before preview; attachments are listed in preview.
- AC9 Reply audience must be explicitly chosen; preview and confirmation repeat the audience.

Product flows:

- AC10 Feed supports search (title, authors, keywords, venue, gist), topic chips, venue filter,
  saved filter, pagination, loading/error/empty/no-results states.
- AC11 Reading shows metadata, title, authors, gist, safe abstract, key points, bookmark save
  state, linked next step/reminder, PDF path when supported, and discussion entry; hides tab bar.
- AC12 Discussion renders nested replies, handles deleted authors, marks mock replies, and shows
  newly confirmed mock replies.
- AC13 Tasks show pending count, next reminder, pending rows, collapsible completed group, empty
  state, local task add, completion/undo, and per-task reminder bell.
- AC14 Reminders validate future time, schedule generic local notifications, support edit/remove,
  show countdown/overdue, and export a generic one-hour calendar entry with 15-minute alarm
  through both EventKit and an equivalent `.ics` file, with no task/paper/venue details.
- AC15 Venue selection filters the feed; venues with forms expose submission; gated venues show
  capability explanation.
- AC16 Theme picker switches Margin, Nocturne, and Tempo live, persists choice, and all screens
  render in all three themes using tokens/components (no hard-coded colors).
- AC17 Motion uses native SwiftUI resources and disables/reduces under Reduce Motion.
- AC18 Accessibility: 44pt targets, Dynamic Type, VoiceOver labels/traits, focus order, error
  announcements, accessible theme picker.
- AC19 Safe rendering: no HTML/WebView/script execution; only https links with confirmation;
  PDF bounded and type-checked; content length capped.

Verification:

- AC20 `swift test --package-path Packages/AltReviewKit` passes with synthetic fixtures and mocked
  transport only, covering reads, filtering, readers/nonreaders, retry policy, capabilities,
  preview/confirm/idempotency/duplicate prevention, venue forms, attachments, fixtures, and
  sample/live separation.
- AC21 Combined app builds and app unit tests pass in macOS CI (`xcodegen generate`,
  `xcodebuild build/test` for an iOS simulator) with no network in tests; SwiftLint strict with
  baseline and SwiftFormat lint pass for covered roots.
- AC22 Docs describe setup, test commands, architecture, and the exact verification gaps
  (simulator run on this Linux orb, live service access, App Store submission items).

## 8. Verification and known gaps

The Linux orb has a Swift 6.4.4 toolchain for package tests but no Xcode or iOS Simulator, so
package tests and static lint/format checks run here; app build, simulator run, and UI checks run
in macOS CI (`.github/workflows/ios-build.yml`) or on a Mac. Live OpenReview behavior cannot be
verified without written approval, OIDC client registration, and credentials; this build never
contacts live services. App Store submission items (privacy policy URL, final brand approval,
UGC reporting/moderation contact if live replies are enabled, App Review review of gated
features) remain external and must be reported as unverified until completed.
