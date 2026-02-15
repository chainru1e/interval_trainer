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
        HStack(spacing: 6) {
            Text("LAP \(lap.number)")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.white.opacity(0.9))

            Spacer()

            Text(distanceText)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(.white.opacity(0.85))

            Text(lap.averagePace.toPaceString())
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(.white)

            Text(lap.duration.toTimeString(includeHours: false))
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(.white.opacity(0.85))

            Button {
                onClose()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.6))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(accentColor)
    }
}
