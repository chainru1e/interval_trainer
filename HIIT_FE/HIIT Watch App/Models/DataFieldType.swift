//
//  DataFieldType.swift
//  HIIT Watch App
//
//  Created by 조승범 on 2/17/26.
//

import Foundation
import SwiftUI

enum DataFieldType: String, Codable, CaseIterable, Identifiable {
    case lapTime = "LAP_TIME"
    case lapDistance = "LAP_DISTANCE"
    case setCount = "SET_COUNT"
    case pace = "PACE"
    case avgPace = "AVG_PACE"
    case totalDistance = "TOTAL_DISTANCE"
    case paceDiff = "PACE_DIFF"
    case heartRate = "HEART_RATE"
    case duration = "DURATION"
    case calories = "CALORIES"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .lapTime: return "랩 타임"
        case .lapDistance: return "랩 거리"
        case .setCount: return "세트"
        case .pace: return "페이스"
        case .avgPace: return "평균 페이스"
        case .totalDistance: return "총 거리"
        case .paceDiff: return "페이스 차이"
        case .heartRate: return "심박수"
        case .duration: return "경과 시간"
        case .calories: return "칼로리"
        }
    }

    var label: String {
        switch self {
        case .lapTime: return "LAP TIME"
        case .lapDistance: return "LAP DIST"
        case .setCount: return "SETS"
        case .pace: return "PACE"
        case .avgPace: return "AVG PACE"
        case .totalDistance: return "DISTANCE"
        case .paceDiff: return "DIFF"
        case .heartRate: return "HR"
        case .duration: return "TIME"
        case .calories: return "CAL"
        }
    }

    var icon: String {
        switch self {
        case .lapTime: return "timer"
        case .lapDistance: return "ruler"
        case .setCount: return "repeat"
        case .pace: return "speedometer"
        case .avgPace: return "gauge.medium"
        case .totalDistance: return "figure.run"
        case .paceDiff: return "arrow.up.arrow.down"
        case .heartRate: return "heart.fill"
        case .duration: return "clock"
        case .calories: return "flame.fill"
        }
    }

    static let defaultFields: [DataFieldType] = [.lapTime, .lapDistance, .setCount]
}
