import SwiftUI

struct AnalysisCardView: View {
    let title: String
    let value: String?
    let unit: String
    let grade: String?
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundColor(color)

                Text(title)
                    .font(Theme.Fonts.caption(12))
                    .foregroundColor(Theme.Colors.textSecondary)
            }

            if let value = value {
                HStack(alignment: .lastTextBaseline, spacing: 4) {
                    Text(value)
                        .font(Theme.Fonts.metricLarge(28))
                        .foregroundColor(Theme.Colors.textPrimary)

                    Text(unit)
                        .font(Theme.Fonts.caption(11))
                        .foregroundColor(Theme.Colors.textTertiary)
                }
            } else {
                Text("—")
                    .font(Theme.Fonts.metricLarge(28))
                    .foregroundColor(Theme.Colors.textTertiary)
            }

            if let grade = grade {
                Text(grade)
                    .font(Theme.Fonts.caption(11))
                    .foregroundColor(color)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(
                        Capsule()
                            .fill(color.opacity(0.15))
                    )
            } else {
                Text("분석 대기중")
                    .font(Theme.Fonts.caption(11))
                    .foregroundColor(Theme.Colors.textTertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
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
