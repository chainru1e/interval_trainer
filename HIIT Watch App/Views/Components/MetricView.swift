//
//  MetricView.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/24/25.
//


import SwiftUI

struct MetricView: View {
    let title: String
    let value: String
    let unit: String
    let color: Color
    
    init(
        title: String,
        value: String,
        unit: String = "",
        color: Color = Color.white
    ) {
        self.title = title
        self.value = value
        self.unit = unit
        self.color = color
    }
    
    var body: some View {
        VStack(spacing: 4) {
            // 제목
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Color.secondary)
                .textCase(.uppercase)
            
            // 값 + 단위
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(color)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                
                if !unit.isEmpty {
                    Text(unit)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: 20) {
        MetricView(title: "거리", value: "5.23", unit: "km", color: Color.blue)
        MetricView(title: "페이스", value: "5'23\"", color: Color.green)
        MetricView(title: "심박수", value: "145", unit: "bpm", color: Color.red)
    }
    .padding()
    .background(Color.black)
}
