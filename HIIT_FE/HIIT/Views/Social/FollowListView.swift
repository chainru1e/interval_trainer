import SwiftUI

struct FollowListView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTab: FollowTab = .following
    @State private var followingList: [FollowResponseDTO] = []
    @State private var followerList: [FollowResponseDTO] = []
    @State private var followCount = FollowCountResponseDTO(followerCount: 0, followingCount: 0)
    @State private var isLoading = true

    enum FollowTab: String, CaseIterable {
        case following = "팔로잉"
        case followers = "팔로워"
    }

    var body: some View {
        ZStack {
            Theme.Gradients.backgroundGradient.ignoresSafeArea()

            VStack(spacing: 16) {
                // Tab Selector
                tabSelector

                // List
                if isLoading {
                    Spacer()
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: Theme.Colors.neonCyan))
                    Spacer()
                } else {
                    listContent
                }
            }
        }
        .navigationTitle("친구")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("닫기") {
                    dismiss()
                }
                .foregroundColor(Theme.Colors.neonCyan)
            }
        }
        .onAppear {
            loadData()
        }
    }

    // MARK: - Tab Selector

    private var tabSelector: some View {
        HStack(spacing: 0) {
            ForEach(FollowTab.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 8) {
                        HStack(spacing: 4) {
                            Text(tab.rawValue)
                                .font(Theme.Fonts.subtitle(15))
                                .foregroundColor(selectedTab == tab ? Theme.Colors.textPrimary : Theme.Colors.textTertiary)

                            Text("\(tabCount(for: tab))")
                                .font(Theme.Fonts.caption(12))
                                .foregroundColor(selectedTab == tab ? Theme.Colors.neonCyan : Theme.Colors.textTertiary)
                        }

                        Rectangle()
                            .fill(selectedTab == tab ? Theme.Colors.neonCyan : Color.clear)
                            .frame(height: 2)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal)
    }

    // MARK: - List Content

    private var listContent: some View {
        let items = selectedTab == .following ? followingList : followerList

        return Group {
            if items.isEmpty {
                emptyState
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 8) {
                        ForEach(items) { item in
                            userRow(item)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }

    private func userRow(_ user: FollowResponseDTO) -> some View {
        HStack(spacing: 12) {
            // Avatar
            ZStack {
                Circle()
                    .fill(Theme.Gradients.iceGradient)
                    .frame(width: 44, height: 44)

                Text(String((user.nickname ?? "?").prefix(1)))
                    .font(Theme.Fonts.body(16))
                    .foregroundColor(.white)
            }

            // Name
            VStack(alignment: .leading, spacing: 2) {
                Text(user.nickname ?? "Unknown")
                    .font(Theme.Fonts.body(15))
                    .foregroundColor(Theme.Colors.textPrimary)

                if let dateStr = user.followedAt {
                    Text(formatDate(dateStr))
                        .font(Theme.Fonts.caption(11))
                        .foregroundColor(Theme.Colors.textTertiary)
                }
            }

            Spacer()

            // Unfollow button (only show on following tab)
            if selectedTab == .following {
                Button {
                    unfollowUser(user)
                } label: {
                    Text("팔로잉")
                        .font(Theme.Fonts.caption(12))
                        .foregroundColor(Theme.Colors.textSecondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(Theme.Colors.surfaceLight)
                        )
                }
            }
        }
        .padding(12)
        .glassBackground()
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: selectedTab == .following ? "person.badge.plus" : "person.2")
                .font(.system(size: 40))
                .foregroundColor(Theme.Colors.textTertiary)

            Text(selectedTab == .following
                 ? "아직 팔로잉하는 유저가 없어요"
                 : "아직 팔로워가 없어요")
                .font(Theme.Fonts.body())
                .foregroundColor(Theme.Colors.textSecondary)

            Spacer()
        }
    }

    // MARK: - Helpers

    private func tabCount(for tab: FollowTab) -> Int {
        switch tab {
        case .following: return followCount.followingCount
        case .followers: return followCount.followerCount
        }
    }

    private func formatDate(_ dateStr: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        guard let date = formatter.date(from: dateStr) else { return "" }
        let df = DateFormatter()
        df.dateFormat = "yyyy.M.d"
        return df.string(from: date)
    }

    // MARK: - Data Loading

    private func loadData() {
        isLoading = true
        Task {
            do {
                async let countReq = APIClient.shared.request(
                    FollowEndpoint.count,
                    responseType: FollowCountResponseDTO.self
                )
                async let followingReq = APIClient.shared.request(
                    FollowEndpoint.following(page: 0, size: 100),
                    responseType: PaginatedResponse<FollowResponseDTO>.self
                )
                async let followersReq = APIClient.shared.request(
                    FollowEndpoint.followers(page: 0, size: 100),
                    responseType: PaginatedResponse<FollowResponseDTO>.self
                )

                let (count, following, followers) = try await (countReq, followingReq, followersReq)

                await MainActor.run {
                    followCount = count
                    followingList = following.content
                    followerList = followers.content
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                }
                print("[FollowListView] Load failed: \(error)")
            }
        }
    }

    private func unfollowUser(_ user: FollowResponseDTO) {
        Task {
            do {
                try await APIClient.shared.requestVoid(
                    FollowEndpoint.unfollow(userId: user.userId)
                )
                await MainActor.run {
                    followingList.removeAll { $0.userId == user.userId }
                    followCount = FollowCountResponseDTO(
                        followerCount: followCount.followerCount,
                        followingCount: max(0, followCount.followingCount - 1)
                    )
                }
            } catch {
                print("[FollowListView] Unfollow failed: \(error)")
            }
        }
    }
}
