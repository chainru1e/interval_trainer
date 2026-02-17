//
//  LapBannerView.swift
//  HIIT Watch App
//

import SwiftUI

struct LapBannerView: View {
    let lap: Lap
    let onClose: () -> Void
    var accentColor: Color = WatchTheme.Colors.neonPurple

    private var distanceText: String {
        if lap.distance >= 1000 {
            return String(format: "%.2fkm", lap.distance / 1000.0)
        } else {
            return String(format: "%.0fm", lap.distance)
        }
    }

    var body: some View {
        HStack(spacing: WatchTheme.Layout.scaled(6)) {
            Text("LAP \(lap.number)")
                .font(.system(size: WatchTheme.FontSize.bannerLap, weight: .bold))
                .foregroundColor(.white.opacity(0.9))

            Spacer()

            Text(distanceText)
                .font(.system(size: WatchTheme.FontSize.bannerMedium, weight: .semibold, design: .rounded))
                .foregroundColor(.white.opacity(0.85))

            Text(lap.averagePace.toPaceString())
                .font(.system(size: WatchTheme.FontSize.bannerLarge, weight: .bold, design: .rounded))
                .foregroundColor(.white)

            Text(lap.duration.toTimeString(includeHours: false))
                .font(.system(size: WatchTheme.FontSize.bannerMedium, weight: .semibold, design: .rounded))
                .foregroundColor(.white.opacity(0.85))

            Button {
                onClose()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: WatchTheme.FontSize.bannerClose))
                    .foregroundColor(.white.opacity(0.6))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, WatchTheme.Layout.paddingH)
        .padding(.vertical, WatchTheme.Layout.scaled(6))
        .background(accentColor)
    }
}
