# altreview themes (`App/Themes`)

Native SwiftUI implementation of the three design directions from the reader study:
**Margin** (editorial daylight), **Nocturne** (night lab), and **Tempo** (sunny and tactile).
Everything here is self-contained under `App/Themes`; screens compose these tokens and
components from the app target.

## Integration

Add `App/Themes` to the app target sources and `App/Themes/Fonts` as resources (already done in
`project.yml`). Fonts are registered at runtime with CoreText by `ThemeFontRegistrar`; no
`UIAppFonts` Info.plist entries are required. `.theme(_:)` and `ThemeHost` call
`ThemeFontRegistrar.registerIfNeeded()` automatically. If you inject only
`.environment(\.theme, theme)` manually, call `ThemeFontRegistrar.registerIfNeeded()` once at launch.

```swift
@State private var themeStore = ThemeStore()

TabView { /* ... */ }
    .environment(themeStore)
    .theme(themeStore.theme)          // environment + preferredColorScheme + tint + background
```

`ThemeHost { RootView() }` is an optional convenience root that owns a `ThemeStore` and applies
both injections. `ThemePickerView(selection: $store.theme)` (use `@Bindable var store`) or
`ThemeMenuPicker(selection: $store.theme)` switches themes; the choice persists under
`UserDefaults` key `altreview.theme.v1` and defaults to `.margin`.

## Fonts

Bundled OFL static instances in `App/Themes/Fonts` (licenses alongside as `*-OFL.txt`):

- Literata: `Literata-Regular`, `Literata-Medium`, `Literata-SemiBold`, `Literata-Bold`,
  `Literata-Italic`, `Literata-SemiBoldItalic`
- Manrope: `Manrope-Regular`, `Manrope-Medium`, `Manrope-SemiBold`, `Manrope-Bold`,
  `Manrope-ExtraBold`
- Bricolage Grotesque: `BricolageGrotesque-Medium`, `BricolageGrotesque-SemiBold`,
  `BricolageGrotesque-Bold`
- Geist: `Geist-Regular`, `Geist-Medium`, `Geist-SemiBold`, `Geist-Bold`
- JetBrains Mono: `JetBrainsMono-Regular`, `JetBrainsMono-Medium`, `JetBrainsMono-SemiBold`,
  `JetBrainsMono-Bold`
- Gabarito: `Gabarito-SemiBold`, `Gabarito-Bold`, `Gabarito-ExtraBold`, `Gabarito-Black`
- Onest: `Onest-Regular`, `Onest-Medium`, `Onest-SemiBold`, `Onest-Bold`

All `.ttf` files are copied as resources; `ThemeFontRegistrar.fontFileNames` lists every basename.

## Public API

### Core tokens

- `Theme` (`String`, `CaseIterable`, `Codable`, `Sendable`, `Identifiable`): `.margin`,
  `.nocturne`, `.tempo`; `id`, `displayName`, `tagline`, `palette`, `typography`, `layout`,
  `motion`, `colorScheme`.
- `ThemeStore` (`@MainActor @Observable public final class`): `theme`, `init(defaults:)`,
  `storageKey`.
- `EnvironmentValues.theme`, `View.theme(_:)`, `View.themeBackground()`, `ThemeHost`.
- `ThemePalette`: `background`, `surface`, `surfaceSecondary`, `textPrimary`, `textSecondary`,
  `textMuted`, `accent`, `accentText`, `accentForeground`, `accentSoft`, `highlight`,
  `highlightForeground`, `danger`, `success`, `secondaryAccent`, `stage`, `coverColors` (5),
  `line`, `focusRing`, `sheetBackground`, `sheetSoft`, `sheetLine`, `fieldBackground`, `grabber`,
  `checkLine`, `toastBackground`, `toastForeground`, `selectionBackground`, `selectionText`,
  `scrim`, `navBackground`, `tabBarBackground`, `tabBarActiveBackground`,
  `tabBarActiveForeground`, `tabBarInactive`, `tabBarBadgeBackground`, `tabBarBadgeForeground`,
  `primaryButtonBackground`, `primaryButtonForeground`, `saveButtonBackground`,
  `saveButtonForeground`, `selectedControlBackground`, `selectedControlForeground`,
  `chipBackground`, `chipForeground`, `markBackground`, `markInk`, `markAccent`.
- `ThemeTypography`: `font(for:)`, `tracking(for:)`, `lineSpacing(for:)`, `spec(for:)` and
  Dynamic Type-relative `Font` properties `display`, `largeTitle`, `title`, `headline`, `body`,
  `serifBody`, `callout`, `subheadline`, `footnote`, `caption`, `mono`, `rowTitle`, `readTitle`,
  `sheetTitle`, plus `wordmark`, `meta`, `index`, `button`, `field`, `dropCap`, `countdownTime`,
  `statusPill`, `chip`, `gistLabel`, `keyPoint`, `coverInitials`, `stat`.
- `ThemeLayout`: `spacingScale`, `contentInset`, `readInset`, `cardCornerRadius`,
  `sheetCornerRadius`, `controlCornerRadius`, `fieldCornerRadius`, `chipCornerRadius`,
  `searchCornerRadius`, `searchHeight`, `primaryButtonHeight`, `minTapTarget` (44), `fieldHeight`,
  `cardPadding`, `sectionSpacing`, `gridSpacing`, `listRowSpacing`, `toastBottomInset`,
  `tabBarStyle`, `buttonIsCapsule`, `iconButtonShape`, `searchBorderWidth`, `cardBorderWidth`,
  `cardShadowColor`, `cardShadowRadius`, `cardShadowY`, `floatingShadowColor`,
  `floatingShadowRadius`, `floatingShadowY`.
- `ThemeMotion`: `screenAnimation(reduceMotion:)`, `screenTransition(reduceMotion:)`,
  `pressAnimation(reduceMotion:)`, `toastAnimation(reduceMotion:)`, `toastTransition(reduceMotion:)`,
  `sheetAnimation(reduceMotion:)`, `tabAnimation(reduceMotion:)`, `numericAnimation(reduceMotion:)`,
  `numericTransition(reduceMotion:)`, `themeSwitchAnimation`, `primaryPressScale`,
  `iconButtonPressScale`, `screenEntranceOffset`, `screenEntranceScale`. All animations return
  `nil` and transitions return `.identity` / opacity when Reduce Motion is on.
- `View.themeScreenEntrance()`, `View.themeToast(_:bottomInset:)`, `View.themedSheet()`,
  `ThemePressButtonStyle`, `ThemeRowButtonStyle`.

### Brand and picker

- `AltReviewMark(size:)`, `WordmarkView()`, `ModeBadge(text:isSample:)`.
- `ThemePickerView(selection: Binding<Theme>)`, `ThemeMenuPicker(selection: Binding<Theme>)`.
- `ThemePreviewView(theme:)` and `#Preview` blocks for all three themes.

### Shared components

Exact call labels (memberwise initializers are internal, available because `App/Themes` compiles in
the app target):

- `ThemedSearchField(text: Binding<String>, placeholder: String)`
- `TopicChip(title: String, isSelected: Bool, action: () -> Void)`
- `CoverStoryCard(paper: Paper, isSaved: Bool, onOpen: () -> Void, onToggleSaved: () -> Void)`
- `PaperRow(paper: Paper, index: Int?, isSaved: Bool, onOpen: () -> Void, onToggleSaved: () -> Void)`
- `PaperShelfTile(paper: Paper, isSaved: Bool, onOpen: () -> Void, onToggleSaved: () -> Void)`
- `GistCard(text: String)`
- `AbstractSection(paper: Paper)`
- `KeyPointsCard(points: [String])`
- `NextStepCard(task: TaskItem?, isCompleted: Bool, reminderDate: Date?, onToggleComplete: () -> Void, onSetReminder: () -> Void, onAddToCalendar: (() -> Void)?)`
- `UpcomingReminderCard(taskTitle: String, paperTitle: String?, reminderDate: Date, countdown: String, onEdit: () -> Void, onAddToCalendar: () -> Void)`
- `TaskRow(task: TaskItem, reminderDate: Date?, countdown: String?, onToggle: () -> Void, onBell: () -> Void)`
- `ThemedButton(title: String, systemImage: String?, style: ThemedButtonStyle, isLoading: Bool, isEnabled: Bool, action: () -> Void)` with `.primary`, `.secondary`, `.destructive`, `.save`
- `ThemedIconButton(label: String, systemImage: String, isActive: Bool, fillsWhenActive: Bool = false, action: () -> Void)`
- `ThemedCheckbox(label: String, isOn: Bool, action: () -> Void)`
- `ThemedTextField(title: String, text: Binding<String>, placeholder: String = "", helpText: String? = nil, errorText: String? = nil)`
- `ThemedTextArea(title: String, text: Binding<String>, placeholder: String = "", helpText: String? = nil, errorText: String? = nil)`
- `ThemedSingleChoiceField(title: String, options: [String], selection: Binding<String?>, helpText: String? = nil)`
- `ThemedMultiChoiceField(title: String, options: [String], selection: Binding<Set<String>>, helpText: String? = nil)`
- `ThemedAuthorsField(title: String, authors: Binding<[String]>, helpText: String? = nil)`
- `ThemedConsentField(title: String, isOn: Binding<Bool>, helpText: String? = nil)`
- `AttachmentRow(name: String, detail: String, onRemove: (() -> Void)?)`
- `ThemedSheetScaffold(title: String, onCancel: () -> Void, onConfirm: (() -> Void)?, confirmTitle: String, confirmEnabled: Bool, isLoading: Bool, content: () -> Content)`
- `ToastView(message: String, style: ToastStyle)` with `.info`, `.success`, `.error`
- `CountdownText(date: Date)`

`Paper`/`TaskItem` come from `AltReviewKit`. Components render plain text only, use 44pt minimum
targets, provide VoiceOver labels/values/selected traits, and respect Reduce Motion. The preview
surface uses synthetic placeholder copy only and makes no network requests.
