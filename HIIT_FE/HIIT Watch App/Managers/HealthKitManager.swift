//
//  HealthKitManager.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/28/25.
//


import Foundation
import HealthKit
import Combine

@MainActor
class HealthKitManager: ObservableObject {
    static let shared = HealthKitManager()

    let healthStore = HKHealthStore()

    @Published var isAuthorized: Bool = false

    // 요청할 데이터 타입
    let typesToRead: Set<HKObjectType> = [
        HKObjectType.quantityType(forIdentifier: .heartRate)!,
        HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
        HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning)!,
        HKObjectType.workoutType()
    ]

    let typesToShare: Set<HKSampleType> = [
        HKObjectType.quantityType(forIdentifier: .heartRate)!,
        HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
        HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning)!,
        HKObjectType.workoutType()
    ]

    private init() {}

    // 권한 요청
    func requestAuthorization(completion: @escaping @Sendable (Bool, Error?) -> Void) {
        guard HKHealthStore.isHealthDataAvailable() else {
            completion(false, nil)
            return
        }

        healthStore.requestAuthorization(toShare: typesToShare, read: typesToRead) { [weak self] success, error in
            let manager = self
            Task { @MainActor in
                manager?.checkAuthorizationStatus()
            }
            completion(success, error)
        }
    }

    // 권한 상태 확인
    // authorizationStatus(for:)는 sharing(쓰기) 권한만 확인 가능
    // HealthKit은 프라이버시 보호를 위해 읽기 권한 상태를 알려주지 않음
    // → 쓰기 권한(workoutType)이 승인되었으면 authorized로 간주
    func checkAuthorizationStatus() {
        let workoutType = HKObjectType.workoutType()
        let status = healthStore.authorizationStatus(for: workoutType)
        self.isAuthorized = (status == .sharingAuthorized)
    }
}
