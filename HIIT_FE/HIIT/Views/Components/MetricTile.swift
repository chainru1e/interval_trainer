import SwiftUI

struct MetricTile: View {
    let icon: String
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundColor(color)

                Text(title)
                    .font(Theme.Fonts.caption(12))
                    .foregroundColor(Theme.Colors.textSecondary)
            }

            Text(value)
                .font(Theme.Fonts.metric(24))
                .foregroundColor(Theme.Colors.textPrimary)
                .shadow(color: color.opacity(0.4), radius: 8)
        }
        .padding(16)
        .frame(width: 150, alignment: .leading)
        .glassBackground()
        .neonBorder(color, cornerRadius: Theme.Radius.large)
    }
}
