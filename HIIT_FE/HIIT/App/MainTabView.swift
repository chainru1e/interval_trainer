import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    @EnvironmentObject var authManager: AuthManager

    var body: some View {
        TabView(selection: $selectedTab) {
            // Tab 1: Home
            NavigationStack {
                HomeView()
            }
            .tabItem {
                Label("홈", systemImage: "house.fill")
            }
            .tag(0)

            // Tab 2: Running
            NavigationStack {
                RunReadyView()
            }
            .tabItem {
                Label("러닝", systemImage: "figure.run")
            }
            .tag(1)

            // Tab 3: History
            NavigationStack {
                HistoryListView()
            }
            .tabItem {
                Label("기록", systemImage: "clock.arrow.circlepath")
            }
            .tag(2)

            // Tab 4: Social
            NavigationStack {
                SocialFeedView()
            }
            .tabItem {
                Label("소셜", systemImage: "person.2.fill")
            }
            .tag(3)

            // Tab 5: Profile
            NavigationStack {
                MyProfileView()
            }
            .tabItem {
                Label("프로필", systemImage: "person.circle.fill")
            }
            .tag(4)
        }
        .tint(Theme.Colors.neonOrange)
        .onAppear {
            configureTabBarAppearance()
        }
    }

    private func configureTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Theme.Colors.background)

        appearance.stackedLayoutAppearance.normal.iconColor = UIColor(Theme.Colors.textTertiary)
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor(Theme.Colors.textTertiary)
        ]
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Theme.Colors.neonOrange)
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor(Theme.Colors.neonOrange)
        ]

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}
