import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var localStore: LocalStore
    @State private var weeklyStats: WeeklyStats = .empty
    @State private var recentWorkouts: [WorkoutRecord] = []
    @State private var activeGoals: [GoalRecord] = []
    @State private var isLoading = true

    var body: some View {
        ZStack {
            Theme.Gradients.backgroundGradient.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    headerSection

                    // Weekly Summary Cards
                    weeklySummarySection

                    // Weekly Chart
                    WeeklyChartView(dailyDistances: weeklyStats.dailyDistances)
                        .frame(height: 200)
                        .glassBackground()
                        .padding(.horizontal)

                    // Active Goals
                    if !activeGoals.isEmpty {
                        goalsSection
                    }

                    // Recent Workouts
                    recentWorkoutsSection
                }
                .padding(.vertical)
            }
            .refreshable {
                loadData()
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            loadData()
        }
    }

    // MARK: - Header
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(greetingText)
                .font(Theme.Fonts.caption(14))
                .foregroundColor(Theme.Colors.textSecondary)

            Text(authManager.displayNickname)
                .font(Theme.Fonts.title(28))
                .foregroundColor(Theme.Colors.textPrimary)
        }
        .padding(.horizontal)
    }

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "좋은 아침이에요 ☀️"
        case 12..<18: return "좋은 오후에요 🏃"
        case 18..<22: return "좋은 저녁이에요 🌙"
        default: return "늦은 밤 러닝? 💪"
        }
    }

    // MARK: - Weekly Summary
    private var weeklySummarySection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                MetricTile(
                    icon: "map",
                    title: "이번 주 거리",
                    value: String(format: "%.1f km", weeklyStats.totalDistance / 1000.0),
                    color: Theme.Colors.neonCyan
                )

                MetricTile(
                    icon: "clock",
                    title: "이번 주 시간",
                    value: formatPeriodDuration(),
                    color: Theme.Colors.neonGreen
                )

                MetricTile(
                    icon: "flame",
                    title: "이번 주 운동",
                    value: "\(weeklyStats.workoutCount)회",
                    color: Theme.Colors.neonOrange
                )
            }
            .padding(.horizontal)
        }
    }

    private func formatPeriodDuration() -> String {
        let dur = weeklyStats.totalDuration
        let hours = Int(dur) / 3600
        let minutes = (Int(dur) % 3600) / 60
        if hours > 0 { return "\(hours)시간 \(minutes)분" }
        return "\(minutes)분"
    }

    // MARK: - Goals Section
    private var goalsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("활성 목표")
                .font(Theme.Fonts.subtitle())
                .foregroundColor(Theme.Colors.textPrimary)
                .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(activeGoals, id: \.id) { goal in
                        GoalProgressCard(goal: goal)
                    }
                }
                .padding(.horizontal)
            }
        }
    }

    // MARK: - Recent Workouts
    private var recentWorkoutsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("최근 운동")
                    .font(Theme.Fonts.subtitle())
                    .foregroundColor(Theme.Colors.textPrimary)

                Spacer()

                NavigationLink("전체 보기") {
                    HistoryListView()
                }
                .font(Theme.Fonts.caption(14))
                .foregroundColor(Theme.Colors.neonOrange)
            }
            .padding(.horizontal)

            if recentWorkouts.isEmpty && !isLoading {
                emptyWorkoutCard
            } else {
                ForEach(recentWorkouts, id: \.id) { workout in
                    workoutCard(workout)
                        .padding(.horizontal)
                }
            }
        }
    }

    private var emptyWorkoutCard: some View {
        VStack(spacing: 12) {
            Image(systemName: "figure.run")
                .font(.system(size: 40))
                .foregroundColor(Theme.Colors.textTertiary)

            Text("아직 운동 기록이 없어요")
                .font(Theme.Fonts.body())
                .foregroundColor(Theme.Colors.textSecondary)

            Text("러닝 탭에서 첫 운동을 시작해보세요!")
                .font(Theme.Fonts.caption())
                .foregroundColor(Theme.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(32)
        .glassBackground()
        .padding(.horizontal)
    }

    private func workoutCard(_ workout: WorkoutRecord) -> some View {
        HStack(spacing: 14) {
            // Icon
            ZStack {
                Circle()
                    .fill(accentColor(for: workout.workoutType).opacity(0.15))
                    .frame(width: 44, height: 44)

                Image(systemName: workout.workoutIcon)
                    .font(.system(size: 18))
                    .foregroundColor(accentColor(for: workout.workoutType))
            }

            // Info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(workout.workoutTypeName)
                        .font(Theme.Fonts.body(15))
                        .foregroundColor(Theme.Colors.textPrimary)

                    if workout.isFromWatch {
                        Image(systemName: "applewatch")
                            .font(.system(size: 10))
                            .foregroundColor(Theme.Colors.textTertiary)
                    }
                }

                Text(workout.formattedDistance + " · " + workout.formattedDuration)
                    .font(Theme.Fonts.caption(13))
                    .foregroundColor(Theme.Colors.textSecondary)
            }

            Spacer()

            // Pace
            VStack(alignment: .trailing, spacing: 2) {
                Text(workout.formattedPace)
                    .font(Theme.Fonts.metricSmall(16))
                    .foregroundColor(Theme.Colors.textPrimary)

                Text("/km")
                    .font(Theme.Fonts.caption(10))
                    .foregroundColor(Theme.Colors.textTertiary)
            }
        }
        .padding(16)
        .glassBackground()
    }

    private func accentColor(for type: String) -> Color {
        switch type {
        case "BASIC": return Theme.Colors.neonCyan
        case "TRACK": return Theme.Colors.neonPurple
        case "TREADMILL": return Theme.Colors.neonGreen
        case "INTERVAL_TRACK": return Theme.Colors.neonOrange
        default: return Theme.Colors.neonCyan
        }
    }

    // MARK: - Data Loading (로컬)
    private func loadData() {
        isLoading = true
        weeklyStats = localStore.getWeeklyStats()
        recentWorkouts = localStore.getRecentWorkouts(count: 3)
        activeGoals = localStore.getActiveGoals()
        localStore.updateGoalProgress()
        isLoading = false
    }
}
