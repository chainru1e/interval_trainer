//
//  Lap.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/23/25.
//

import Foundation

struct Lap: Identifiable, Codable {
    let id: UUID
    let number: Int
    let distance: Double           // 미터
    let duration: TimeInterval     // 초
    let averagePace: Double        // 분/km
    let averageHeartRate: Int      // bpm
    let timestamp: Date
    
    // 트랙 전용: 랩 타입 (질주/회복)
    let lapType: LapType?
    
    init(
        id: UUID = UUID(),
        number: Int,
        distance: Double,
        duration: TimeInterval,
        averagePace: Double,
        averageHeartRate: Int,
        timestamp: Date = Date(),
        lapType: LapType? = nil
    ) {
        self.id = id
        self.number = number
        self.distance = distance
        self.duration = duration
        self.averagePace = averagePace
        self.averageHeartRate = averageHeartRate
        self.timestamp = timestamp
        self.lapType = lapType
    }
}

// MARK: - Lap Type
enum LapType: String, Codable {
    case sprint = "질주"
    case recovery = "회복"
    case warmup = "워밍업"
    case cooldown = "쿨다운"      // ← 이 줄이 있어야 함!
    case normal = "일반"
    
    var color: String {
        switch self {
        case .sprint:
            return "red"
        case .recovery:
            return "blue"
        case .warmup:
            return "yellow"
        case .cooldown:           // ← 이 case가 있어야 함!
            return "green"
        case .normal:
            return "gray"
        }
    }
}
