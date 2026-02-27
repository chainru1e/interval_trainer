import SwiftUI

struct SocialFeedView: View {
    @EnvironmentObject var authManager: AuthManager
    @SwiftUI.Environment(\.scenePhase) private var scenePhase
    @State private var feedItems: [SocialFeedItem] = []
    @State private var isLoading = true
    @State private var currentPage = 0
    @State private var hasMorePages = true
    @State private var isOffline = false
    @State private var showFollowList = false
    @State private var sseClient = SSEClient()
    @State private var sseTask: Task<Void, Never>?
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
                            .font(.system(size: Theme.FontSize.body))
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
            startSSE()
        }
        .onDisappear {
            stopSSE()
        }
        .onChange(of: scenePhase) { newPhase in
            switch newPhase {
            case .active:
                startSSE()
                Task { await refreshFeed() }
            case .background, .inactive:
                stopSSE()
            @unknown default:
                break
            }
        }
    }

    // MARK: - Feed Content

    private var feedContent: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: Theme.Layout.spacingM) {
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
        VStack(alignment: .leading, spacing: Theme.Layout.spacingM) {
            // User Info
            HStack(spacing: Theme.Layout.scaled(10)) {
                // Avatar
                ZStack {
                    Circle()
                        .fill(Theme.Gradients.iceGradient)
                        .frame(width: Theme.Layout.avatarSmall, height: Theme.Layout.avatarSmall)

                    Text(String(item.user.nickname.prefix(1)))
                        .font(Theme.Fonts.body(Theme.FontSize.captionLarge))
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: Theme.Layout.spacingXXS) {
                    Text(item.user.nickname)
                        .font(Theme.Fonts.body(Theme.FontSize.bodySmall))
                        .foregroundColor(Theme.Colors.textPrimary)

                    Text(item.workoutTypeName)
                        .font(Theme.Fonts.caption(Theme.FontSize.caption))
                        .foregroundColor(Theme.Colors.textTertiary)
                }

                Spacer()

                Text(formatRelativeDate(item.startTime))
                    .font(Theme.Fonts.caption(Theme.FontSize.unitLabel))
                    .foregroundColor(Theme.Colors.textTertiary)
            }

            // Workout Metrics
            HStack(spacing: Theme.Layout.spacingL) {
                metricItem(icon: "map", value: item.formattedDistance, label: "거리", color: Theme.Colors.neonCyan)
                metricItem(icon: "clock", value: item.formattedDuration, label: "시간", color: Theme.Colors.neonGreen)
                metricItem(icon: "speedometer", value: item.formattedPace, label: "페이스", color: Theme.Colors.neonOrange)

                if let sets = item.totalSets {
                    metricItem(icon: "flame", value: "\(sets)", label: "세트", color: Theme.Colors.neonRed)
                }
            }
        }
        .padding(Theme.Layout.spacingL)
        .glassBackground()
    }

    private func metricItem(icon: String, value: String, label: String, color: Color) -> some View {
        VStack(spacing: Theme.Layout.spacingXS) {
            Image(systemName: icon)
                .font(.system(size: Theme.FontSize.caption))
                .foregroundColor(color)

            Text(value)
                .font(Theme.Fonts.metricSmall(Theme.FontSize.captionLarge))
                .foregroundColor(Theme.Colors.textPrimary)

            Text(label)
                .font(Theme.Fonts.caption(Theme.Layout.scaled(10)))
                .foregroundColor(Theme.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Empty State

    private var emptyFeedView: some View {
        VStack(spacing: Theme.Layout.spacingL) {
            Spacer()

            Image(systemName: "person.2.fill")
                .font(.system(size: Theme.FontSize.hero))
                .foregroundColor(Theme.Colors.textTertiary)

            Text("아직 피드가 비어있어요")
                .font(Theme.Fonts.title(Theme.FontSize.metricSmall))
                .foregroundColor(Theme.Colors.textPrimary)

            Text("친구를 팔로우하고 서로의\n운동 기록을 공유해보세요")
                .font(Theme.Fonts.body(Theme.FontSize.bodySmall))
                .foregroundColor(Theme.Colors.textSecondary)
                .multilineTextAlignment(.center)

            Button {
                showFollowList = true
            } label: {
                HStack(spacing: Theme.Layout.spacingS) {
                    Image(systemName: "person.badge.plus")
                    Text("친구 찾기")
                }
                .font(Theme.Fonts.subtitle(Theme.FontSize.body))
                .foregroundColor(Theme.Colors.neonCyan)
                .padding(.horizontal, Theme.Layout.spacingXL)
                .padding(.vertical, Theme.Layout.spacingM)
                .glassBackground()
                .neonBorder(Theme.Colors.neonCyan)
            }
            .padding(.top, Theme.Layout.spacingS)

            Spacer()
        }
        .padding(.horizontal)
    }

    // MARK: - Offline Placeholder

    private var offlinePlaceholder: some View {
        VStack(spacing: Theme.Layout.spacingXL) {
            Spacer()

            VStack(spacing: Theme.Layout.spacingL) {
                Image(systemName: "person.2.fill")
                    .font(.system(size: Theme.FontSize.hero))
                    .foregroundColor(Theme.Colors.textTertiary)

                Text("소셜 피드")
                    .font(Theme.Fonts.title())
                    .foregroundColor(Theme.Colors.textPrimary)

                Text(authManager.isGuest
                     ? "로그인하면 친구의\n운동 기록을 볼 수 있어요"
                     : "서버에 연결되면 친구의\n운동 기록이 여기에 표시됩니다")
                    .font(Theme.Fonts.body(Theme.FontSize.bodySmall))
                    .foregroundColor(Theme.Colors.textSecondary)
                    .multilineTextAlignment(.center)

                // Status badge
                HStack(spacing: Theme.Layout.spacingIconText) {
                    Circle()
                        .fill(authManager.isGuest ? Theme.Colors.neonPurple : Theme.Colors.neonOrange)
                        .frame(width: Theme.Layout.spacingS, height: Theme.Layout.spacingS)
                    Text(authManager.isGuest ? "게스트 모드" : "오프라인 모드")
                        .font(Theme.Fonts.caption(Theme.FontSize.caption))
                        .foregroundColor(Theme.Colors.textTertiary)
                }
                .padding(.horizontal, Theme.Layout.spacingM)
                .padding(.vertical, Theme.Layout.spacingIconText)
                .background(
                    Capsule()
                        .fill(Theme.Colors.surfaceLight)
                )
            }

            Spacer()
        }
        .padding(.horizontal)
    }

    // MARK: - SSE (실시간 피드)

    private func startSSE() {
        guard authManager.isAuthenticated, !authManager.isGuest, sseTask == nil else { return }

        sseTask = Task {
            let stream = await sseClient.connect()
            for await event in stream {
                switch event {
                case .newWorkout(let item):
                    // 중복 방지
                    guard !feedItems.contains(where: { $0.workoutId == item.workoutId }) else { continue }
                    withAnimation(.spring(duration: 0.3)) {
                        feedItems.insert(item, at: 0)
                    }
                case .connected, .heartbeat:
                    break
                }
            }
        }
    }

    private func stopSSE() {
        sseTask?.cancel()
        sseTask = nil
        Task { await sseClient.disconnect() }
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
