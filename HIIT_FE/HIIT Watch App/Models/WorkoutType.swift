//
//  WorkoutType.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/23/25.
//


import Foundation

enum WorkoutType: String, CaseIterable, Codable {
    case intervalTrack = "인터벌"

    var icon: String {
        return "repeat"
    }

    var description: String {
        return "트랙 인터벌 트레이닝"
    }

    var accentColor: String {
        return "orange"
    }

    var isInterval: Bool {
        return true
    }

    var isTrack: Bool {
        return true
    }

    var supportsLaps: Bool {
        return true
    }
}
