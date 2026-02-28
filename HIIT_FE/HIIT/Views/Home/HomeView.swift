import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var localStore: LocalStore
    @State private var analysis: IntervalAnalysis = .empty
    @State private var recentIntervals: [WorkoutRecord] = []
    @State private var isLoading = true

    var body: some View {
        ZStack {
            Theme.Gradients.backgroundGradient.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: Theme.Layout.spacingXL) {
                    // Header
                    headerSection

                    // Interval Analysis Cards
                    analysisSection

                    // Calendar
                    calendarSection

                    // Recent Interval Workouts
                    recentIntervalsSection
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
        VStack(alignment: .leading, spacing: Theme.Layout.spacingXS) {
            Text(greetingText)
                .font(Theme.Fonts.caption(Theme.FontSize.captionLarge))
                .foregroundColor(Theme.Colors.textSecondary)

            Text(authManager.displayNickname)
                .font(Theme.Fonts.title(Theme.FontSize.titleLarge))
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

    // MARK: - Analysis Section

    private var analysisSection: some View {
        VStack(alignment: .leading, spacing: Theme.Layout.spacingM) {
            Text("인터벌 분석")
                .font(Theme.Fonts.subtitle(Theme.FontSize.metricSmall))
                .foregroundColor(Theme.Colors.textPrimary)
                .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Theme.Layout.spacingM) {
                    AnalysisCardView(
                        title: "VO2max",
                        value: analysis.vo2max.map { String(format: "%.1f", $0) },
                        unit: "ml/kg/min",
                        grade: analysis.vo2maxGrade,
                        icon: "lungs",
                        color: Theme.Colors.neonOrange
                    )
                    .frame(width: Theme.Layout.scaled(160))

                    AnalysisCardView(
                        title: "젖산역치",
                        value: analysis.formattedLactateThreshold,
                        unit: "페이스",
                        grade: analysis.lactateThreshold != nil ? "역치 페이스" : nil,
                        icon: "bolt.heart",
                        color: Theme.Colors.neonOrange
                    )
                    .frame(width: Theme.Layout.scaled(160))

                    AnalysisCardView(
                        title: "러닝 이코노미",
                        value: analysis.runningEconomy.map { String(format: "%.1f", $0) },
                        unit: "ml/kg/km",
                        grade: analysis.runningEconomy != nil ? "효율성" : nil,
                        icon: "gauge.with.dots.needle.33percent",
                        color: Theme.Colors.neonOrange
                    )
                    .frame(width: Theme.Layout.scaled(160))

                    AnalysisCardView(
                        title: "트레이닝 효과",
                        value: analysis.trainingEffect.map { String(format: "%.1f", $0) },
                        unit: "/ 5.0",
                        grade: analysis.trainingEffectGrade,
                        icon: "chart.line.uptrend.xyaxis",
                        color: Theme.Colors.neonOrange
                    )
                    .frame(width: Theme.Layout.scaled(160))
                }
                .padding(.horizontal)
            }
        }
    }

    // MARK: - Calendar Section

    private var calendarSection: some View {
        VStack(alignment: .leading, spacing: Theme.Layout.spacingM) {
            Text("운동 캘린더")
                .font(Theme.Fonts.subtitle(Theme.FontSize.metricSmall))
                .foregroundColor(Theme.Colors.textPrimary)
                .padding(.horizontal)

            IntervalCalendarView()
                .padding(.horizontal)
        }
    }

    // MARK: - Recent Intervals

    private var recentIntervalsSection: some View {
        VStack(alignment: .leading, spacing: Theme.Layout.spacingM) {
            HStack {
                Text("최근 인터벌")
                    .font(Theme.Fonts.subtitle(Theme.FontSize.metricSmall))
                    .foregroundColor(Theme.Colors.textPrimary)

                Spacer()

                NavigationLink("전체 보기") {
                    HistoryListView()
                }
                .font(Theme.Fonts.caption(Theme.FontSize.captionLarge))
                .foregroundColor(Theme.Colors.neonOrange)
            }
            .padding(.horizontal)

            if recentIntervals.isEmpty && !isLoading {
                emptyWorkoutCard
            } else {
                ForEach(recentIntervals, id: \.id) { workout in
                    workoutCard(workout)
                        .padding(.horizontal)
                }
            }
        }
    }

    private var emptyWorkoutCard: some View {
        VStack(spacing: Theme.Layout.spacingM) {
            Image(systemName: "figure.run")
                .font(.system(size: Theme.Layout.scaled(40)))
                .foregroundColor(Theme.Colors.textTertiary)

            Text("아직 인터벌 기록이 없어요")
                .font(Theme.Fonts.body())
                .foregroundColor(Theme.Colors.textSecondary)

            Text("러닝 탭에서 첫 인터벌 운동을 시작해보세요!")
                .font(Theme.Fonts.caption())
                .foregroundColor(Theme.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.Layout.spacingXXL)
        .glassBackground()
        .padding(.horizontal)
    }

    private func workoutCard(_ workout: WorkoutRecord) -> some View {
        HStack(spacing: Theme.Layout.spacingCardInner) {
            // Icon
            ZStack {
                Circle()
                    .fill(Theme.Colors.neonOrange.opacity(0.15))
                    .frame(width: Theme.Layout.avatarMedium, height: Theme.Layout.avatarMedium)

                Image(systemName: workout.workoutIcon)
                    .font(.system(size: Theme.FontSize.subtitle))
                    .foregroundColor(Theme.Colors.neonOrange)
            }

            // Info
            VStack(alignment: .leading, spacing: Theme.Layout.spacingXS) {
                HStack {
                    Text("인터벌 러닝")
                        .font(Theme.Fonts.body(Theme.FontSize.bodySmall))
                        .foregroundColor(Theme.Colors.textPrimary)

                    if workout.isFromWatch {
                        Image(systemName: "applewatch")
                            .font(.system(size: Theme.Layout.scaled(10)))
                            .foregroundColor(Theme.Colors.textTertiary)
                    }
                }

                Text(workout.formattedDistance + " · " + workout.formattedDuration)
                    .font(Theme.Fonts.caption(Theme.FontSize.captionSmall))
                    .foregroundColor(Theme.Colors.textSecondary)
            }

            Spacer()

            // Pace
            VStack(alignment: .trailing, spacing: Theme.Layout.spacingXXS) {
                Text(workout.formattedPace)
                    .font(Theme.Fonts.metricSmall(Theme.FontSize.body))
                    .foregroundColor(Theme.Colors.textPrimary)

                Text("/km")
                    .font(Theme.Fonts.caption(Theme.Layout.scaled(10)))
                    .foregroundColor(Theme.Colors.textTertiary)
            }
        }
        .padding(Theme.Layout.spacingL)
        .glassBackground()
    }

    // MARK: - Data Loading

    private func loadData() {
        isLoading = true

        // Load recent interval workouts only
        let allWorkouts = localStore.getAllWorkouts()
        recentIntervals = Array(
            allWorkouts
                .filter { $0.workoutType == "INTERVAL_TRACK" }
                .prefix(5)
        )

        // Load analysis from backend (placeholder for now)
        loadAnalysis()

        isLoading = false
    }

    private func loadAnalysis() {
        guard authManager.isAuthenticated, !authManager.isGuest else { return }

        Task {
            do {
                let dto = try await APIClient.shared.request(AnalysisEndpoint.summary, responseType: AnalysisResponseDTO.self)
                await MainActor.run {
                    analysis = IntervalAnalysis.from(dto)
                }
            } catch {
                // Silently fail — analysis cards will show placeholder state
                print("[HomeView] Analysis load failed: \(error)")
            }
        }
    }
}
