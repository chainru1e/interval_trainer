//
//  WorkoutCategoryView.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/25/25.
//

import SwiftUI

enum WorkoutCategory: String, CaseIterable {
    case running = "러닝"
    case interval = "인터벌"
    
    var icon: String {
        switch self {
        case .running: return "figure.run"
        case .interval: return "bolt.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .running: return .blue
        case .interval: return .orange
        }
    }
}

struct WorkoutCategoryView: View {
    let category: WorkoutCategory
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        List {
            if category == .running {
                // 러닝 세부 옵션
                NavigationLink(destination: TrackRunningView()) {
                    OptionRow(title: "트랙 러닝", icon: "oval", color: .purple)
                }
                
                NavigationLink(destination: BasicRunningView()) {
                    OptionRow(title: "야외 러닝", icon: "map", color: .green)
                }
            } else {
                // 인터벌 세부 옵션
                NavigationLink(destination: IntervalSetupView(isTrack: true)) {
                    OptionRow(title: "트랙 인터벌", icon: "repeat.circle.fill", color: .orange)
                }
                
                NavigationLink(destination: IntervalSetupView(isTrack: false)) {
                    OptionRow(title: "야외 인터벌", icon: "figure.run.circle.fill", color: .green)
                }
            }
        }
        .navigationTitle(category.rawValue)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct OptionRow: View {
    let title: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 40, height: 40)
                
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(color)
            }
            
            Text(title)
                .font(.system(size: 16, weight: .semibold))
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack {
        WorkoutCategoryView(category: .running)
    }
}
