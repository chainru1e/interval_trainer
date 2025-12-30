//
//  IntervalConfig.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/23/25.
//

import Foundation

struct IntervalConfig: Codable {
    let totalSets: Int              // 총 세트 수
    let sprintPace: Double          // 질주 목표 페이스 (분/km)
    let recoveryPace: Double        // 회복 목표 페이스 (분/km)
    let isTrack: Bool               // 트랙 여부
    
    // 랩 거리
    var lapDistance: Double {
        isTrack ? 400.0 : 1000.0  // 미터
    }
    
    // 예상 총 거리
    var estimatedDistance: Double {
        (lapDistance / 1000.0) * 2.0 * Double(totalSets)  // km
    }
    
    // 기본 트랙 설정
    static var defaultTrack: IntervalConfig {
        IntervalConfig(
            totalSets: 7,
            sprintPace: 4.5,
            recoveryPace: 6.0,
            isTrack: true
        )
    }
    
    // 기본 야외 설정
    static var defaultOutdoor: IntervalConfig {
        IntervalConfig(
            totalSets: 5,
            sprintPace: 4.0,
            recoveryPace: 6.5,
            isTrack: false
        )
    }
}
