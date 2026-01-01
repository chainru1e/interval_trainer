//
//  HomeView.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/24/25.
//

import SwiftUI

struct HomeView: View {
    @State private var selectedCategory: WorkoutCategory? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // 앱 제목 - 개선된 버전
                    VStack(spacing: 6) {
                        HStack(spacing: 4) {
                            Image(systemName: "bolt.fill")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.orange)
                                .symbolEffect(.pulse, options: .repeating)

                            Text("HIIT")
                                .font(.system(size: 36, weight: .bold, design: .rounded))
                                .foregroundColor(.orange)
                        }
                        .accessibilityAddTraits(.isHeader)

                        Text("러닝 트레이너")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 12)

                    Divider()
                        .padding(.horizontal, -12)

                    // 카테고리 버튼 - 개선된 버전
                    VStack(spacing: 18) {
                        ForEach(WorkoutCategory.allCases, id: \.self) { category in
                            NavigationLink(destination: WorkoutCategoryView(category: category)) {
                                EnhancedCategoryButton(category: category, isSelected: selectedCategory == category)
                            }
                            .buttonStyle(.plain)
                            .simultaneousGesture(
                                TapGesture().onEnded {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        selectedCategory = category
                                        HapticHelper.click()
                                    }
                                }
                            )
                        }
                    }

                    // 추가 정보
                    VStack(spacing: 10) {
                        HStack(spacing: 6) {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 12))
                                .foregroundColor(.red)
                            Text("HealthKit 연동")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.secondary)
                        }

                        HStack(spacing: 6) {
                            Image(systemName: "location.fill")
                                .font(.system(size: 12))
                                .foregroundColor(.blue)
                            Text("GPS 추적")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.top, 8)
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 24)
            }
        }
    }
}

struct EnhancedCategoryButton: View {
    let category: WorkoutCategory
    var isSelected: Bool = false

    var body: some View {
        HStack(spacing: 18) {
            // 아이콘 - 더 크고 눈에 띄게
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                category.color.opacity(0.3),
                                category.color.opacity(0.15)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 56, height: 56)

                Image(systemName: category.icon)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(category.color)
                    .symbolEffect(.bounce, value: isSelected)
            }
            .accessibilityHidden(true)

            // 텍스트
            Text(category.rawValue)
                .font(.system(size: 21, weight: .bold))
                .foregroundColor(.white)

            Spacer()

            // 화살표
            Image(systemName: "chevron.right")
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(.secondary)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.gray.opacity(isSelected ? 0.25 : 0.15))
                .shadow(color: category.color.opacity(isSelected ? 0.2 : 0), radius: 8, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(category.color.opacity(isSelected ? 0.4 : 0), lineWidth: 2)
        )
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(category.rawValue) 운동")
        .accessibilityHint("선택하여 운동 시작")
    }
}

struct CategoryButton: View {
    let category: WorkoutCategory
    
    var body: some View {
        HStack(spacing: 16) {
            // 아이콘
            ZStack {
                Circle()
                    .fill(category.color.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Image(systemName: category.icon)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(category.color)
            }
            
            // 텍스트
            Text(category.rawValue)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            Spacer()
            
            // 화살표
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.secondary)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.gray.opacity(0.15))
        )
    }
}

#Preview {
    HomeView()
}
