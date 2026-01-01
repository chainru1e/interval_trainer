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
    @State private var selectedSection: SetupSection = .sets
    @FocusState private var isFocused: SetupSection?

    enum SetupSection: Hashable {
        case sets, sprintPace, recoveryPace
    }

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
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.orange)
                    .accessibilityAddTraits(.isHeader)

                Divider()

                // 설정 섹션
                VStack(spacing: 18) {
                    // 세트 수 - Digital Crown 지원
                    VStack(spacing: 10) {
                        HStack {
                            Text("세트 수")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.secondary)
                            Spacer()
                            Text("디지털 크라운 사용 가능")
                                .font(.system(size: 9))
                                .foregroundColor(.orange.opacity(0.7))
                        }

                        HStack(spacing: 16) {
                            Button {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    if sets > 1 { sets -= 1 }
                                }
                                HapticHelper.click()
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .font(.system(size: 28))
                                    .foregroundColor(.orange)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("세트 수 감소")
                            .frame(width: 44, height: 44)

                            Text("\(sets)")
                                .font(.system(size: 36, weight: .bold, design: .rounded))
                                .foregroundColor(.orange)
                                .frame(width: 70)
                                .contentTransition(.numericText())
                                .animation(.spring(response: 0.3, dampingFraction: 0.8), value: sets)
                                .focusable(true) { newState in
                                    isFocused = newState ? .sets : nil
                                }
                                .digitalCrownRotation(
                                    $sets,
                                    from: 1,
                                    through: 20,
                                    by: 1,
                                    sensitivity: .low,
                                    isContinuous: false,
                                    isHapticFeedbackEnabled: true
                                )
                                .accessibilityValue("\(sets)회")
                                .accessibilityLabel("세트 수")

                            Text("회")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.secondary)

                            Button {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    if sets < 20 { sets += 1 }
                                }
                                HapticHelper.click()
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 28))
                                    .foregroundColor(.orange)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("세트 수 증가")
                            .frame(width: 44, height: 44)
                        }
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color.gray.opacity(isFocused == .sets ? 0.25 : 0.15))
                            .animation(.easeInOut(duration: 0.2), value: isFocused)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.orange.opacity(isFocused == .sets ? 0.6 : 0), lineWidth: 2)
                            .animation(.easeInOut(duration: 0.2), value: isFocused)
                    )

                    Divider()

                    // 질주 페이스 - 개선된 버전
                    EnhancedPacePickerRow(
                        title: "질주 목표 페이스",
                        pace: $sprintPace,
                        color: .red,
                        isFocused: isFocused == .sprintPace
                    )
                    .focusable(true) { newState in
                        isFocused = newState ? .sprintPace : nil
                    }
                    .digitalCrownRotation(
                        Binding(
                            get: { sprintPace * 4 },
                            set: { sprintPace = ($0 / 4).rounded() / 4 * 4 }
                        ),
                        from: 12,
                        through: 40,
                        by: 1,
                        sensitivity: .low,
                        isContinuous: false,
                        isHapticFeedbackEnabled: true
                    )

                    // 회복 페이스 - 개선된 버전
                    EnhancedPacePickerRow(
                        title: "회복 목표 페이스",
                        pace: $recoveryPace,
                        color: .blue,
                        isFocused: isFocused == .recoveryPace
                    )
                    .focusable(true) { newState in
                        isFocused = newState ? .recoveryPace : nil
                    }
                    .digitalCrownRotation(
                        Binding(
                            get: { recoveryPace * 4 },
                            set: { recoveryPace = ($0 / 4).rounded() / 4 * 4 }
                        ),
                        from: 12,
                        through: 40,
                        by: 1,
                        sensitivity: .low,
                        isContinuous: false,
                        isHapticFeedbackEnabled: true
                    )

                    Divider()

                    // 계산된 정보 - 개선된 시각적 피드백
                    VStack(spacing: 14) {
                        InfoRow(
                            title: "랩 거리",
                            value: isTrack ? "400m" : "1km",
                            icon: "figure.run.circle.fill",
                            color: .white
                        )

                        InfoRow(
                            title: "예상 총 거리",
                            value: String(format: "%.2f km", config.estimatedDistance),
                            icon: "map.fill",
                            color: .green,
                            isLarge: true
                        )
                        .contentTransition(.numericText())
                        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: config.estimatedDistance)

                        HStack(spacing: 4) {
                            Image(systemName: "info.circle.fill")
                                .font(.system(size: 10))
                                .foregroundColor(.orange)
                            Text("랩 버튼으로 질주/회복 전환")
                                .font(.system(size: 11))
                                .foregroundColor(.secondary)
                        }
                        .multilineTextAlignment(.center)
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.gray.opacity(0.1))
                    )
                }

                // 시작 버튼 - 더 크고 눈에 띄게
                NavigationLink(
                    destination: IntervalRunningView(config: config, isTrack: isTrack),
                    isActive: $navigateToWorkout
                ) {
                    EmptyView()
                }

                Button {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                        HapticHelper.start()
                        navigateToWorkout = true
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "play.fill")
                            .font(.system(size: 16, weight: .bold))
                        Text("시작하기")
                            .font(.system(size: 18, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 26)
                            .fill(
                                LinearGradient(
                                    colors: [Color.orange, Color.orange.opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: .orange.opacity(0.3), radius: 8, y: 4)
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("운동 시작하기")
                .padding(.top, 8)
            }
            .padding()
        }
        .navigationTitle("인터벌 설정")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Enhanced Pace Picker Row
struct EnhancedPacePickerRow: View {
    let title: String
    @Binding var pace: Double
    let color: Color
    var isFocused: Bool = false

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)
                Spacer()
                Text("디지털 크라운 사용 가능")
                    .font(.system(size: 9))
                    .foregroundColor(color.opacity(0.7))
            }

            HStack(spacing: 16) {
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        if pace > 3.0 { pace -= 0.25 }
                    }
                    HapticHelper.click()
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .font(.system(size: 26))
                        .foregroundColor(color)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(title) 감소")
                .frame(width: 44, height: 44)

                Text(pace.toPaceString())
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(color)
                    .frame(width: 100)
                    .contentTransition(.numericText())
                    .animation(.spring(response: 0.3, dampingFraction: 0.8), value: pace)
                    .accessibilityValue(pace.toPaceString())
                    .accessibilityLabel(title)

                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        if pace < 10.0 { pace += 0.25 }
                    }
                    HapticHelper.click()
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 26))
                        .foregroundColor(color)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(title) 증가")
                .frame(width: 44, height: 44)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.gray.opacity(isFocused ? 0.25 : 0.15))
                .animation(.easeInOut(duration: 0.2), value: isFocused)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(color.opacity(isFocused ? 0.6 : 0), lineWidth: 2)
                .animation(.easeInOut(duration: 0.2), value: isFocused)
        )
    }
}

// MARK: - Pace Picker Row (Legacy - keeping for compatibility)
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
    var icon: String? = nil
    let color: Color
    var isLarge: Bool = false

    var body: some View {
        HStack(spacing: 12) {
            if let icon = icon {
                Image(systemName: icon)
                    .font(.system(size: isLarge ? 18 : 16))
                    .foregroundColor(color.opacity(0.8))
                    .frame(width: 24)
            }

            Text(title)
                .font(.system(size: isLarge ? 16 : 14, weight: .semibold))
                .foregroundColor(.secondary)

            Spacer()

            Text(value)
                .font(.system(size: isLarge ? 24 : 18, weight: .bold, design: .rounded))
                .foregroundColor(color)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(value)")
    }
}

#Preview {
    NavigationStack {
        IntervalSetupView(isTrack: true)
    }
}
