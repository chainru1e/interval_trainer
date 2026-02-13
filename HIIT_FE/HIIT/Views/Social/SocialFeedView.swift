import SwiftUI

struct SocialFeedView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var feedItems: [SocialFeedItem] = []
    @State private var isLoading = true
    @State private var currentPage = 0
    @State private var hasMorePages = true
    @State private var isOffline = false
    @State private var showFollowList = false
    private let pageSize = 20

    var body: some View {
        ZStack {
            Theme.Gradients.backgroundGradient.ignoresSafeArea()

            if isOffline || authManager.isGuest {
                offlinePlaceholder
            } else if feedItems.isEmpty && !isLoading {
                emptyFeedView
            } else {
                feedContent
            }
        }
        .navigationTitle("소셜")
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                if authManager.isAuthenticated && !authManager.isGuest {
                    Button {
                        showFollowList = true
                    } label: {
                        Image(systemName: "person.2")
                            .font(.system(size: 16))
                            .foregroundColor(Theme.Colors.neonCyan)
                    }
                }
            }
        }
        .sheet(isPresented: $showFollowList) {
            NavigationStack {
                FollowListView()
            }
        }
        .onAppear {
            loadFeed()
        }
    }

    // MARK: - Feed Content

    private var feedContent: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 12) {
                ForEach(feedItems) { item in
                    feedCard(item)
                        .onAppear {
                            if item.id == feedItems.last?.id && hasMorePages {
                                loadMore()
                            }
                        }
                }

                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: Theme.Colors.neonCyan))
                        .padding()
                }
            }
            .padding()
        }
        .refreshable {
            currentPage = 0
            await refreshFeed()
        }
    }

    // MARK: - Feed Card

    private func feedCard(_ item: SocialFeedItem) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // User Info
            HStack(spacing: 10) {
                // Avatar
                ZStack {
                    Circle()
                        .fill(Theme.Gradients.iceGradient)
                        .frame(width: 36, height: 36)

                    Text(String(item.user.nickname.prefix(1)))
                        .font(Theme.Fonts.body(14))
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(item.user.nickname)
                        .font(Theme.Fonts.body(15))
                        .foregroundColor(Theme.Colors.textPrimary)

                    Text(item.workoutTypeName)
                        .font(Theme.Fonts.caption(12))
                        .foregroundColor(Theme.Colors.textTertiary)
                }

                Spacer()

                Text(formatRelativeDate(item.startTime))
                    .font(Theme.Fonts.caption(11))
                    .foregroundColor(Theme.Colors.textTertiary)
            }

            // Workout Metrics
            HStack(spacing: 16) {
                metricItem(icon: "map", value: item.formattedDistance, label: "거리", color: Theme.Colors.neonCyan)
                metricItem(icon: "clock", value: item.formattedDuration, label: "시간", color: Theme.Colors.neonGreen)
                metricItem(icon: "speedometer", value: item.formattedPace, label: "페이스", color: Theme.Colors.neonOrange)

                if let sets = item.totalSets {
                    metricItem(icon: "flame", value: "\(sets)", label: "세트", color: Theme.Colors.neonRed)
                }
            }
        }
        .padding(16)
        .glassBackground()
    }

    private func metricItem(icon: String, value: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundColor(color)

            Text(value)
                .font(Theme.Fonts.metricSmall(14))
                .foregroundColor(Theme.Colors.textPrimary)

            Text(label)
                .font(Theme.Fonts.caption(10))
                .foregroundColor(Theme.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Empty State

    private var emptyFeedView: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "person.2.fill")
                .font(.system(size: 48))
                .foregroundColor(Theme.Colors.textTertiary)

            Text("아직 피드가 비어있어요")
                .font(Theme.Fonts.title(20))
                .foregroundColor(Theme.Colors.textPrimary)

            Text("친구를 팔로우하고 서로의\n운동 기록을 공유해보세요")
                .font(Theme.Fonts.body(15))
                .foregroundColor(Theme.Colors.textSecondary)
                .multilineTextAlignment(.center)

            Button {
                showFollowList = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "person.badge.plus")
                    Text("친구 찾기")
                }
                .font(Theme.Fonts.subtitle(16))
                .foregroundColor(Theme.Colors.neonCyan)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .glassBackground()
                .neonBorder(Theme.Colors.neonCyan)
            }
            .padding(.top, 8)

            Spacer()
        }
        .padding(.horizontal)
    }

    // MARK: - Offline Placeholder

    private var offlinePlaceholder: some View {
        VStack(spacing: 24) {
            Spacer()

            VStack(spacing: 16) {
                Image(systemName: "person.2.fill")
                    .font(.system(size: 48))
                    .foregroundColor(Theme.Colors.textTertiary)

                Text("소셜 피드")
                    .font(Theme.Fonts.title())
                    .foregroundColor(Theme.Colors.textPrimary)

                Text(authManager.isGuest
                     ? "로그인하면 친구의\n운동 기록을 볼 수 있어요"
                     : "서버에 연결되면 친구의\n운동 기록이 여기에 표시됩니다")
                    .font(Theme.Fonts.body(15))
                    .foregroundColor(Theme.Colors.textSecondary)
                    .multilineTextAlignment(.center)

                // Status badge
                HStack(spacing: 6) {
                    Circle()
                        .fill(authManager.isGuest ? Theme.Colors.neonPurple : Theme.Colors.neonOrange)
                        .frame(width: 8, height: 8)
                    Text(authManager.isGuest ? "게스트 모드" : "오프라인 모드")
                        .font(Theme.Fonts.caption(12))
                        .foregroundColor(Theme.Colors.textTertiary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(Theme.Colors.surfaceLight)
                )
            }

            Spacer()
        }
        .padding(.horizontal)
    }

    // MARK: - Data Loading

    private func loadFeed() {
        guard authManager.isAuthenticated, !authManager.isGuest else {
            isLoading = false
            return
        }

        isLoading = true
        Task {
            do {
                let response = try await APIClient.shared.request(
                    SocialEndpoint.feed(page: 0, size: pageSize),
                    responseType: PaginatedResponse<SocialFeedItem>.self
                )
                await MainActor.run {
                    feedItems = response.content
                    hasMorePages = response.content.count >= pageSize
                    isLoading = false
                    isOffline = false
                }
            } catch {
                await MainActor.run {
                    isOffline = true
                    isLoading = false
                }
                print("[SocialFeedView] Feed load failed: \(error)")
            }
        }
    }

    private func refreshFeed() async {
        guard authManager.isAuthenticated, !authManager.isGuest else { return }

        do {
            let response = try await APIClient.shared.request(
                SocialEndpoint.feed(page: 0, size: pageSize),
                responseType: PaginatedResponse<SocialFeedItem>.self
            )
            await MainActor.run {
                feedItems = response.content
                hasMorePages = response.content.count >= pageSize
                currentPage = 0
                isOffline = false
            }
        } catch {
            print("[SocialFeedView] Refresh failed: \(error)")
        }
    }

    private func loadMore() {
        guard !isLoading else { return }
        isLoading = true
        currentPage += 1

        Task {
            do {
                let response = try await APIClient.shared.request(
                    SocialEndpoint.feed(page: currentPage, size: pageSize),
                    responseType: PaginatedResponse<SocialFeedItem>.self
                )
                await MainActor.run {
                    feedItems.append(contentsOf: response.content)
                    hasMorePages = response.content.count >= pageSize
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    hasMorePages = false
                }
            }
        }
    }

    // MARK: - Helpers

    private func formatRelativeDate(_ dateStr: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        guard let date = formatter.date(from: dateStr) else {
            // Try without fractional seconds
            formatter.formatOptions = [.withInternetDateTime]
            guard let date2 = formatter.date(from: dateStr) else { return dateStr }
            return relativeString(from: date2)
        }
        return relativeString(from: date)
    }

    private func relativeString(from date: Date) -> String {
        let interval = Date().timeIntervalSince(date)
        if interval < 60 { return "방금" }
        if interval < 3600 { return "\(Int(interval / 60))분 전" }
        if interval < 86400 { return "\(Int(interval / 3600))시간 전" }
        if interval < 604800 { return "\(Int(interval / 86400))일 전" }

        let df = DateFormatter()
        df.dateFormat = "M월 d일"
        return df.string(from: date)
    }
}
