import AltReviewKit
import SwiftUI

/// Preferences, privacy and capabilities for the active mode.
struct SettingsView: View {
    /// The current theme and its persisted setting.
    @Environment(ThemeStore.self) private var themeStore
    /// Shared on-device state and service selection.
    @Environment(AppModel.self) private var model
    /// Closes settings.
    @Environment(\.dismiss) private var dismiss
    /// Opens the mode confirmation dialog.
    @State private var confirmMode = false
    /// Opens the local-data erasure confirmation dialog.
    @State private var confirmClear = false
    /// Blocks overlapping changes to the active namespace.
    @State private var isWorking = false

    /// The active theme updates while the sheet is open.
    private var theme: Theme { themeStore.theme }

    /// The destination of a mode switch.
    private var destination: AppMode { model.mode == .sample ? .live : .sample }

    /// The settings sheet with confirmation for state changes.
    var body: some View {
        VStack(spacing: 0) {
            SheetHeaderView(title: "Settings") { dismiss() }
            ScrollView { settings.padding(theme.layout.contentInset) }
        }
        .background(theme.palette.sheetBackground.ignoresSafeArea())
        .theme(theme)
        .confirmationDialog("Switch to \(destination.rawValue) mode?", isPresented: $confirmMode, titleVisibility: .visible) {
            Button("Switch mode") { Task { await switchMode() } }
        } message: {
            Text("Sample and Live keep separate data. Live OpenReview access is disabled in this build.")
        }
        .confirmationDialog("Clear \(model.mode.rawValue) data?", isPresented: $confirmClear, titleVisibility: .visible) {
            Button("Clear local data", role: .destructive) { Task { await clearLocalData() } }
        } message: {
            Text("This removes bookmarks, local tasks, reminders, and any sample replies for this mode only.")
        }
    }

    /// The theme picker, mode controls and disclosure of capabilities.
    private var settings: some View {
        @Bindable var store = themeStore
        return VStack(alignment: .leading, spacing: 16) {
            heading("Appearance")
            ThemePickerView(selection: $store.theme)
            heading("Data mode")
            AppModeBadge(mode: model.mode)
            AppButton(title: "Switch to \(destination.rawValue.capitalized)", style: .secondary, isEnabled: !isWorking) {
                confirmMode = true
            }
            DisclosureGroup("Capabilities") { capabilities }
            heading("Privacy")
            Text("altreview has no analytics or developer server. Local data stays on this device. Only an authorized Live mode would request data directly from OpenReview.")
            Text("altreview is an independent reader and is not affiliated with or endorsed by OpenReview.")
            AppButton(title: "Clear local data", systemImage: "trash", style: .destructive, isEnabled: !isWorking) {
                confirmClear = true
            }
        }
        .font(theme.typography.body)
        .foregroundStyle(theme.palette.textPrimary)
    }

    /// Lists supported and disabled features with their reasons.
    private var capabilities: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(Feature.allCases, id: \.self) { feature in
                if let state = model.capabilityState(for: feature) {
                    Text("\(feature.rawValue): \(CapabilityText.description(for: state))")
                        .font(theme.typography.footnote)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// An accessibility heading for a settings section.
    private func heading(_ title: String) -> some View {
        Text(title).font(theme.typography.title).accessibilityAddTraits(.isHeader)
    }

    /// Switches data namespaces after confirmation.
    private func switchMode() async {
        guard !isWorking else { return }
        isWorking = true
        defer { isWorking = false }
        await model.switchMode(to: destination)
    }

    /// Clears only the active mode after confirmation.
    private func clearLocalData() async {
        guard !isWorking else { return }
        isWorking = true
        defer { isWorking = false }
        await model.clearLocalData()
        await model.reloadFeed()
    }
}
