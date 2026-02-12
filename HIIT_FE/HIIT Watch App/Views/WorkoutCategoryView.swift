//
//  WorkoutCategoryView.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/25/25.
//

import SwiftUI

enum WorkoutCategory: String, CaseIterable {
    case running = "러닝"

    var icon: String {
        switch self {
        case .running: return "figure.run"
        }
    }

    var color: Color {
        switch self {
        case .running: return WatchTheme.Colors.neonCyan
        }
    }
}

struct WorkoutCategoryView: View {
    let category: WorkoutCategory
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            WatchTheme.Colors.background.ignoresSafeArea()

            List {
                // 러닝 세부 옵션
                NavigationLink(destination: BasicRunningView()) {
                    OptionRow(title: "야외 러닝", icon: "map", color: WatchTheme.Colors.neonGreen)
                }
                .listRowBackground(WatchTheme.Colors.cardBackground)

                NavigationLink(destination: TrackRunningView()) {
                    OptionRow(title: "트랙 러닝", icon: "oval", color: WatchTheme.Colors.neonPurple)
                }
                .listRowBackground(WatchTheme.Colors.cardBackground)

                NavigationLink(destination: BasicRunningView(isTreadmill: true)) {
                    OptionRow(title: "트레드밀", icon: "figure.run.treadmill", color: WatchTheme.Colors.neonCyan)
                }
                .listRowBackground(WatchTheme.Colors.cardBackground)
            }
        }
        .navigationTitle("러닝")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct OptionRow: View {
    let title: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 40, height: 40)

                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(color)
                    .shadow(color: color.opacity(0.4), radius: 3)
            }

            Text(title)
                .font(WatchTheme.Fonts.subtitle())
                .foregroundColor(WatchTheme.Colors.textPrimary)

            Spacer()
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack {
        WorkoutCategoryView(category: .running)
    }
}
