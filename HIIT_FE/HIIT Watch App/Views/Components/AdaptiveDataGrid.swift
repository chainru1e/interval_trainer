//
//  AdaptiveDataGrid.swift
//  HIIT Watch App
//
//  Created by 조승범 on 2/17/26.
//

import SwiftUI

struct AdaptiveDataGrid: View {
    let fields: [DataFieldType]
    let manager: IntervalWorkoutManager
    let config: IntervalConfig
    let availableWidth: CGFloat
    let availableHeight: CGFloat

    // MARK: - 반응형 폰트 크기 (필드 수에 따라 조절)
    private var fontSize: CGFloat {
        let base = availableWidth
        switch fields.count {
        case 1:
            return WatchTheme.FontScale.big(base) * 1.2
        case 2:
            return WatchTheme.FontScale.big(base)
        case 3:
            return WatchTheme.FontScale.medium(base) * 1.1
        case 4:
            return WatchTheme.FontScale.medium(base)
        case 5, 6:
            return WatchTheme.FontScale.medium(base) * 0.85
        default:
            return WatchTheme.FontScale.medium(base)
        }
    }

    private var labelSize: CGFloat {
        let base = availableWidth
        switch fields.count {
        case 1, 2:
            return WatchTheme.FontScale.label(base) * 1.3
        case 3:
            return WatchTheme.FontScale.label(base) * 1.1
        default:
            return WatchTheme.FontScale.label(base)
        }
    }

    // 행 구조 계산: [[DataFieldType]] (각 inner array = 한 행)
    private var rows: [[DataFieldType]] {
        switch fields.count {
        case 1:
            return [fields]
        case 2:
            return [[fields[0]], [fields[1]]]
        case 3:
            return [[fields[0]], [fields[1]], [fields[2]]]
        case 4:
            return [Array(fields[0..<2]), Array(fields[2..<4])]
        case 5:
            return [Array(fields[0..<2]), Array(fields[2..<4]), [fields[4]]]
        case 6:
            return [Array(fields[0..<2]), Array(fields[2..<4]), Array(fields[4..<6])]
        default:
            return [Array(fields.prefix(3))]
        }
    }

    private var dividerColor: Color {
        WatchTheme.Colors.neonOrange.opacity(0.4)
    }

    var body: some View {
        let rowCount = CGFloat(rows.count)
        // 구분선 높이 고려
        let totalDividerH = CGFloat(max(rows.count - 1, 0))
        let rowHeight = (availableHeight - totalDividerH) / rowCount

        VStack(spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.offset) { rowIndex, row in
                if rowIndex > 0 {
                    Rectangle()
                        .fill(dividerColor)
                        .frame(height: 1)
                }

                HStack(spacing: 0) {
                    ForEach(Array(row.enumerated()), id: \.offset) { colIndex, field in
                        if colIndex > 0 {
                            Rectangle()
                                .fill(dividerColor)
                                .frame(width: 1)
                        }

                        DataFieldView(
                            fieldType: field,
                            manager: manager,
                            config: config,
                            fontSize: fontSize,
                            labelSize: labelSize
                        )
                    }
                }
                .frame(height: rowHeight)
            }
        }
        .frame(width: availableWidth, height: availableHeight)
    }
}
