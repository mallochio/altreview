import AltReviewKit
import SwiftUI

/// The root tabbed shell of the altreview reader.
struct ContentView: View {
    /// The shared theme store.
    @Environment(ThemeStore.self) private var themeStore
    /// The shared application model.
    @Environment(AppModel.self) private var model
    /// Whether Reduce Motion is enabled.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The selected primary tab.
    @State private var selectedTab: AppTab = .read
    /// Whether the settings sheet is showing.
    @State private var showSettings = false
    /// The Read navigation path.
    @State private var readPath = NavigationPath()
    /// The Tasks navigation path.
    @State private var tasksPath = NavigationPath()
    /// Whether the active destination hides the themed tab bar.
    @State private var hidesTabBar = false
    /// The rendered tab bar height reported by the themed bar.
    @State private var tabBarHeight: CGFloat = 0

    /// The root view content.
    var body: some View {
        let theme = themeStore.theme
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                readTab(theme: theme)
                tasksTab(theme: theme)
            }
            .tint(theme.palette.accent)
            .background(theme.palette.background.ignoresSafeArea())
            if !hidesTabBar {
                tabBar
            }
            toastOverlay(theme: theme)
        }
        .overlay(alignment: .top) {
            StatusBarBackdrop()
        }
        .animation(theme.motion.toastAnimation(reduceMotion: reduceMotion), value: model.toast)
        .environment(\.appTabBarHeight, tabBarHeight > 0 ? tabBarHeight : nil)
        .theme(theme)
        .onPreferenceChange(TabBarHeightPreferenceKey.self) { height in
            if height > 0 { tabBarHeight = height }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
                .environment(themeStore)
                .environment(model)
                .theme(theme)
        }
        .onChange(of: model.mode) { _, _ in
            readPath = NavigationPath()
            tasksPath = NavigationPath()
        }
        .task {
            await model.bootstrap()
        }
    }

    /// Builds the Read tab and its navigation stack.
    private func readTab(theme _: Theme) -> some View {
        NavigationStack(path: $readPath) {
            FeedView(showSettings: $showSettings, readPath: $readPath)
                .navigationDestination(for: ReadRoute.self) { route in
                    readDestination(route)
                }
        }
        .toolbar(.hidden, for: .tabBar)
        .tabItem {
            Label("Read", systemImage: "book")
        }
        .tag(AppTab.read)
    }

    /// Builds the Tasks tab and its navigation stack.
    private func tasksTab(theme _: Theme) -> some View {
        NavigationStack(path: $tasksPath) {
            TasksView(
                selectedTab: $selectedTab,
                showSettings: $showSettings,
                tasksPath: $tasksPath
            )
            .navigationDestination(for: TasksRoute.self) { route in
                tasksDestination(route)
            }
            .navigationDestination(for: ReadRoute.self) { route in
                readDestination(route)
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .tabItem {
            Label("Tasks", systemImage: "checklist")
        }
        .tag(AppTab.tasks)
    }

    /// The themed tab bar inset shared by both primary tabs.
    private var tabBar: some View {
        AppTabBar(selection: $selectedTab, pendingCount: model.pendingTaskCount)
    }

    /// Resolves a Read navigation route.
    @ViewBuilder
    private func readDestination(_ route: ReadRoute) -> some View {
        switch route {
        case let .paper(paper):
            PaperReaderView(paper: paper)
                .onAppear { hidesTabBar = true }
                .onDisappear { hidesTabBar = false }
        case let .discussion(paper):
            DiscussionView(paper: paper)
        case .venues:
            VenuesView()
        case let .submission(venue):
            SubmissionFormView(venue: venue)
        }
    }

    /// Resolves a Tasks navigation route.
    @ViewBuilder
    private func tasksDestination(_ route: TasksRoute) -> some View {
        switch route {
        case let .paper(id):
            PaperLoaderView(paperID: id)
                .onAppear { hidesTabBar = true }
                .onDisappear { hidesTabBar = false }
        }
    }

    /// Shows the current toast above the tab bar.
    @ViewBuilder
    private func toastOverlay(theme: Theme) -> some View {
        if let toast = model.toast {
            AppToastView(message: toast)
                .padding(.horizontal, theme.layout.contentInset)
                .padding(.bottom, toastBottomInset(theme))
                .transition(theme.motion.toastTransition(reduceMotion: reduceMotion))
        }
    }

    /// Keeps the toast above a tab bar that grows with Dynamic Type.
    private func toastBottomInset(_ theme: Theme) -> CGFloat {
        let measured = tabBarHeight > 0 ? tabBarHeight : theme.layout.tabBarHeight
        return theme.layout.toastBottomInset + max(0, measured - theme.layout.tabBarHeight)
    }
}

#Preview {
    ContentView()
        .environment(ThemeStore())
        .environment(AppModel())
}
