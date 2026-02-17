import SwiftUI

struct IntervalCalendarView: View {
    @EnvironmentObject var localStore: LocalStore
    @State private var currentMonth = Date()
    @State private var workoutDates: Set<String> = []

    private let calendar = Calendar.current
    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    private let monthFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy년 M월"
        f.locale = Locale(identifier: "ko_KR")
        return f
    }()

    private let weekdays = ["월", "화", "수", "목", "금", "토", "일"]

    var body: some View {
        VStack(spacing: Theme.Layout.spacingL) {
            // Month navigation
            HStack {
                Button {
                    withAnimation { changeMonth(by: -1) }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: Theme.FontSize.body, weight: .semibold))
                        .foregroundColor(Theme.Colors.textSecondary)
                }

                Spacer()

                Text(monthFormatter.string(from: currentMonth))
                    .font(Theme.Fonts.subtitle(Theme.FontSize.subtitle))
                    .foregroundColor(Theme.Colors.textPrimary)

                Spacer()

                Button {
                    withAnimation { changeMonth(by: 1) }
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.system(size: Theme.FontSize.body, weight: .semibold))
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }

            // Weekday headers
            HStack(spacing: 0) {
                ForEach(weekdays, id: \.self) { day in
                    Text(day)
                        .font(Theme.Fonts.caption(Theme.FontSize.caption))
                        .foregroundColor(Theme.Colors.textTertiary)
                        .frame(maxWidth: .infinity)
                }
            }

            // Calendar grid
            let days = generateDaysInMonth()
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7), spacing: Theme.Layout.spacingS) {
                ForEach(days, id: \.self) { day in
                    if day == 0 {
                        Text("")
                            .frame(height: Theme.Layout.scaled(36))
                    } else {
                        let dateStr = dateString(for: day)
                        let hasWorkout = workoutDates.contains(dateStr)
                        let isToday = isCurrentDay(day)

                        VStack(spacing: Theme.Layout.spacingXXS) {
                            Text("\(day)")
                                .font(Theme.Fonts.body(Theme.FontSize.captionLarge))
                                .foregroundColor(isToday ? Theme.Colors.neonOrange : Theme.Colors.textPrimary)
                                .fontWeight(isToday ? .bold : .regular)

                            Circle()
                                .fill(hasWorkout ? Theme.Colors.neonOrange : Color.clear)
                                .frame(width: Theme.Layout.spacingIconText, height: Theme.Layout.spacingIconText)
                        }
                        .frame(height: Theme.Layout.scaled(36))
                    }
                }
            }
        }
        .padding(Theme.Layout.spacingL)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.large)
                .fill(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Radius.large)
                        .stroke(Theme.Colors.neonOrange.opacity(0.15), lineWidth: 1)
                )
        )
        .onAppear { loadWorkoutDates() }
        .onChange(of: currentMonth) { _, _ in loadWorkoutDates() }
    }

    // MARK: - Helpers

    private func changeMonth(by value: Int) {
        if let newMonth = calendar.date(byAdding: .month, value: value, to: currentMonth) {
            currentMonth = newMonth
        }
    }

    private func generateDaysInMonth() -> [Int] {
        guard let range = calendar.range(of: .day, in: .month, for: currentMonth),
              let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: currentMonth)) else {
            return []
        }

        // 월요일 = 1 기준으로 시작 요일 계산
        var weekday = calendar.component(.weekday, from: firstDay)
        weekday = (weekday + 5) % 7  // Sun=0 → Mon=0 offset

        var days: [Int] = Array(repeating: 0, count: weekday)
        days.append(contentsOf: Array(range))
        return days
    }

    private func dateString(for day: Int) -> String {
        let components = calendar.dateComponents([.year, .month], from: currentMonth)
        guard let date = calendar.date(from: DateComponents(year: components.year, month: components.month, day: day)) else {
            return ""
        }
        return dateFormatter.string(from: date)
    }

    private func isCurrentDay(_ day: Int) -> Bool {
        let today = calendar.dateComponents([.year, .month, .day], from: Date())
        let current = calendar.dateComponents([.year, .month], from: currentMonth)
        return today.year == current.year && today.month == current.month && today.day == day
    }

    private func loadWorkoutDates() {
        let components = calendar.dateComponents([.year, .month], from: currentMonth)
        guard let start = calendar.date(from: components),
              let end = calendar.date(byAdding: .month, value: 1, to: start) else { return }

        let workouts = localStore.getAllWorkouts().filter { workout in
            workout.workoutType == "INTERVAL_TRACK" &&
            workout.startDate >= start &&
            workout.startDate < end
        }

        workoutDates = Set(workouts.map { dateFormatter.string(from: $0.startDate) })
    }
}
