import SwiftUI

struct iPhoneAdaptiveDataGrid: View {
    let fields: [DataFieldType]
    let context: IntervalDataContext
    let availableWidth: CGFloat
    let availableHeight: CGFloat

    // MARK: - Font Scaling

    private var fontSize: CGFloat {
        let base = availableWidth
        switch fields.count {
        case 1:
            return base * 0.14
        case 2:
            return base * 0.12
        case 3:
            return base * 0.10
        case 4:
            return base * 0.09
        case 5, 6:
            return base * 0.075
        default:
            return base * 0.09
        }
    }

    private var labelSize: CGFloat {
        let base = availableWidth
        switch fields.count {
        case 1, 2:
            return base * 0.035
        case 3:
            return base * 0.032
        default:
            return base * 0.028
        }
    }

    // MARK: - Row Layout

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
        Theme.Colors.neonOrange.opacity(0.4)
    }

    // MARK: - Body

    var body: some View {
        let rowCount = CGFloat(rows.count)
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

                        iPhoneDataFieldView(
                            fieldType: field,
                            context: context,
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
