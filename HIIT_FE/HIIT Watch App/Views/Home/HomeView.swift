//
//  HomeView.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/24/25.
//

import SwiftUI

struct HomeView: View {
    @ObservedObject private var settings = AppSettings.shared

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                let buttonH = h * 0.20
                let iconSize = buttonH * 0.55
                let titleFontSize = min(w * 0.18, 32.0)
                let subFontSize = min(w * 0.06, 11.0)
                let btnFontSize = min(w * 0.10, 16.0)

                ZStack {
                    WatchTheme.Colors.background.ignoresSafeArea()

                    ScrollView {
                        VStack(spacing: h * 0.03) {
                            // 앱 제목
                            VStack(spacing: 2) {
                                Text("HIIT")
                                    .font(.system(size: titleFontSize, weight: .bold, design: .rounded))
                                    .foregroundColor(WatchTheme.Colors.neonOrange)
                                    .shadow(color: WatchTheme.Colors.neonOrange.opacity(0.4), radius: 8)

                                Text("러닝 트레이너")
                                    .font(.system(size: subFontSize, weight: .medium))
                                    .foregroundColor(WatchTheme.Colors.textSecondary)
                            }
                            .padding(.top, h * 0.02)

                            // 인터벌 버튼 (메인)
                            NavigationLink(destination: IntervalSetupView()) {
                                HomeCategoryRow(
                                    title: "인터벌",
                                    icon: "bolt.fill",
                                    color: WatchTheme.Colors.neonOrange,
                                    iconSize: iconSize,
                                    fontSize: btnFontSize,
                                    height: buttonH,
                                    highlighted: true
                                )
                            }
                            .buttonStyle(.plain)

                            // 러닝 버튼
                            NavigationLink(destination: WorkoutCategoryView(category: .running)) {
                                HomeCategoryRow(
                                    title: "러닝",
                                    icon: "figure.run",
                                    color: WatchTheme.Colors.neonCyan,
                                    iconSize: iconSize,
                                    fontSize: btnFontSize,
                                    height: buttonH,
                                    highlighted: false
                                )
                            }
                            .buttonStyle(.plain)

                            // 구분선
                            Divider()
                                .background(WatchTheme.Colors.surfaceLight)
                                .padding(.vertical, 4)

                            // 자동 랩 설정
                            AutoLapSettingRow(
                                settings: settings,
                                fontSize: btnFontSize * 0.85,
                                height: buttonH * 0.9
                            )

                            Spacer(minLength: h * 0.05)
                        }
                        .padding(.horizontal, w * 0.06)
                    }
                }
            }
        }
    }
}

// MARK: - 자동 랩 설정 행
struct AutoLapSettingRow: View {
    @ObservedObject var settings: AppSettings
    let fontSize: CGFloat
    let height: CGFloat

    private var autoLapBinding: Binding<Bool> {
        Binding(
            get: { settings.autoLapEnabled },
            set: { settings.saveAutoLapEnabled($0) }
        )
    }

    var body: some View {
        VStack(spacing: 8) {
            // 자동 랩 On/Off
            HStack {
                Image(systemName: "flag.checkered")
                    .font(.system(size: fontSize * 1.2))
                    .foregroundColor(WatchTheme.Colors.neonPurple)

                Text("자동 랩")
                    .font(.system(size: fontSize, weight: .semibold))
                    .foregroundColor(WatchTheme.Colors.textPrimary)

                Spacer()

                Toggle("", isOn: autoLapBinding)
                    .labelsHidden()
                    .tint(WatchTheme.Colors.neonPurple)
            }
            .padding(.horizontal, 12)
            .frame(height: height * 0.6)
            .watchGlass()

            // 자동 랩 거리 선택 (활성화 시에만)
            if settings.autoLapEnabled {
                NavigationLink(destination: AutoLapDistancePickerView(settings: settings)) {
                    HStack {
                        Text("자동 랩 거리")
                            .font(.system(size: fontSize * 0.9))
                            .foregroundColor(WatchTheme.Colors.textSecondary)

                        Spacer()

                        Text(settings.autoLapDistanceString)
                            .font(.system(size: fontSize, weight: .bold, design: .rounded))
                            .foregroundColor(WatchTheme.Colors.neonPurple)

                        Image(systemName: "chevron.right")
                            .font(.system(size: fontSize * 0.6))
                            .foregroundColor(WatchTheme.Colors.textTertiary)
                    }
                    .padding(.horizontal, 12)
                    .frame(height: height * 0.55)
                    .background(
                        RoundedRectangle(cornerRadius: WatchTheme.Radius.medium)
                            .fill(WatchTheme.Colors.cardBackground.opacity(0.5))
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - 자동 랩 거리 선택 화면
struct AutoLapDistancePickerView: View {
    @ObservedObject var settings: AppSettings
    @Environment(\.dismiss) private var dismiss
    @State private var selected: Int = 1000

    var body: some View {
        ZStack {
            WatchTheme.Colors.background.ignoresSafeArea()

            VStack(spacing: 12) {
                Text("자동 랩 거리")
                    .font(WatchTheme.Fonts.subtitle())
                    .foregroundColor(WatchTheme.Colors.neonPurple)

                Text(distanceString(selected))
                    .font(WatchTheme.Fonts.metricLarge())
                    .foregroundColor(WatchTheme.Colors.neonPurple)
                    .shadow(color: WatchTheme.Colors.neonPurple.opacity(0.3), radius: 6)

                Picker("거리", selection: $selected) {
                    ForEach(AppSettings.lapDistanceOptions, id: \.self) { dist in
                        Text(distanceString(dist)).tag(dist)
                    }
                }
                .frame(height: 80)

                Button {
                    settings.saveAutoLapDistance(selected)
                    HapticHelper.click()
                    dismiss()
                } label: {
                    Text("확인")
                        .font(WatchTheme.Fonts.subtitle())
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(WatchTheme.Colors.neonPurple)
                        )
                }
                .buttonStyle(.plain)
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            selected = settings.autoLapDistance
        }
    }

    private func distanceString(_ meters: Int) -> String {
        if meters >= 1000 {
            return String(format: "%.1fkm", Double(meters) / 1000.0)
        } else {
            return "\(meters)m"
        }
    }
}

// MARK: - 홈 카테고리 행
struct HomeCategoryRow: View {
    let title: String
    let icon: String
    let color: Color
    let iconSize: CGFloat
    let fontSize: CGFloat
    let height: CGFloat
    let highlighted: Bool

    var body: some View {
        HStack(spacing: iconSize * 0.3) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: iconSize, height: iconSize)

                Image(systemName: icon)
                    .font(.system(size: iconSize * 0.45, weight: .bold))
                    .foregroundColor(color)
                    .shadow(color: color.opacity(0.5), radius: 4)
            }

            Text(title)
                .font(.system(size: fontSize, weight: .bold))
                .foregroundColor(WatchTheme.Colors.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: fontSize * 0.6, weight: .semibold))
                .foregroundColor(WatchTheme.Colors.textTertiary)
        }
        .padding(.horizontal, height * 0.2)
        .frame(height: height)
        .background(
            RoundedRectangle(cornerRadius: height * 0.28)
                .fill(highlighted ? color.opacity(0.08) : WatchTheme.Colors.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: height * 0.28)
                        .stroke(highlighted ? color.opacity(0.3) : Color.white.opacity(0.06), lineWidth: 0.5)
                )
        )
        .shadow(color: highlighted ? color.opacity(0.15) : .clear, radius: 6)
    }
}

#Preview {
    HomeView()
}
