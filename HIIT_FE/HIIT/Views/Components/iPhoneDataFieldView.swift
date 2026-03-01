import SwiftUI

struct iPhoneDataFieldView: View {
    let fieldType: DataFieldType
    let context: IntervalDataContext
    let fontSize: CGFloat
    let labelSize: CGFloat

    var body: some View {
        switch fieldType {
        case .setCount:
            setCountView
        case .paceDiff:
            paceDiffView
        case .heartRate:
            heartRateView
        default:
            iPhoneGarminDataCell(
                label: fieldType.label,
                value: valueString,
                fontSize: fontSize,
                labelSize: labelSize
            )
        }
    }

    // MARK: - Value String

    private var valueString: String {
        switch fieldType {
        case .lapTime:
            return formatTime(context.lapTime)
        case .lapDistance:
            return String(format: "%.0f/\(context.sprintDistance)m", context.lapDistance)
        case .pace:
            return formatPace(context.pace)
        case .avgPace:
            return formatPace(context.avgPace)
        case .totalDistance:
            return toDistanceString(context.totalDistance)
        case .duration:
            return formatTime(context.duration)
        case .calories:
            return String(format: "%.0f", context.calories)
        default:
            return ""
        }
    }

    // MARK: - Set Count

    private var setCountView: some View {
        VStack(spacing: fontSize * 0.05) {
            Text(fieldType.label)
                .font(.system(size: labelSize, weight: .medium))
                .foregroundColor(Theme.Colors.textTertiary)

            let isRecoveryInProgress = context.currentPhase == .recovery
            let displayColor: Color = isRecoveryInProgress
                ? Theme.Colors.neonRed
                : Theme.Colors.textPrimary

            HStack(alignment: .firstTextBaseline, spacing: fontSize * 0.08) {
                Text("\(context.currentSet)")
                    .font(.system(size: fontSize, weight: .bold, design: .rounded))
                    .foregroundColor(displayColor)
                    .monospacedDigit()
                Text("/\(context.totalSets)")
                    .font(.system(size: fontSize * 0.65, weight: .medium, design: .rounded))
                    .foregroundColor(Theme.Colors.textTertiary)
                    .monospacedDigit()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Pace Diff

    private var paceDiffView: some View {
        VStack(spacing: fontSize * 0.05) {
            Text(fieldType.label)
                .font(.system(size: labelSize, weight: .medium))
                .foregroundColor(Theme.Colors.textTertiary)

            let diff = context.paceDiffSeconds
            let diffText = diff == 0 ? "0s" : (diff > 0 ? "+\(diff)s" : "\(diff)s")
            let diffColor: Color = diff > 5 ? Theme.Colors.neonRed
                : (diff < -5 ? Theme.Colors.neonCyan : Theme.Colors.neonGreen)

            Text(diffText)
                .font(.system(size: fontSize, weight: .bold, design: .rounded))
                .foregroundColor(diffColor)
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Heart Rate

    private var heartRateView: some View {
        VStack(spacing: fontSize * 0.05) {
            Text(fieldType.label)
                .font(.system(size: labelSize, weight: .medium))
                .foregroundColor(Theme.Colors.textTertiary)

            HStack(spacing: fontSize * 0.15) {
                Image(systemName: "heart.fill")
                    .font(.system(size: fontSize * 0.55))
                    .foregroundColor(Theme.Colors.neonRed)
                Text(context.heartRate > 0 ? "\(Int(context.heartRate))" : "--")
                    .font(.system(size: fontSize, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.Colors.neonRed)
                    .monospacedDigit()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Formatters

    private func formatTime(_ interval: TimeInterval) -> String {
        let hours = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60
        let seconds = Int(interval) % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func formatPace(_ pace: Double) -> String {
        guard pace > 0 && pace < 100 else { return "-'--\"" }
        let min = Int(pace)
        let sec = Int((pace - Double(min)) * 60)
        return String(format: "%d'%02d\"", min, sec)
    }

    private func toDistanceString(_ meters: Double) -> String {
        if meters >= 1000 {
            return String(format: "%.2f km", meters / 1000)
        }
        return String(format: "%.0f m", meters)
    }
}
