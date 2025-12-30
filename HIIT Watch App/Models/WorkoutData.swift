//
//  WorkoutData.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/24/25.
//

import Foundation

struct WorkoutData: Identifiable,Codable {
    let id: UUID
    let type: WorkoutType
    let startDate: Date
    let endDate: Date
    let totalDistance: Double
    let totalDuration: TimeInterval
    let averagePace: Double
    let averageHeartRate: Int
    let totalCalories: Double
    let laps: [Lap]
    
    //인터벌 전용 데이터
    let intervalConfig: IntervalConfig?
    
    init(
        id: UUID = UUID(),
        type: WorkoutType,
        startDate: Date,
        endDate: Date,
        totalDistance: Double,
        totalDuration: TimeInterval,
        averagePace: Double,
        averageHeartRate: Int,
        totalCalories: Double,
        laps: [Lap],
        intervalConfig: IntervalConfig? = nil
    ) {
        self.id = id
        self.type = type
        self.startDate = startDate
        self.endDate = endDate
        self.totalDistance = totalDistance
        self.totalDuration = totalDuration
        self.averagePace = averagePace
        self.averageHeartRate = averageHeartRate
        self.totalCalories = totalCalories
        self.laps = laps
        self.intervalConfig = intervalConfig
    }
    
}
