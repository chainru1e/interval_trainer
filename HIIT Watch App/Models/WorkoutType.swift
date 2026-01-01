//
//  WorkoutType.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/23/25.
//


import Foundation

enum WorkoutType: String, CaseIterable, Codable {
    case basic = "기본 러닝"
    case track = "트랙 러닝"
    case intervalTrack = "인터벌 (트랙)"
    case intervalOutdoor = "인터벌 (야외)"
    
    var icon: String {
        switch self {
        case .basic:
            return "figure.run"
        case .track:
            return "oval"
        case .intervalTrack:
            return "repeat"
        case .intervalOutdoor:
            return "map"
        }
    }
    
    var description: String {
        switch self {
        case .basic:
            return "자유롭게 러닝을 기록합니다"
        case .track:
            return "트랙에서 랩 타임 측정"
        case .intervalTrack:
            return "트랙 인터벌 트레이닝"
        case .intervalOutdoor:
            return "야외 인터벌 트레이닝"
        }
    }
    
    var accentColor: String {
        switch self {
        case .basic:
            return "blue"
        case .track:
            return "purple"
        case .intervalTrack:
            return "orange"
        case .intervalOutdoor:
            return "green"
        }
    }
    
    var isInterval: Bool {
        switch self {
        case .intervalTrack, .intervalOutdoor:
            return true
        case .basic, .track:
            return false
        }
    }
    
    var isTrack: Bool {
        switch self {
        case .track, .intervalTrack:
            return true
        case .basic, .intervalOutdoor:
            return false
        }
    }
    
    var supportsLaps: Bool {
        return self == .track || self.isInterval
    }
}
