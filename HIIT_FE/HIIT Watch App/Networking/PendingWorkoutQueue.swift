import Foundation

final class PendingWorkoutQueue {
    static let shared = PendingWorkoutQueue()

    private let key = "com.hiit.pendingWorkouts"
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private init() {}

    var isEmpty: Bool {
        getAll().isEmpty
    }

    var count: Int {
        getAll().count
    }

    func enqueue(_ workout: WorkoutData) {
        var queue = getAll()
        queue.append(workout)
        save(queue)
    }

    func getAll() -> [WorkoutData] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let workouts = try? decoder.decode([WorkoutData].self, from: data) else {
            return []
        }
        return workouts
    }

    func remove(_ workout: WorkoutData) {
        var queue = getAll()
        queue.removeAll { $0.id == workout.id }
        save(queue)
    }

    func clear() {
        UserDefaults.standard.removeObject(forKey: key)
    }

    private func save(_ workouts: [WorkoutData]) {
        if let data = try? encoder.encode(workouts) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
