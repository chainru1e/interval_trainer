//
//  IntervalSetupView.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/24/25.
//

import SwiftUI

struct IntervalSetupView: View {
    let isTrack: Bool
    
    @State private var sets: Int = 7
    @State private var sprintPace: Double = 4.5  // 분/km
    @State private var recoveryPace: Double = 6.0
    
    @State private var navigateToWorkout = false
    
    var config: IntervalConfig {
        IntervalConfig(
            totalSets: sets,
            sprintPace: sprintPace,
            recoveryPace: recoveryPace,
            isTrack: isTrack
        )
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 제목
                Text(isTrack ? "트랙 인터벌" : "야외 인터벌")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.orange)
                
                Divider()
                
                // 설정 섹션
                VStack(spacing: 16) {
                    // 세트 수
                    VStack(spacing: 8) {
                        HStack {
                            Text("세트 수")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.secondary)
                            Spacer()
                        }
                        
                        HStack {
                            Button {
                                if sets > 1 { sets -= 1 }
                                HapticHelper.click()
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.orange)
                            }
                            
                            Text("\(sets)회")
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundColor(.orange)
                                .frame(width: 80)
                            
                            Button {
                                if sets < 20 { sets += 1 }
                                HapticHelper.click()
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.orange)
                            }
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.gray.opacity(0.15))
                    )
                    
                    Divider()
                    
                    // 질주 페이스
                    PacePickerRow(
                        title: "질주 목표 페이스",
                        pace: $sprintPace,
                        color: .red
                    )
                    
                    // 회복 페이스
                    PacePickerRow(
                        title: "회복 목표 페이스",
                        pace: $recoveryPace,
                        color: .blue
                    )
                    
                    Divider()
                    
                    // 계산된 정보
                    VStack(spacing: 12) {
                        InfoRow(
                            title: "랩 거리",
                            value: isTrack ? "400m" : "1km",
                            color: .white
                        )
                        
                        InfoRow(
                            title: "예상 총 거리",
                            value: String(format: "%.2f km", config.estimatedDistance),
                            color: .white,
                            isLarge: true
                        )
                        
                        Text("랩 버튼으로 질주/회복 전환")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
                
                // 시작 버튼
                NavigationLink(
                    destination: IntervalRunningView(config: config, isTrack: isTrack),
                    isActive: $navigateToWorkout
                ) {
                    EmptyView()
                }
                
                Button {
                    HapticHelper.start()
                    navigateToWorkout = true
                } label: {
                    Text("시작하기")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 25)
                                .fill(Color.orange)
                        )
                }
                .buttonStyle(.plain)
            }
            .padding()
        }
        .navigationTitle("인터벌 설정")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Pace Picker Row
struct PacePickerRow: View {
    let title: String
    @Binding var pace: Double
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
                Spacer()
            }
            
            HStack {
                Button {
                    if pace > 3.0 { pace -= 0.25 }
                    HapticHelper.click()
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .font(.title3)
                        .foregroundColor(color)
                }
                
                Text(pace.toPaceString())
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(color)
                    .frame(width: 100)
                
                Button {
                    if pace < 10.0 { pace += 0.25 }
                    HapticHelper.click()
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundColor(color)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.gray.opacity(0.15))
        )
    }
}

// MARK: - Info Row
struct InfoRow: View {
    let title: String
    let value: String
    let color: Color
    var isLarge: Bool = false
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: isLarge ? 16 : 14, weight: .medium))
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: isLarge ? 22 : 18, weight: .bold, design: .rounded))
                .foregroundColor(color)
        }
    }
}

#Preview {
    NavigationStack {
        IntervalSetupView(isTrack: true)
    }
}
