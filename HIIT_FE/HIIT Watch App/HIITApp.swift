//
//  HIITApp.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/23/25.
//

//
//  HIITApp.swift
//  HIIT Watch App
//


import SwiftUI

@main
struct HIITApp: App {
    @StateObject private var healthKitManager = HealthKitManager.shared
    @State private var showingPermissionSheet = false
    
    var body: some Scene {
        WindowGroup {
            HomeView()
                .onAppear {
                    // Watch ↔ iPhone 세션 활성화
                    WatchSessionManager.shared.activate()

                    // 이전에 권한이 부여되었는지 확인
                    healthKitManager.checkAuthorizationStatus()
                    if !healthKitManager.isAuthorized {
                        showingPermissionSheet = true
                    }
                }
                .sheet(isPresented: $showingPermissionSheet) {
                    PermissionRequestView(isPresented: $showingPermissionSheet)
                }
                .task {
                    await syncPendingWorkouts()
                }
        }
    }

    /// 앱 시작 시 오프라인 큐에 저장된 운동 데이터를 백엔드에 전송
    private func syncPendingWorkouts() async {
        let queue = PendingWorkoutQueue.shared
        guard !queue.isEmpty, TokenManager.shared.isAuthenticated else { return }

        let pending = queue.getAll()
        for workout in pending {
            let dto = workout.toRequestDTO()
            do {
                let _: WorkoutResponseDTO = try await APIClient.shared.request(
                    WorkoutEndpoint.create(dto),
                    responseType: WorkoutResponseDTO.self
                )
                queue.remove(workout)
            } catch {
                break
            }
        }
    }
}
