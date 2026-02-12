import Foundation
import Network
import Combine

/// 백그라운드 동기화 매니저
/// - 네트워크 연결 시 pending 운동을 서버에 업로드
/// - 현재 백엔드 미연결 상태에서는 아무 동작 안 함 (에러 무시)
@MainActor
final class SyncManager: ObservableObject {
    private let localStore: LocalStore
    private let monitor = NWPathMonitor()
    private let monitorQueue = DispatchQueue(label: "com.hiit.networkMonitor")

    @Published var isConnected = false
    @Published var isSyncing = false
    @Published var lastSyncDate: Date?

    init(localStore: LocalStore) {
        self.localStore = localStore
        startMonitoring()
    }

    deinit {
        monitor.cancel()
    }

    // MARK: - Network Monitoring

    private func startMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                let wasConnected = self.isConnected
                self.isConnected = path.status == .satisfied

                // 네트워크 복구 시 자동 동기화
                if !wasConnected && self.isConnected {
                    await self.syncAll()
                }
            }
        }
        monitor.start(queue: monitorQueue)
    }

    // MARK: - Sync Operations

    func syncAll() async {
        guard isConnected && !isSyncing else { return }

        isSyncing = true
        defer {
            isSyncing = false
            lastSyncDate = Date()
        }

        await uploadPendingWorkouts()
        // 향후: await downloadNewWorkouts()
    }

    /// pending 운동 데이터를 서버에 업로드
    private func uploadPendingWorkouts() async {
        let pendingWorkouts = localStore.getPendingWorkouts()
        guard !pendingWorkouts.isEmpty else { return }

        let formatter = ISO8601DateFormatter()

        for workout in pendingWorkouts {
            do {
                let dto = WorkoutRequestDTO(
                    type: workout.workoutType,
                    device: workout.device,
                    startTime: formatter.string(from: workout.startDate),
                    endTime: formatter.string(from: workout.endDate),
                    distance: workout.totalDistance,
                    duration: Int(workout.totalDuration),
                    avgPace: workout.averagePace,
                    avgHeartRate: workout.averageHeartRate,
                    calories: workout.totalCalories,
                    totalSets: nil,
                    sprintDistance: nil,
                    sprintPaceSeconds: nil,
                    recoveryPaceSeconds: nil,
                    laps: workout.laps.isEmpty ? nil : workout.laps.map { lap in
                        LapRequestDTO(
                            number: lap.number,
                            distance: lap.distance,
                            duration: Int(lap.duration),
                            avgPace: lap.averagePace,
                            avgHeartRate: lap.averageHeartRate,
                            type: lap.lapType ?? "NORMAL"
                        )
                    }
                )

                let response = try await APIClient.shared.request(
                    WorkoutEndpoint.create(dto),
                    responseType: WorkoutResponseDTO.self
                )

                localStore.markSynced(workout, serverId: response.id)
            } catch {
                // 서버 연결 실패 시 무시 — 다음 연결 시 재시도
                print("[SyncManager] 업로드 실패 (\(workout.id)): \(error.localizedDescription)")
                continue
            }
        }
    }

    /// 서버에서 새로운 운동 데이터를 다운로드 (향후 구현)
    private func downloadNewWorkouts() async {
        // TODO: 서버에서 로컬에 없는 운동 가져오기
        // GET /api/workouts?after={lastSyncDate}
        // → 로컬 DB에 serverId로 중복 체크 후 insert
    }
}

