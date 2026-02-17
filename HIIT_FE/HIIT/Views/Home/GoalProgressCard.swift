import SwiftUI

struct GoalProgressCard: View {
    let goal: GoalRecord
    @State private var animateProgress = false

    var body: some View {
        VStack(spacing: Theme.Layout.spacingCardInner) {
            // Ring
            ZStack {
                Circle()
                    .stroke(Theme.Colors.surfaceLight, lineWidth: Theme.Layout.goalRingWidth)
                    .frame(width: Theme.Layout.goalRingSize, height: Theme.Layout.goalRingSize)

                Circle()
                    .trim(from: 0, to: animateProgress ? goal.progress : 0)
                    .stroke(
                        accentGradient,
                        style: StrokeStyle(lineWidth: Theme.Layout.goalRingWidth, lineCap: .round)
                    )
                    .frame(width: Theme.Layout.goalRingSize, height: Theme.Layout.goalRingSize)
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 0) {
                    Text("\(goal.progressPercent)")
                        .font(Theme.Fonts.metricSmall(Theme.FontSize.subtitle))
                        .foregroundColor(Theme.Colors.textPrimary)

                    Text("%")
                        .font(Theme.Fonts.caption(Theme.Layout.scaled(10)))
                        .foregroundColor(Theme.Colors.textTertiary)
                }
            }

            // Info
            VStack(spacing: Theme.Layout.spacingXS) {
                Text(goal.goalTypeName)
                    .font(Theme.Fonts.body(Theme.FontSize.captionLarge))
                    .foregroundColor(Theme.Colors.textPrimary)

                Text("\(goal.formattedCurrent) / \(goal.formattedTarget)")
                    .font(Theme.Fonts.caption(Theme.FontSize.unitLabel))
                    .foregroundColor(Theme.Colors.textSecondary)

                Text(goal.isCompleted ? "완료" : "진행중")
                    .font(Theme.Fonts.caption(Theme.Layout.scaled(10)))
                    .foregroundColor(Theme.Colors.textTertiary)
            }
        }
        .padding(Theme.Layout.spacingL)
        .frame(width: Theme.Layout.goalCardWidth)
        .glassBackground()
        .neonBorder(accentColor, cornerRadius: Theme.Radius.large)
        .onAppear {
            withAnimation(.easeOut(duration: 1.0).delay(0.3)) {
                animateProgress = true
            }
        }
    }

    private var accentColor: Color {
        switch goal.goalType {
        case "DISTANCE": return Theme.Colors.neonCyan
        case "DURATION": return Theme.Colors.neonPurple
        case "WORKOUT_COUNT": return Theme.Colors.neonOrange
        default: return Theme.Colors.neonCyan
        }
    }

    private var accentGradient: AngularGradient {
        AngularGradient(
            gradient: Gradient(colors: [accentColor.opacity(0.3), accentColor]),
            center: .center,
            startAngle: .degrees(0),
            endAngle: .degrees(360 * goal.progress)
        )
    }
}
