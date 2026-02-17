import SwiftUI

struct MetricTile: View {
    let icon: String
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Layout.scaled(10)) {
            HStack(spacing: Theme.Layout.spacingIconText) {
                Image(systemName: icon)
                    .font(.system(size: Theme.FontSize.captionLarge))
                    .foregroundColor(color)

                Text(title)
                    .font(Theme.Fonts.caption(Theme.FontSize.caption))
                    .foregroundColor(Theme.Colors.textSecondary)
            }

            Text(value)
                .font(Theme.Fonts.metric(Theme.FontSize.title))
                .foregroundColor(Theme.Colors.textPrimary)
                .shadow(color: color.opacity(0.4), radius: 8)
        }
        .padding(Theme.Layout.spacingL)
        .frame(width: Theme.Layout.metricTileWidth, alignment: .leading)
        .glassBackground()
        .neonBorder(color, cornerRadius: Theme.Radius.large)
    }
}
