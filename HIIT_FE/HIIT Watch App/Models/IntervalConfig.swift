//
//  IntervalConfig.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/23/25.
//

import Foundation

struct IntervalConfig: Codable {
    let totalSets: Int              // 총 세트 수
    let sprintPaceSeconds: Int      // 질주 목표 페이스 (초/km) ex) 270 = 4'30"
    let recoveryPaceSeconds: Int    // 회복 목표 페이스 (초/km) ex) 360 = 6'00"
    let lane: Int                   // 트랙 레인 (1~8)
    let sprintDistance: Int         // 질주 거리 (미터) ex) 200, 400, 800, 1000
    let paceAlertThreshold: Int     // 페이스 알람 오차 (초) - 목표 대비 ±N초 벗어나면 알람

    // 레인별 1바퀴 거리 (미터)
    var lapDistance: Int {
        400 + (lane - 1) * 8
    }

    // 예상 총 거리 (km) - 질주+회복 각각 sprintDistance × 세트 수
    var estimatedDistance: Double {
        (Double(sprintDistance) * 2.0 * Double(totalSets)) / 1000.0
    }

    // 질주 목표 페이스 (분/km) — Double 변환 (기존 코드 호환)
    var sprintPace: Double {
        Double(sprintPaceSeconds) / 60.0
    }

    // 회복 목표 페이스 (분/km) — Double 변환 (기존 코드 호환)
    var recoveryPace: Double {
        Double(recoveryPaceSeconds) / 60.0
    }

    // 페이스 초를 "분'초\"" 문자열로 변환
    static func paceString(from totalSeconds: Int) -> String {
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%d'%02d\"", minutes, seconds)
    }

    // 기본 설정
    static var defaultConfig: IntervalConfig {
        IntervalConfig(
            totalSets: 7,
            sprintPaceSeconds: 270,   // 4'30"
            recoveryPaceSeconds: 360, // 6'00"
            lane: 1,
            sprintDistance: 400,
            paceAlertThreshold: 5
        )
    }
}
