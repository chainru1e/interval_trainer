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
        ZStack {
            WatchTheme.Colors.background.ignoresSafeArea()

            ScrollView {
                VStack(spacing: WatchTheme.Layout.spacingXXL) {
                    // 제목
                    Text("인터벌")
                        .font(WatchTheme.Fonts.title())
                        .foregroundColor(WatchTheme.Colors.neonOrange)
                        .shadow(color: WatchTheme.Colors.neonOrange.opacity(0.3), radius: 6)

                    Divider().background(WatchTheme.Colors.surfaceLight)

                    VStack(spacing: WatchTheme.Layout.spacingXL) {
                        // 세트 수
                        SetupStepperRow(
                            title: "세트 수",
                            value: $sets,
                            range: 1...20,
                            displayText: "\(sets)회",
                            color: WatchTheme.Colors.neonOrange
                        )

                        Divider().background(WatchTheme.Colors.surfaceLight)

                        // 질주 거리 (탭 → 별도 화면)
                        NavigationLink(destination: DistancePickerView(distance: $sprintDistance)) {
                            SetupDisplayRow(
                                title: "질주 거리",
                                value: "\(sprintDistance)m",
                                color: WatchTheme.Colors.neonOrange
                            )
                        }
                        .buttonStyle(.plain)

                        Divider().background(WatchTheme.Colors.surfaceLight)

                        // 질주 페이스 (탭 → 별도 화면)
                        NavigationLink(destination: PacePickerView(
                            title: "질주 목표 페이스",
                            totalSeconds: $sprintPaceSeconds,
                            color: WatchTheme.Colors.neonRed
                        )) {
                            SetupDisplayRow(
                                title: "질주 목표 페이스",
                                value: IntervalConfig.paceString(from: sprintPaceSeconds),
                                color: WatchTheme.Colors.neonRed
                            )
                        }
                        .buttonStyle(.plain)

                        // 회복 페이스 (탭 → 별도 화면)
                        NavigationLink(destination: PacePickerView(
                            title: "회복 목표 페이스",
                            totalSeconds: $recoveryPaceSeconds,
                            color: WatchTheme.Colors.neonCyan
                        )) {
                            SetupDisplayRow(
                                title: "회복 목표 페이스",
                                value: IntervalConfig.paceString(from: recoveryPaceSeconds),
                                color: WatchTheme.Colors.neonCyan
                            )
                        }
                        .buttonStyle(.plain)

                        Divider().background(WatchTheme.Colors.surfaceLight)

                        // 페이스 알람 오차
                        SetupStepperRow(
                            title: "페이스 알람 오차",
                            value: $paceAlertThreshold,
                            range: 1...30,
                            displayText: "±\(paceAlertThreshold)초",
                            color: WatchTheme.Colors.neonYellow
                        )

                        Divider().background(WatchTheme.Colors.surfaceLight)

                        // 레인 선택
                        SetupStepperRow(
                            title: "트랙 레인",
                            value: $lane,
                            range: 1...8,
                            displayText: "\(lane) 레인",
                            color: WatchTheme.Colors.neonPurple
                        )

                        // 화면 구성 (데이터 필드 커스텀)
                        NavigationLink(destination: DataFieldSettingsView()) {
                            SetupDisplayRow(
                                title: "화면 구성",
                                value: "\(AppSettings.shared.intervalDataFields.count)개",
                                color: WatchTheme.Colors.neonCyan
                            )
                        }
                        .buttonStyle(.plain)

                        Divider().background(WatchTheme.Colors.surfaceLight)

                        // 계산된 정보
                        VStack(spacing: WatchTheme.Layout.spacingL) {
                            InfoRow(
                                title: "랩 거리",
                                value: "\(config.lapDistance)m",
                                color: WatchTheme.Colors.textPrimary
                            )

                            InfoRow(
                                title: "예상 총 거리",
                                value: String(format: "%.2f km", config.estimatedDistance),
                                color: WatchTheme.Colors.textPrimary,
                                isLarge: true
                            )

                            Text("목표 페이스에서 ±\(paceAlertThreshold)초 벗어나면 알람")
                                .font(WatchTheme.Fonts.caption())
                                .foregroundColor(WatchTheme.Colors.neonYellow)
                                .multilineTextAlignment(.center)
                        }
                    }

                    // 시작 버튼
                    NavigationLink(destination: IntervalRunningView(config: config)) {
                        Text("시작하기")
                            .font(WatchTheme.Fonts.subtitle(WatchTheme.FontSize.summaryButton))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, WatchTheme.Layout.paddingV)
                            .background(
                                RoundedRectangle(cornerRadius: WatchTheme.Layout.cornerRadiusButton)
                                    .fill(WatchTheme.Colors.neonOrange)
                            )
                            .shadow(color: WatchTheme.Colors.neonOrange.opacity(0.3), radius: 6)
                    }
                    .buttonStyle(.plain)
                    .simultaneousGesture(TapGesture().onEnded {
                        HapticHelper.start()
                    })
                }
                .padding()
            }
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
                .font(WatchTheme.Fonts.body())
                .foregroundColor(WatchTheme.Colors.textSecondary)

            Spacer()

            Text(value)
                .font(WatchTheme.Fonts.title())
                .foregroundColor(color)
                .shadow(color: color.opacity(0.3), radius: 4)

            Image(systemName: "chevron.right")
                .font(.system(size: WatchTheme.FontSize.chevron, weight: .semibold))
                .foregroundColor(WatchTheme.Colors.textTertiary)
        }
        .padding()
        .watchGlass(cornerRadius: WatchTheme.Radius.medium)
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
        ZStack {
            WatchTheme.Colors.background.ignoresSafeArea()

            VStack(spacing: WatchTheme.Layout.spacingL) {
                Text(title)
                    .font(WatchTheme.Fonts.subtitle())
                    .foregroundColor(color)

                // 현재 선택 값 표시
                Text(IntervalConfig.paceString(from: selectedMinutes * 60 + selectedSeconds))
                    .font(WatchTheme.Fonts.metricLarge())
                    .foregroundColor(color)
                    .shadow(color: color.opacity(0.4), radius: 6)

                HStack(spacing: WatchTheme.Layout.spacingS) {
                    // 분 Picker
                    Picker("분", selection: $selectedMinutes) {
                        ForEach(2...10, id: \.self) { m in
                            Text("\(m)분").tag(m)
                        }
                    }
                    .frame(maxWidth: .infinity)

                    Text(":")
                        .font(.system(size: WatchTheme.FontSize.paceColon, weight: .bold))
                        .foregroundColor(color)

                    // 초 Picker
                    Picker("초", selection: $selectedSeconds) {
                        ForEach(0...59, id: \.self) { s in
                            Text(String(format: "%02d초", s)).tag(s)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .frame(height: WatchTheme.Layout.pickerHeight)

                Button {
                    totalSeconds = selectedMinutes * 60 + selectedSeconds
                    HapticHelper.click()
                    dismiss()
                } label: {
                    Text("확인")
                        .font(WatchTheme.Fonts.subtitle())
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, WatchTheme.Layout.paddingH)
                        .background(
                            RoundedRectangle(cornerRadius: WatchTheme.Layout.cornerRadiusLarge)
                                .fill(color)
                        )
                }
                .buttonStyle(.plain)
            }
            .padding()
        }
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
        ZStack {
            WatchTheme.Colors.background.ignoresSafeArea()

            VStack(spacing: WatchTheme.Layout.spacingL) {
                Text("질주 거리")
                    .font(WatchTheme.Fonts.subtitle())
                    .foregroundColor(WatchTheme.Colors.neonOrange)

                Text("\(selected)m")
                    .font(WatchTheme.Fonts.metricLarge())
                    .foregroundColor(WatchTheme.Colors.neonOrange)
                    .shadow(color: WatchTheme.Colors.neonOrange.opacity(0.3), radius: 6)

                Picker("거리", selection: $selected) {
                    ForEach(options, id: \.self) { dist in
                        Text("\(dist)m").tag(dist)
                    }
                }
                .frame(height: WatchTheme.Layout.pickerHeight)

                Button {
                    distance = selected
                    HapticHelper.click()
                    dismiss()
                } label: {
                    Text("확인")
                        .font(WatchTheme.Fonts.subtitle())
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, WatchTheme.Layout.paddingH)
                        .background(
                            RoundedRectangle(cornerRadius: WatchTheme.Layout.cornerRadiusLarge)
                                .fill(WatchTheme.Colors.neonOrange)
                        )
                }
                .buttonStyle(.plain)
            }
            .padding()
        }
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
        VStack(spacing: WatchTheme.Layout.spacingM) {
            HStack {
                Text(title)
                    .font(WatchTheme.Fonts.body())
                    .foregroundColor(WatchTheme.Colors.textSecondary)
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
                    .font(WatchTheme.Fonts.metric())
                    .foregroundColor(color)
                    .frame(width: WatchTheme.Layout.stepperValueWidth)
                    .minimumScaleFactor(0.6)
                    .shadow(color: color.opacity(0.3), radius: 4)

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
        .watchGlass(cornerRadius: WatchTheme.Radius.medium)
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
                .font(.system(size: isLarge ? WatchTheme.FontSize.infoLarge : WatchTheme.FontSize.infoSmall, weight: .medium))
                .foregroundColor(WatchTheme.Colors.textSecondary)

            Spacer()

            Text(value)
                .font(.system(size: isLarge ? WatchTheme.FontSize.infoValueLarge : WatchTheme.FontSize.infoValueSmall, weight: .bold, design: .rounded))
                .foregroundColor(color)
        }
    }
}

#Preview {
    NavigationStack {
        IntervalSetupView()
    }
}
