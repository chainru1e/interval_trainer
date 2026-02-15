//
//  GarminDataCell.swift
//  HIIT Watch App
//

import SwiftUI

struct GarminDataCell: View {
    let label: String
    let value: String
    let fontSize: CGFloat
    let labelSize: CGFloat

    var body: some View {
        VStack(spacing: 1) {
            Text(label)
                .font(.system(size: labelSize, weight: .medium))
                .foregroundColor(WatchTheme.Colors.textTertiary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(value)
                .font(.system(size: fontSize, weight: .bold, design: .rounded))
                .foregroundColor(WatchTheme.Colors.textPrimary)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
