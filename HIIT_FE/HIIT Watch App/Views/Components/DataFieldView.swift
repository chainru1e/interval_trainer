//
//  DataFieldView.swift
//  HIIT Watch App
//
//  Created by 조승범 on 2/17/26.
//

import SwiftUI

struct DataFieldView: View {
    let fieldType: DataFieldType
    let manager: IntervalWorkoutManager
    let config: IntervalConfig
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
            GarminDataCell(
                label: fieldType.label,
                value: valueString,
                fontSize: fontSize,
                labelSize: labelSize
            )
        }
    }

    // MARK: - 일반 필드 값
    private var valueString: String {
        switch fieldType {
        case .lapTime:
            return manager.currentLapTime.toTimeString(includeHours: false)
        case .lapDistance:
            return String(format: "%.0f/\(config.sprintDistance)m", manager.currentLapDistance)
        case .pace:
            return manager.currentPace.toPaceString()
        case .avgPace:
            return manager.averagePace.toPaceString()
        case .totalDistance:
            return manager.distance.toDistanceString()
        case .duration:
            return manager.duration.toTimeString(includeHours: false)
        case .calories:
            return String(format: "%.0f", manager.calories)
        default:
            return ""
        }
    }

    // MARK: - 세트 횟수 (질주 완료 시 빨간색 → 회복 완료 후 흰색)
    private var setCountView: some View {
        VStack(spacing: fontSize * 0.05) {
            Text(fieldType.label)
                .font(.system(size: labelSize, weight: .medium))
                .foregroundColor(WatchTheme.Colors.textTertiary)

            let completed = manager.completedSprintLaps
            // 질주 완료 후 회복 중 = .recovery → 빨간색 / 세트 완료(회복 완료) = .sprint → 흰색
            let isRecoveryInProgress = manager.currentPhase == .recovery
            let displayColor: Color = isRecoveryInProgress
                ? WatchTheme.Colors.neonRed
                : WatchTheme.Colors.textPrimary

            HStack(alignment: .firstTextBaseline, spacing: fontSize * 0.08) {
                Text("\(completed)")
                    .font(.system(size: fontSize, weight: .bold, design: .rounded))
                    .foregroundColor(displayColor)
                Text("/\(config.totalSets)")
                    .font(.system(size: fontSize * 0.65, weight: .medium, design: .rounded))
                    .foregroundColor(WatchTheme.Colors.textTertiary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - 페이스 차이 (색상 코드)
    private var paceDiffView: some View {
        VStack(spacing: fontSize * 0.05) {
            Text(fieldType.label)
                .font(.system(size: labelSize, weight: .medium))
                .foregroundColor(WatchTheme.Colors.textTertiary)

            let diff = manager.paceDifferenceSeconds
            let diffText = diff == 0 ? "0s" : (diff > 0 ? "+\(diff)s" : "\(diff)s")
            let diffColor: Color = diff > 5 ? WatchTheme.Colors.neonRed
                : (diff < -5 ? WatchTheme.Colors.neonCyan : WatchTheme.Colors.neonGreen)

            Text(diffText)
                .font(.system(size: fontSize, weight: .bold, design: .rounded))
                .foregroundColor(diffColor)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - 심박수 (빨간색 + 하트 아이콘)
    private var heartRateView: some View {
        VStack(spacing: fontSize * 0.05) {
            Text(fieldType.label)
                .font(.system(size: labelSize, weight: .medium))
                .foregroundColor(WatchTheme.Colors.textTertiary)

            HStack(spacing: fontSize * 0.15) {
                Image(systemName: "heart.fill")
                    .font(.system(size: fontSize * 0.55))
                    .foregroundColor(WatchTheme.Colors.neonRed)
                Text("\(Int(manager.heartRate))")
                    .font(.system(size: fontSize, weight: .bold, design: .rounded))
                    .foregroundColor(WatchTheme.Colors.neonRed)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
