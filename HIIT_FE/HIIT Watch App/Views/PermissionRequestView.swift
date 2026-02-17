//
//  PermissionRequestView.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/28/25.
//


import SwiftUI

struct PermissionRequestView: View {
    @Binding var isPresented: Bool
    @StateObject private var healthKitManager = HealthKitManager.shared
    @State private var isRequesting = false

    var body: some View {
        ZStack {
            WatchTheme.Colors.background.ignoresSafeArea()

            ScrollView {
                VStack(spacing: WatchTheme.Layout.spacingXXL) {
                    Spacer()

                    // 아이콘
                    Image(systemName: "heart.circle.fill")
                        .font(.system(size: WatchTheme.FontSize.permissionIcon))
                        .foregroundColor(WatchTheme.Colors.neonRed)
                        .shadow(color: WatchTheme.Colors.neonRed.opacity(0.4), radius: 8)

                    // 제목
                    Text("권한 요청")
                        .font(WatchTheme.Fonts.title())
                        .foregroundColor(WatchTheme.Colors.textPrimary)

                    // 설명
                    VStack(spacing: WatchTheme.Layout.spacingL) {
                        PermissionRow(
                            icon: "heart.fill",
                            title: "심박수",
                            description: "운동 강도 측정",
                            color: WatchTheme.Colors.neonRed
                        )

                        PermissionRow(
                            icon: "location.fill",
                            title: "위치",
                            description: "거리 및 페이스 추적",
                            color: WatchTheme.Colors.neonCyan
                        )

                        PermissionRow(
                            icon: "figure.run",
                            title: "운동 데이터",
                            description: "HealthKit 기록 저장",
                            color: WatchTheme.Colors.neonGreen
                        )
                    }

                    Spacer()

                    // 허용 버튼
                    Button {
                        requestPermissions()
                    } label: {
                        if isRequesting {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, WatchTheme.Layout.paddingV)
                        } else {
                            Text("허용")
                                .font(WatchTheme.Fonts.subtitle(WatchTheme.FontSize.controlIcon))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, WatchTheme.Layout.paddingV)
                        }
                    }
                    .background(
                        RoundedRectangle(cornerRadius: WatchTheme.Layout.cornerRadiusButton)
                            .fill(
                                LinearGradient(
                                    colors: [WatchTheme.Colors.neonOrange, WatchTheme.Colors.neonOrange.opacity(0.7)],
                                    startPoint: .leading, endPoint: .trailing
                                )
                            )
                    )
                    .disabled(isRequesting)
                    .buttonStyle(.plain)

                    // 나중에 하기 버튼
                    Button {
                        isPresented = false
                    } label: {
                        Text("나중에")
                            .font(WatchTheme.Fonts.body())
                            .foregroundColor(WatchTheme.Colors.textTertiary)
                    }
                    .buttonStyle(.plain)
                    .padding(.bottom, WatchTheme.Layout.paddingH)
                }
                .padding()
            }
        }
    }

    private func requestPermissions() {
        isRequesting = true

        healthKitManager.requestAuthorization { success, error in
            DispatchQueue.main.async {
                isRequesting = false

                if success || healthKitManager.isAuthorized {
                    HapticHelper.success()
                    isPresented = false
                } else {
                    HapticHelper.failure()
                }
            }
        }
    }
}

// MARK: - Permission Row
struct PermissionRow: View {
    let icon: String
    let title: String
    let description: String
    let color: Color

    var body: some View {
        HStack(spacing: WatchTheme.Layout.spacingL) {
            Image(systemName: icon)
                .font(.system(size: WatchTheme.FontSize.permissionRowIcon))
                .foregroundColor(color)
                .shadow(color: color.opacity(0.4), radius: 3)
                .frame(width: WatchTheme.Layout.iconFrameSmall)

            VStack(alignment: .leading, spacing: WatchTheme.Layout.scaled(2)) {
                Text(title)
                    .font(WatchTheme.Fonts.subtitle())
                    .foregroundColor(WatchTheme.Colors.textPrimary)

                Text(description)
                    .font(WatchTheme.Fonts.caption())
                    .foregroundColor(WatchTheme.Colors.textSecondary)
            }

            Spacer()
        }
        .padding()
        .watchGlass(cornerRadius: WatchTheme.Radius.medium)
    }
}

#Preview {
    PermissionRequestView(isPresented: .constant(true))
}
