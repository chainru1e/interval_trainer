import SwiftUI

struct WorkoutDetailView: View {
    let workout: WorkoutRecord

    var body: some View {
        ZStack {
            Theme.Gradients.backgroundGradient.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: Theme.Layout.paddingH) {
                    // Header
                    headerSection

                    // Metrics
                    metricsGrid

                    // Laps
                    let laps = workout.laps
                    if !laps.isEmpty {
                        lapsSection(laps)
                    }
                }
                .padding()
            }
        }
        .navigationTitle(workout.workoutTypeName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private var headerSection: some View {
        VStack(spacing: Theme.Layout.spacingM) {
            ZStack {
                Circle()
                    .fill(accentColor.opacity(0.15))
                    .frame(width: Theme.Layout.iconCircleLarge, height: Theme.Layout.iconCircleLarge)

                Image(systemName: workout.workoutIcon)
                    .font(.system(size: Theme.FontSize.metricLarge))
                    .foregroundColor(accentColor)
            }

            Text(workout.workoutTypeName)
                .font(Theme.Fonts.title())
                .foregroundColor(Theme.Colors.textPrimary)

            Text(formattedStartDate)
                .font(Theme.Fonts.caption(Theme.FontSize.captionSmall))
                .foregroundColor(Theme.Colors.textSecondary)

            if workout.isFromWatch {
                HStack(spacing: Theme.Layout.spacingXS) {
                    Image(systemName: "applewatch")
                    Text("Apple Watch에서 기록됨")
                }
                .font(Theme.Fonts.caption(Theme.FontSize.caption))
                .foregroundColor(Theme.Colors.textTertiary)
            }

            if workout.isPending {
                HStack(spacing: Theme.Layout.spacingXS) {
                    Image(systemName: "arrow.triangle.2.circlepath")
                    Text("동기화 대기 중")
                }
                .font(Theme.Fonts.caption(Theme.FontSize.caption))
                .foregroundColor(Theme.Colors.neonOrange)
            }
        }
        .padding(.vertical)
    }

    private var metricsGrid: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: Theme.Layout.spacingM) {
            detailMetric(label: "거리", value: workout.formattedDistance, color: Theme.Colors.neonOrange)
            detailMetric(label: "시간", value: workout.formattedDuration, color: Theme.Colors.neonOrange)
            detailMetric(label: "페이스", value: workout.formattedPace, color: Theme.Colors.neonOrange)

            if workout.averageHeartRate > 0 {
                detailMetric(label: "심박수", value: "\(workout.averageHeartRate) bpm", color: Theme.Colors.neonRed)
            }
            if workout.totalCalories > 0 {
                detailMetric(label: "칼로리", value: String(format: "%.0f kcal", workout.totalCalories), color: Theme.Colors.neonOrange)
            }
        }
    }

    private func detailMetric(label: String, value: String, color: Color) -> some View {
        VStack(spacing: Theme.Layout.spacingIconText) {
            Text(label)
                .font(Theme.Fonts.caption(Theme.FontSize.unitLabel))
                .foregroundColor(Theme.Colors.textSecondary)

            Text(value)
                .font(Theme.Fonts.metricSmall(Theme.FontSize.subtitle))
                .foregroundColor(Theme.Colors.textPrimary)
                .shadow(color: color.opacity(0.3), radius: 6)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Layout.spacingCardInner)
        .glassBackground()
        .neonBorder(color, cornerRadius: Theme.Radius.medium)
    }

    private func lapsSection(_ laps: [LapRecord]) -> some View {
        VStack(alignment: .leading, spacing: Theme.Layout.spacingM) {
            Text("랩 기록")
                .font(Theme.Fonts.subtitle())
                .foregroundColor(Theme.Colors.textPrimary)

            ForEach(laps) { lap in
                HStack {
                    Text("Lap \(lap.number)")
                        .font(Theme.Fonts.body(Theme.FontSize.captionLarge))
                        .foregroundColor(lapColor(for: lap.lapType))
                        .frame(width: Theme.Layout.lapLabelWidth, alignment: .leading)

                    Text(lap.formattedDistance)
                        .font(Theme.Fonts.caption(Theme.FontSize.captionSmall))
                        .foregroundColor(Theme.Colors.textSecondary)

                    Spacer()

                    Text(lap.formattedPace)
                        .font(Theme.Fonts.metricSmall(Theme.FontSize.bodySmall))
                        .foregroundColor(Theme.Colors.textPrimary)

                    Text("/km")
                        .font(Theme.Fonts.caption(Theme.Layout.scaled(10)))
                        .foregroundColor(Theme.Colors.textTertiary)
                }
                .padding(.horizontal, Theme.Layout.spacingCardInner)
                .padding(.vertical, Theme.Layout.scaled(10))
                .glassBackground(cornerRadius: Theme.Radius.small)
            }
        }
    }

    private func lapColor(for type: String?) -> Color {
        switch type {
        case "SPRINT": return Theme.Colors.neonRed
        case "RECOVERY": return Theme.Colors.neonCyan
        default: return Theme.Colors.textPrimary
        }
    }

    private var accentColor: Color {
        switch workout.workoutType {
        case "BASIC": return Theme.Colors.neonCyan
        case "TRACK": return Theme.Colors.neonPurple
        case "TREADMILL": return Theme.Colors.neonGreen
        case "INTERVAL_TRACK": return Theme.Colors.neonOrange
        default: return Theme.Colors.neonCyan
        }
    }

    private var formattedStartDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy.MM.dd HH:mm"
        return formatter.string(from: workout.startDate)
    }
}
