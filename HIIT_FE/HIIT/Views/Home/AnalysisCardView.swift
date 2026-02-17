import SwiftUI

struct AnalysisCardView: View {
    let title: String
    let value: String?
    let unit: String
    let grade: String?
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Layout.scaled(10)) {
            HStack(spacing: Theme.Layout.spacingS) {
                Image(systemName: icon)
                    .font(.system(size: Theme.FontSize.captionLarge))
                    .foregroundColor(color)

                Text(title)
                    .font(Theme.Fonts.caption(Theme.FontSize.caption))
                    .foregroundColor(Theme.Colors.textSecondary)
            }

            if let value = value {
                HStack(alignment: .lastTextBaseline, spacing: Theme.Layout.spacingXS) {
                    Text(value)
                        .font(Theme.Fonts.metric(Theme.FontSize.titleLarge))
                        .foregroundColor(Theme.Colors.textPrimary)

                    Text(unit)
                        .font(Theme.Fonts.caption(Theme.FontSize.unitLabel))
                        .foregroundColor(Theme.Colors.textTertiary)
                }
            } else {
                Text("—")
                    .font(Theme.Fonts.metric(Theme.FontSize.titleLarge))
                    .foregroundColor(Theme.Colors.textTertiary)
            }

            if let grade = grade {
                Text(grade)
                    .font(Theme.Fonts.caption(Theme.FontSize.unitLabel))
                    .foregroundColor(color)
                    .padding(.horizontal, Theme.Layout.spacingS)
                    .padding(.vertical, Theme.Layout.scaled(3))
                    .background(
                        Capsule()
                            .fill(color.opacity(0.15))
                    )
            } else {
                Text("분석 대기중")
                    .font(Theme.Fonts.caption(Theme.FontSize.unitLabel))
                    .foregroundColor(Theme.Colors.textTertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Layout.spacingL)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.large)
                .fill(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Radius.large)
                        .stroke(color.opacity(0.2), lineWidth: 1)
                )
        )
    }
}
