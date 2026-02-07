//
//  IntervalSetupView.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/24/25.
//

import SwiftUI

struct IntervalSetupView: View {
    @State private var sets: Int = 7
    @State private var sprintPaceSeconds: Int = 270    // 4'30"
    @State private var recoveryPaceSeconds: Int = 360  // 6'00"
    @State private var lane: Int = 1
    @State private var sprintDistance: Int = 400
    @State private var paceAlertThreshold: Int = 5

    var config: IntervalConfig {
        IntervalConfig(
            totalSets: sets,
            sprintPaceSeconds: sprintPaceSeconds,
            recoveryPaceSeconds: recoveryPaceSeconds,
            lane: lane,
            sprintDistance: sprintDistance,
            paceAlertThreshold: paceAlertThreshold
        )
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 제목
                Text("인터벌")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.orange)

                Divider()

                VStack(spacing: 16) {
                    // 세트 수
                    SetupStepperRow(
                        title: "세트 수",
                        value: $sets,
                        range: 1...20,
                        displayText: "\(sets)회",
                        color: .orange
                    )

                    Divider()

                    // 질주 거리 (탭 → 별도 화면)
                    NavigationLink(destination: DistancePickerView(distance: $sprintDistance)) {
                        SetupDisplayRow(
                            title: "질주 거리",
                            value: "\(sprintDistance)m",
                            color: .orange
                        )
                    }
                    .buttonStyle(.plain)

                    Divider()

                    // 질주 페이스 (탭 → 별도 화면)
                    NavigationLink(destination: PacePickerView(
                        title: "질주 목표 페이스",
                        totalSeconds: $sprintPaceSeconds,
                        color: .red
                    )) {
                        SetupDisplayRow(
                            title: "질주 목표 페이스",
                            value: IntervalConfig.paceString(from: sprintPaceSeconds),
                            color: .red
                        )
                    }
                    .buttonStyle(.plain)

                    // 회복 페이스 (탭 → 별도 화면)
                    NavigationLink(destination: PacePickerView(
                        title: "회복 목표 페이스",
                        totalSeconds: $recoveryPaceSeconds,
                        color: .blue
                    )) {
                        SetupDisplayRow(
                            title: "회복 목표 페이스",
                            value: IntervalConfig.paceString(from: recoveryPaceSeconds),
                            color: .blue
                        )
                    }
                    .buttonStyle(.plain)

                    Divider()

                    // 페이스 알람 오차
                    SetupStepperRow(
                        title: "페이스 알람 오차",
                        value: $paceAlertThreshold,
                        range: 1...30,
                        displayText: "±\(paceAlertThreshold)초",
                        color: .yellow
                    )

                    Divider()

                    // 레인 선택
                    SetupStepperRow(
                        title: "트랙 레인",
                        value: $lane,
                        range: 1...8,
                        displayText: "\(lane) 레인",
                        color: .purple
                    )

                    Divider()

                    // 계산된 정보
                    VStack(spacing: 12) {
                        InfoRow(
                            title: "랩 거리",
                            value: "\(config.lapDistance)m",
                            color: .white
                        )

                        InfoRow(
                            title: "예상 총 거리",
                            value: String(format: "%.2f km", config.estimatedDistance),
                            color: .white,
                            isLarge: true
                        )

                        Text("목표 페이스에서 ±\(paceAlertThreshold)초 벗어나면 알람")
                            .font(.system(size: 11))
                            .foregroundColor(.yellow)
                            .multilineTextAlignment(.center)
                    }
                }

                // 시작 버튼
                NavigationLink(destination: IntervalRunningView(config: config)) {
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
                .simultaneousGesture(TapGesture().onEnded {
                    HapticHelper.start()
                })
            }
            .padding()
        }
        .navigationTitle("인터벌 설정")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - 값 표시 행 (탭하면 다음 화면으로 이동)
struct SetupDisplayRow: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.secondary)

            Spacer()

            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(color)

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.secondary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.gray.opacity(0.15))
        )
    }
}

// MARK: - 페이스 Picker 전용 화면 (분 + 초, Digital Crown으로 선택)
struct PacePickerView: View {
    let title: String
    @Binding var totalSeconds: Int
    let color: Color
    @Environment(\.dismiss) private var dismiss

    @State private var selectedMinutes: Int = 4
    @State private var selectedSeconds: Int = 30

    var body: some View {
        VStack(spacing: 12) {
            Text(title)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(color)

            // 현재 선택 값 표시
            Text(IntervalConfig.paceString(from: selectedMinutes * 60 + selectedSeconds))
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(color)

            HStack(spacing: 4) {
                // 분 Picker
                Picker("분", selection: $selectedMinutes) {
                    ForEach(2...10, id: \.self) { m in
                        Text("\(m)분").tag(m)
                    }
                }
                .frame(maxWidth: .infinity)

                Text(":")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(color)

                // 초 Picker
                Picker("초", selection: $selectedSeconds) {
                    ForEach(0...59, id: \.self) { s in
                        Text(String(format: "%02d초", s)).tag(s)
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .frame(height: 80)

            Button {
                totalSeconds = selectedMinutes * 60 + selectedSeconds
                HapticHelper.click()
                dismiss()
            } label: {
                Text("확인")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(color)
                    )
            }
            .buttonStyle(.plain)
        }
        .padding()
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            selectedMinutes = totalSeconds / 60
            selectedSeconds = totalSeconds % 60
        }
    }
}

// MARK: - 질주 거리 Picker 전용 화면
struct DistancePickerView: View {
    @Binding var distance: Int
    @Environment(\.dismiss) private var dismiss

    private let options = [200, 300, 400, 600, 800, 1000]
    @State private var selected: Int = 400

    var body: some View {
        VStack(spacing: 12) {
            Text("질주 거리")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.orange)

            Text("\(selected)m")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(.orange)

            Picker("거리", selection: $selected) {
                ForEach(options, id: \.self) { dist in
                    Text("\(dist)m").tag(dist)
                }
            }
            .frame(height: 80)

            Button {
                distance = selected
                HapticHelper.click()
                dismiss()
            } label: {
                Text("확인")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.orange)
                    )
            }
            .buttonStyle(.plain)
        }
        .padding()
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            selected = distance
        }
    }
}

// MARK: - Stepper Row (재사용)
struct SetupStepperRow: View {
    let title: String
    @Binding var value: Int
    let range: ClosedRange<Int>
    let displayText: String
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
                    if value > range.lowerBound { value -= 1 }
                    HapticHelper.click()
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .font(.title2)
                        .foregroundColor(color)
                }

                Text(displayText)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(color)
                    .frame(width: 100)
                    .minimumScaleFactor(0.6)

                Button {
                    if value < range.upperBound { value += 1 }
                    HapticHelper.click()
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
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
        IntervalSetupView()
    }
}
