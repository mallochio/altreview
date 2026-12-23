import SwiftUI

/// Reports the rendered height of the themed tab bar.
struct TabBarHeightPreferenceKey: PreferenceKey {
    /// No height before the bar lays out.
    static let defaultValue: CGFloat = 0

    /// Keeps the tallest height reported by a bar.
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

/// The themed bottom tab bar for switching between Read and Tasks.
struct AppTabBar: View {
    /// Currently selected primary tab.
    @Binding var selection: AppTab
    /// Pending task count shown as a badge on Tasks.
    let pendingCount: Int
    /// The active theme.
    @Environment(\.theme) private var theme

    /// Renders the tab bar in the active theme's layout style.
    var body: some View {
        Group {
            switch theme.layout.tabBarStyle {
            case .standard:
                standardBar
            case .floatingDock:
                floatingDock
            }
        }
        .background {
            GeometryReader { proxy in
                Color.clear.preference(key: TabBarHeightPreferenceKey.self, value: proxy.size.height)
            }
        }
    }

    /// A full-width bar with a hairline top edge for Margin and Nocturne.
    private var standardBar: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(theme.palette.line)
                .frame(height: 1)
            HStack(spacing: 4) {
                readButton(fillsWidth: false)
                tasksButton(fillsWidth: false)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
        }
        .background(theme.palette.tabBarBackground.ignoresSafeArea(edges: .bottom))
    }

    /// A floating dock capsule for Tempo.
    private var floatingDock: some View {
        HStack(spacing: 4) {
            readButton(fillsWidth: true)
            tasksButton(fillsWidth: true)
        }
        .padding(5)
        .frame(maxWidth: 230)
        .background(theme.palette.tabBarBackground, in: Capsule())
        .overlay(Capsule().stroke(theme.palette.line, lineWidth: 1))
        .shadow(
            color: theme.layout.floatingShadowColor,
            radius: theme.layout.floatingShadowRadius,
            y: theme.layout.floatingShadowY
        )
        .padding(.top, 6)
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity)
        .background(theme.palette.background.ignoresSafeArea(edges: .bottom))
    }

    /// The Read tab button.
    private func readButton(fillsWidth: Bool) -> some View {
        tabButton(
            tab: .read,
            title: "Read",
            systemImage: "book",
            badge: 0,
            fillsWidth: fillsWidth
        )
    }

    /// The Tasks tab button with its pending badge.
    private func tasksButton(fillsWidth: Bool) -> some View {
        tabButton(
            tab: .tasks,
            title: "Tasks",
            systemImage: "checklist",
            badge: pendingCount,
            fillsWidth: fillsWidth
        )
    }

    /// A selectable tab button with icon, title, badge, and active pill.
    private func tabButton(
        tab: AppTab,
        title: String,
        systemImage: String,
        badge: Int,
        fillsWidth: Bool
    ) -> some View {
        let isSelected = selection == tab
        return Button {
            selection = tab
        } label: {
            tabLabel(
                title: title,
                systemImage: systemImage,
                badge: badge,
                isSelected: isSelected,
                fillsWidth: fillsWidth
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(title))
        .accessibilityValue(Text(accessibilityValue(for: tab, badge: badge)))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// The visual content of one tab button.
    private func tabLabel(
        title: String,
        systemImage: String,
        badge: Int,
        isSelected: Bool,
        fillsWidth: Bool
    ) -> some View {
        VStack(spacing: 2) {
            icon(systemImage: systemImage, badge: badge, isSelected: isSelected)
            Text(title)
                .font(theme.typography.caption)
                .foregroundStyle(isSelected ? theme.palette.tabBarActiveForeground : theme.palette.tabBarInactive)
                .lineLimit(1)
        }
        .padding(.horizontal, fillsWidth ? 8 : 24)
        .frame(maxWidth: fillsWidth ? .infinity : nil, minHeight: 50)
        .background(
            isSelected ? theme.palette.tabBarActiveBackground : Color.clear,
            in: Capsule()
        )
        .frame(maxWidth: .infinity, minHeight: 50)
        .contentShape(Rectangle())
    }

    /// The tab icon with an optional pending badge.
    private func icon(systemImage: String, badge: Int, isSelected: Bool) -> some View {
        ZStack(alignment: .topTrailing) {
            Image(systemName: systemImage)
                .font(.system(size: 21, weight: .semibold))
                .foregroundStyle(isSelected ? theme.palette.tabBarActiveForeground : theme.palette.tabBarInactive)
                .frame(width: 32, height: 24)
            if badge > 0 {
                badgeView(badge)
                    .offset(x: 14, y: -5)
            }
        }
        .accessibilityHidden(true)
    }

    /// The pending task count badge, with capped text size so it stays clear of the fixed-size icon.
    private func badgeView(_ count: Int) -> some View {
        Text(count > 99 ? "99+" : "\(count)")
            .font(theme.typography.caption.weight(.bold))
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .foregroundStyle(theme.palette.tabBarBadgeForeground)
            .padding(.horizontal, 5)
            .frame(minWidth: 18, minHeight: 18)
            .background(theme.palette.tabBarBadgeBackground, in: Capsule())
    }

    /// A VoiceOver value describing pending tasks.
    private func accessibilityValue(for tab: AppTab, badge: Int) -> String {
        guard tab == .tasks, badge > 0 else {
            return ""
        }
        return "\(badge) pending"
    }
}
