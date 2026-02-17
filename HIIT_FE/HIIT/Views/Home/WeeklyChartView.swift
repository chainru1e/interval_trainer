import SwiftUI
import Charts

struct WeeklyChartView: View {
    let dailyDistances: [Double] // 7개 [월~일], 단위: 미터
    @State private var animateChart = false

    private var chartData: [DayDistance] {
        let days = ["월", "화", "수", "목", "금", "토", "일"]
        return days.enumerated().map { index, day in
            let km = index < dailyDistances.count ? dailyDistances[index] / 1000.0 : 0
            return DayDistance(day: day, distance: km)
        }
    }

    private var hasData: Bool {
        dailyDistances.contains(where: { $0 > 0 })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Layout.spacingM) {
            Text("주간 러닝")
                .font(Theme.Fonts.subtitle(Theme.FontSize.body))
                .foregroundColor(Theme.Colors.textPrimary)
                .padding(.horizontal)

            if !hasData {
                placeholderChart
            } else {
                Chart(chartData) { item in
                    BarMark(
                        x: .value("요일", item.day),
                        y: .value("거리", animateChart ? item.distance : 0)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Theme.Colors.neonCyan, Theme.Colors.neonCyan.opacity(0.4)],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .cornerRadius(4)
                }
                .chartYAxis {
                    AxisMarks(position: .leading) { value in
                        AxisValueLabel {
                            if let km = value.as(Double.self) {
                                Text(String(format: "%.0f", km))
                                    .font(Theme.Fonts.caption(Theme.FontSize.unitLabel))
                                    .foregroundColor(Theme.Colors.textTertiary)
                            }
                        }
                    }
                }
                .chartXAxis {
                    AxisMarks { value in
                        AxisValueLabel {
                            if let day = value.as(String.self) {
                                Text(day)
                                    .font(Theme.Fonts.caption(Theme.FontSize.unitLabel))
                                    .foregroundColor(Theme.Colors.textSecondary)
                            }
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical, Theme.Layout.spacingL)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(0.2)) {
                animateChart = true
            }
        }
    }

    private var placeholderChart: some View {
        HStack(alignment: .bottom, spacing: Theme.Layout.spacingS) {
            ForEach(["월", "화", "수", "목", "금", "토", "일"], id: \.self) { day in
                VStack {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Theme.Colors.surfaceLight)
                        .frame(height: Theme.Layout.spacingHuge)

                    Text(day)
                        .font(Theme.Fonts.caption(Theme.FontSize.unitLabel))
                        .foregroundColor(Theme.Colors.textTertiary)
                }
            }
        }
        .frame(height: Theme.Layout.scaled(100))
        .padding(.horizontal)
    }
}

struct DayDistance: Identifiable {
    let id = UUID()
    let day: String
    let distance: Double // km
}
