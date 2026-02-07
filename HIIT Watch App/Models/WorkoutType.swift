//
//  WorkoutType.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/23/25.
//


import Foundation

enum WorkoutType: String, CaseIterable, Codable {
    case basic = "야외 러닝"
    case track = "트랙 러닝"
    case treadmill = "트레드밀"
    case intervalTrack = "인터벌"

    var icon: String {
        switch self {
        case .basic:
            return "figure.run"
        case .track:
            return "oval"
        case .treadmill:
            return "figure.run.treadmill"
        case .intervalTrack:
            return "repeat"
        }
    }

    var description: String {
        switch self {
        case .basic:
            return "자유롭게 러닝을 기록합니다"
        case .track:
            return "트랙에서 랩 타임 측정"
        case .treadmill:
            return "트레드밀 러닝 기록"
        case .intervalTrack:
            return "트랙 인터벌 트레이닝"
        }
    }

    var accentColor: String {
        switch self {
        case .basic:
            return "blue"
        case .track:
            return "purple"
        case .treadmill:
            return "cyan"
        case .intervalTrack:
            return "orange"
        }
    }

    var isInterval: Bool {
        return self == .intervalTrack
    }

    var isTrack: Bool {
        switch self {
        case .track, .intervalTrack:
            return true
        case .basic, .treadmill:
            return false
        }
    }

    var supportsLaps: Bool {
        return self == .track || self.isInterval
    }
}
