import AltReviewKit
import SwiftUI

/// Lists local and sample tasks, with reminders and linked reading.
struct TasksView: View {
    /// The selected tab.
    @Binding var selectedTab: AppTab
    /// Opens Settings.
    @Binding var showSettings: Bool
    /// The task navigation path.
    @Binding var tasksPath: NavigationPath
    /// The active theme.
    @Environment(\.theme) private var theme
    /// The shared application model.
    @Environment(AppModel.self) private var model
    /// The task being edited.
    @State private var reminderTask: TaskItem?
    /// Whether the add sheet is open.
    @State private var isAdding = false
    /// Whether completed tasks are expanded.
    @State private var completedExpanded = false
    /// A pending live task completion.
    @State private var preview: WritePreview?
    /// The file ready to export.
    @State private var export: ICSExportSheet.Export?

    /// The task list with its scoped sheets.
    var body: some View {
        list
            .refreshable { await model.loadTasks() }
            .sheet(item: $reminderTask) { task in
                ReminderSheet(task: task)
            }
            .sheet(isPresented: $isAdding) {
                AddTaskSheet(paperOptions: model.papers)
            }
            .sheet(item: $export) { file in
                ICSExportSheet(url: file.url)
            }
            .sheet(item: $preview) { value in
                WriteConfirmationSheet(preview: value, confirmAction: model.confirmTaskCompletion)
            }
    }

    /// The scrollable task surface.
    private var list: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: theme.layout.sectionSpacing) {
                header
                AppModeBadge(mode: model.mode)
                if model.mode == .live {
                    Text("Live assignment sync and new-task alerts are unavailable. Tasks you add stay on this device.")
                        .font(theme.typography.footnote)
                        .foregroundStyle(theme.palette.textSecondary)
                }
                if model.tasksAreLoading, model.tasks.isEmpty {
                    LoadingStateView(label: "Loading tasks")
                } else if let error = model.tasksError {
                    ErrorStateView(title: "Couldn't load tasks", message: error) {
                        Task { await model.loadTasks() }
                    }
                } else {
                    taskSections
                }
            }
            .padding(theme.layout.contentInset)
        }
        .background(theme.palette.background.ignoresSafeArea())
        .tabBarScrollEdge()
        .tabBarClearance()
        .toolbar(.hidden, for: .navigationBar)
    }

    /// The title, pending count and actions.
    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                BrandWordmarkView(markSize: 28)
                Spacer()
                AppIconButton(systemImage: "plus", accessibilityLabel: "Add task") { isAdding = true }
                AppIconButton(systemImage: "gearshape", accessibilityLabel: "Settings") { showSettings = true }
            }
            Text("Tasks")
                .font(theme.typography.display)
                .foregroundStyle(theme.palette.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Text("\(model.pendingTaskCount) pending")
                .font(theme.typography.subheadline)
                .foregroundStyle(theme.palette.textSecondary)
        }
    }

    /// Pending and completed task groups.
    @ViewBuilder
    private var taskSections: some View {
        if let next = model.nextReminder {
            AppUpcomingReminderCard(
                taskTitle: next.task.title,
                paperTitle: next.task.paperTitle,
                reminderDate: next.date,
                deadline: next.task.dueDate,
                onEdit: { reminderTask = next.task },
                onAddToCalendar: { Task { await model.showCalendarResult(taskID: next.task.id) } },
                onExportICS: { Task { await exportFile(taskID: next.task.id) } }
            )
        }
        if model.pendingTasks.isEmpty {
            Text("All clear").font(theme.typography.title).foregroundStyle(theme.palette.textPrimary)
            AppButton(title: "Browse papers", systemImage: "book") { selectedTab = .read }
        } else {
            Text("To do").font(theme.typography.title).foregroundStyle(theme.palette.textPrimary)
            ForEach(model.pendingTasks) { row($0) }
        }
        if !model.completedTasks.isEmpty {
            DisclosureGroup("Completed (\(model.completedTasks.count))", isExpanded: $completedExpanded) {
                ForEach(model.completedTasks) { row($0) }
            }
            .font(theme.typography.title)
            .foregroundStyle(theme.palette.textPrimary)
            .frame(minHeight: theme.layout.minTapTarget)
        }
    }

    /// A task row with completion, reminder and reading actions.
    private func row(_ task: TaskItem) -> some View {
        TaskRowView(
            task: task,
            reminderDate: model.reminderDate(for: task.id),
            onToggle: { Task { await toggle(task) } },
            onBell: { reminderTask = task },
            onOpenPaper: task.paperID.map { id in { tasksPath.append(TasksRoute.paper(id)) } }
        )
    }

    /// Completes locally or prepares a gated live action.
    private func toggle(_ task: TaskItem) async {
        switch await model.toggleTask(task) {
        case .updated:
            break
        case let .needsConfirmation(value):
            preview = value
        case let .unavailable(state):
            model.showToast(CapabilityText.description(for: state), style: .error)
        case let .failed(message):
            model.showToast(message, style: .error)
        }
    }

    /// Prepares a calendar file for the system share sheet.
    private func exportFile(taskID: String) async {
        if let url = await model.exportICS(taskID: taskID) {
            export = .init(url: url)
        }
    }
}
