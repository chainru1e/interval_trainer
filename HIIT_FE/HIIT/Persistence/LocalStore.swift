import Foundation
import SwiftData
import SwiftUI
import Combine

@MainActor
final class LocalStore: ObservableObject {
    let objectWillChange = ObservableObjectPublisher()
    let modelContainer: ModelContainer
    let modelContext: ModelContext
    @Published var lastSaveError: String?

    init() {
        let schema = Schema([WorkoutRecord.self, GoalRecord.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: false)
        do {
            let container = try ModelContainer(for: schema, configurations: [config])
            self.modelContainer = container
            self.modelContext = container.mainContext
        } catch {
            // DB 손상 시 인메모리로 폴백 (앱 크래시 방지)
            print("⚠️ SwiftData 초기화 실패, 인메모리 모드로 전환: \(error)")
            let fallbackConfig = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try! ModelContainer(for: schema, configurations: [fallbackConfig])
            self.modelContainer = container
            self.modelContext = container.mainContext
        }
    }

    /// 안전한 저장 — 실패 시 에러 메시지를 lastSaveError에 기록
    private func safeSave() {
        do {
            try modelContext.save()
            lastSaveError = nil
        } catch {
            lastSaveError = "저장 실패: \(error.localizedDescription)"
            print("❌ SwiftData 저장 실패: \(error)")
        }
    }

    // MARK: - Workout CRUD

    @discardableResult
    func saveWorkout(
        workoutType: String,
        startDate: Date,
        endDate: Date,
        totalDistance: Double,
        totalDuration: Double,
        averagePace: Double,
        averageHeartRate: Int,
        totalCalories: Double,
        device: String = "IPHONE",
        laps: [LapRecord] = []
    ) -> WorkoutRecord {
        let record = WorkoutRecord(
            workoutType: workoutType,
            startDate: startDate,
            endDate: endDate,
            totalDistance: totalDistance,
            totalDuration: totalDuration,
            averagePace: averagePace,
            averageHeartRate: averageHeartRate,
            totalCalories: totalCalories,
            device: device,
            laps: laps
        )
        modelContext.insert(record)
        safeSave()
        objectWillChange.send()
        return record
    }

    func getWorkouts(page: Int = 0, size: Int = 20) -> [WorkoutRecord] {
        var descriptor = FetchDescriptor<WorkoutRecord>(
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        descriptor.fetchOffset = page * size
        descriptor.fetchLimit = size
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    func getRecentWorkouts(count: Int = 3) -> [WorkoutRecord] {
        var descriptor = FetchDescriptor<WorkoutRecord>(
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        descriptor.fetchLimit = count
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    func getAllWorkouts() -> [WorkoutRecord] {
        let descriptor = FetchDescriptor<WorkoutRecord>(
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    func getWorkoutCount() -> Int {
        let descriptor = FetchDescriptor<WorkoutRecord>()
        return (try? modelContext.fetchCount(descriptor)) ?? 0
    }

    func deleteWorkout(_ record: WorkoutRecord) {
        modelContext.delete(record)
        safeSave()
        objectWillChange.send()
    }

    // MARK: - Weekly Stats (로컬 계산)

    func getWeeklyStats() -> WeeklyStats {
        let calendar = Calendar.current
        let now = Date()

        // 이번 주 월요일 구하기
        var components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now)
        components.weekday = 2 // 월요일
        guard let monday = calendar.date(from: components) else { return .empty }

        let startOfMonday = calendar.startOfDay(for: monday)
        guard let endOfSunday = calendar.date(byAdding: .day, value: 7, to: startOfMonday) else { return .empty }

        // 이번 주 운동 가져오기
        let predicate = #Predicate<WorkoutRecord> {
            $0.startDate >= startOfMonday && $0.startDate < endOfSunday
        }
        let descriptor = FetchDescriptor<WorkoutRecord>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.startDate)]
        )
        let workouts = (try? modelContext.fetch(descriptor)) ?? []

        var stats = WeeklyStats()
        stats.workoutCount = workouts.count

        for workout in workouts {
            stats.totalDistance += workout.totalDistance
            stats.totalDuration += workout.totalDuration

            // 요일별 거리 (0=월, 6=일)
            let weekday = calendar.component(.weekday, from: workout.startDate)
            // Calendar: 1=일, 2=월, ..., 7=토 → 변환: 월=0, 화=1, ..., 일=6
            let index = weekday == 1 ? 6 : weekday - 2
            if index >= 0 && index < 7 {
                stats.dailyDistances[index] += workout.totalDistance
            }
        }

        return stats
    }

    // MARK: - Total Stats (로컬 계산)

    func getTotalStats() -> TotalStats {
        let workouts = getAllWorkouts()

        var stats = TotalStats()
        stats.totalWorkouts = workouts.count

        var totalPaceSum: Double = 0
        var paceCount: Int = 0

        for workout in workouts {
            stats.totalDistance += workout.totalDistance
            stats.totalDuration += workout.totalDuration
            if workout.averagePace > 0 && workout.averagePace < 100 {
                totalPaceSum += workout.averagePace
                paceCount += 1
            }
        }

        if paceCount > 0 {
            stats.averagePace = totalPaceSum / Double(paceCount)
        }

        return stats
    }

    // MARK: - Personal Records (로컬 계산)

    func getPersonalRecords() -> [PersonalRecordItem] {
        let workouts = getAllWorkouts()

        let distances: [(String, Double)] = [
            ("1km", 1000),
            ("5km", 5000),
            ("10km", 10000),
            ("하프", 21097.5),
            ("풀", 42195)
        ]

        return distances.map { label, meters in
            // 해당 거리 이상 뛴 운동 중 최고 페이스 찾기
            let qualifying = workouts.filter { $0.totalDistance >= meters && $0.averagePace > 0 }
            let best = qualifying.min(by: { $0.averagePace < $1.averagePace })

            return PersonalRecordItem(
                distanceLabel: label,
                distanceMeters: meters,
                bestPace: best?.averagePace,
                bestDate: best?.startDate
            )
        }
    }

    // MARK: - Goal CRUD

    @discardableResult
    func saveGoal(
        goalType: String,
        targetValue: Double,
        startDate: Date = Date(),
        endDate: Date? = nil
    ) -> GoalRecord {
        let end = endDate ?? Calendar.current.date(byAdding: .month, value: 1, to: startDate) ?? Date()
        let record = GoalRecord(
            goalType: goalType,
            targetValue: targetValue,
            startDate: startDate,
            endDate: end
        )
        modelContext.insert(record)
        safeSave()
        objectWillChange.send()
        return record
    }

    func getActiveGoals() -> [GoalRecord] {
        let now = Date()
        let predicate = #Predicate<GoalRecord> {
            $0.isCompleted == false && $0.endDate > now
        }
        let descriptor = FetchDescriptor<GoalRecord>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.endDate)]
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    func updateGoalProgress() {
        let goals = getActiveGoals()

        for goal in goals {
            let goalStart = goal.startDate
            let goalEnd = goal.endDate
            let predicate = #Predicate<WorkoutRecord> {
                $0.startDate >= goalStart && $0.startDate <= goalEnd
            }
            let descriptor = FetchDescriptor<WorkoutRecord>(predicate: predicate)
            let workouts = (try? modelContext.fetch(descriptor)) ?? []

            switch goal.goalType {
            case "DISTANCE":
                goal.currentValue = workouts.reduce(0) { $0 + $1.totalDistance }
            case "DURATION":
                goal.currentValue = workouts.reduce(0) { $0 + $1.totalDuration }
            case "WORKOUT_COUNT":
                goal.currentValue = Double(workouts.count)
            default:
                break
            }

            if goal.currentValue >= goal.targetValue {
                goal.isCompleted = true
            }
        }
        safeSave()
    }

    // MARK: - Sync Helpers

    func getPendingWorkouts() -> [WorkoutRecord] {
        let predicate = #Predicate<WorkoutRecord> {
            $0.syncStatus == "pending"
        }
        let descriptor = FetchDescriptor<WorkoutRecord>(predicate: predicate)
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    func markSynced(_ record: WorkoutRecord, serverId: Int) {
        record.serverId = serverId
        record.syncStatus = "synced"
        safeSave()
    }
}
