import SwiftUI

struct iPhoneGarminDataCell: View {
    let label: String
    let value: String
    let fontSize: CGFloat
    let labelSize: CGFloat

    var body: some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.system(size: labelSize, weight: .medium))
                .foregroundColor(Theme.Colors.textTertiary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(value)
                .font(.system(size: fontSize, weight: .bold, design: .rounded))
                .foregroundColor(Theme.Colors.textPrimary)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
