//
//  MetricView.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/24/25.
//


import SwiftUI

struct MetricView: View {
    let title: String
    let value: String
    let unit: String
    let color: Color

    init(
        title: String,
        value: String,
        unit: String = "",
        color: Color = WatchTheme.Colors.textPrimary
    ) {
        self.title = title
        self.value = value
        self.unit = unit
        self.color = color
    }

    var body: some View {
        VStack(spacing: WatchTheme.Layout.spacingS) {
            // 제목
            Text(title)
                .font(WatchTheme.Fonts.caption())
                .foregroundColor(WatchTheme.Colors.textSecondary)
                .textCase(.uppercase)

            // 값 + 단위
            HStack(alignment: .firstTextBaseline, spacing: WatchTheme.Layout.spacingS) {
                Text(value)
                    .font(WatchTheme.Fonts.metricLarge())
                    .foregroundColor(color)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                    .shadow(color: color.opacity(0.3), radius: 4)

                if !unit.isEmpty {
                    Text(unit)
                        .font(WatchTheme.Fonts.body())
                        .foregroundColor(WatchTheme.Colors.textSecondary)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: WatchTheme.Layout.spacingXXL) {
        MetricView(title: "거리", value: "5.23", unit: "km", color: WatchTheme.Colors.neonCyan)
        MetricView(title: "페이스", value: "5'23\"", color: WatchTheme.Colors.neonGreen)
        MetricView(title: "심박수", value: "145", unit: "bpm", color: WatchTheme.Colors.neonRed)
    }
    .padding()
    .background(WatchTheme.Colors.background)
}
