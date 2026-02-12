import SwiftUI

struct HistoryListView: View {
    @EnvironmentObject var localStore: LocalStore
    @State private var workouts: [WorkoutRecord] = []
    @State private var isLoading = true
    @State private var currentPage = 0
    @State private var hasMorePages = true
    private let pageSize = 20

    var body: some View {
        ZStack {
            Theme.Gradients.backgroundGradient.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 12) {
                    ForEach(workouts, id: \.id) { workout in
                        NavigationLink {
                            WorkoutDetailView(workout: workout)
                        } label: {
                            workoutRow(workout)
                        }
                        .onAppear {
                            if workout.id == workouts.last?.id && hasMorePages {
                                loadMore()
                            }
                        }
                    }

                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: Theme.Colors.neonCyan))
                            .padding()
                    }

                    if workouts.isEmpty && !isLoading {
                        emptyState
                    }
                }
                .padding()
            }
            .refreshable {
                currentPage = 0
                loadWorkouts()
            }
        }
        .navigationTitle("운동 기록")
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onAppear {
            loadWorkouts()
        }
    }

    private func workoutRow(_ workout: WorkoutRecord) -> some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(accentColor(for: workout.workoutType).opacity(0.15))
                    .frame(width: 48, height: 48)

                Image(systemName: workout.workoutIcon)
                    .font(.system(size: 20))
                    .foregroundColor(accentColor(for: workout.workoutType))
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(workout.workoutTypeName)
                        .font(Theme.Fonts.body(15))
                        .foregroundColor(Theme.Colors.textPrimary)

                    if workout.isFromWatch {
                        HStack(spacing: 2) {
                            Image(systemName: "applewatch")
                                .font(.system(size: 9))
                            Text("Watch")
                                .font(.system(size: 9))
                        }
                        .foregroundColor(Theme.Colors.textTertiary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Theme.Colors.surfaceLight)
                        .cornerRadius(4)
                    }
                }

                HStack(spacing: 4) {
                    Text(workout.formattedDistance + " · " + workout.formattedDuration)
                        .font(Theme.Fonts.caption(13))
                        .foregroundColor(Theme.Colors.textSecondary)

                    if workout.isPending {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 9))
                            .foregroundColor(Theme.Colors.neonOrange)
                    }
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(workout.formattedPace)
                    .font(Theme.Fonts.metricSmall(16))
                    .foregroundColor(Theme.Colors.textPrimary)

                Text("/km")
                    .font(Theme.Fonts.caption(10))
                    .foregroundColor(Theme.Colors.textTertiary)
            }

            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundColor(Theme.Colors.textTertiary)
        }
        .padding(16)
        .glassBackground()
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 48))
                .foregroundColor(Theme.Colors.textTertiary)

            Text("운동 기록이 없습니다")
                .font(Theme.Fonts.body())
                .foregroundColor(Theme.Colors.textSecondary)
        }
        .padding(.top, 80)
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

    // MARK: - Data (로컬)
    private func loadWorkouts() {
        isLoading = true
        currentPage = 0
        workouts = localStore.getWorkouts(page: 0, size: pageSize)
        hasMorePages = workouts.count >= pageSize
        isLoading = false
    }

    private func loadMore() {
        currentPage += 1
        let newWorkouts = localStore.getWorkouts(page: currentPage, size: pageSize)
        if newWorkouts.isEmpty {
            hasMorePages = false
        } else {
            workouts.append(contentsOf: newWorkouts)
            hasMorePages = newWorkouts.count >= pageSize
        }
    }
}
