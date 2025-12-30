//
//  HeartRateZoneBar.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/24/25.
//


import SwiftUI

struct HeartRateZoneBar: View {
    let currentHeartRate: Double
    
    // Zone 정의 (최대 심박수 기준 %)
    private let zones: [(name: String, range: ClosedRange<Double>, color: Color)] = [
        ("Z1", 50...60, .blue),
        ("Z2", 60...70, .green),
        ("Z3", 70...80, .yellow),
        ("Z4", 80...90, .orange),
        ("Z5", 90...100, .red)
    ]
    
    var body: some View {
        VStack(spacing: 4) {
            // Zone 막대
            HStack(spacing: 2) {
                ForEach(zones.indices, id: \.self) { index in
                    let zone = zones[index]
                    let isActive = isInZone(zone.range)
                    
                    Rectangle()
                        .fill(zone.color)
                        .frame(height: isActive ? 20 : 12)
                        .opacity(isActive ? 1.0 : 0.3)
                }
            }
            .animation(.easeInOut(duration: 0.3), value: currentHeartRate)
            
            // Zone 레이블
            HStack(spacing: 2) {
                ForEach(zones.indices, id: \.self) { index in
                    Text(zones[index].name)
                        .font(.system(size: 8, weight: .medium))
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }
    
    // 현재 심박수가 어느 Zone에 속하는지 확인
    private func isInZone(_ range: ClosedRange<Double>) -> Bool {
        // 최대 심박수 추정 (220 - 나이, 임시로 190 사용)
        let maxHR = 190.0
        let percentage = (currentHeartRate / maxHR) * 100
        return range.contains(percentage)
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: 20) {
        HeartRateZoneBar(currentHeartRate: 120)
        HeartRateZoneBar(currentHeartRate: 150)
        HeartRateZoneBar(currentHeartRate: 180)
    }
    .padding()
}
