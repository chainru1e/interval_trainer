//
//  DataFieldSettingsView.swift
//  HIIT Watch App
//
//  Created by 조승범 on 2/17/26.
//

import SwiftUI

struct DataFieldSettingsView: View {
    @ObservedObject var settings = AppSettings.shared
    @Environment(\.dismiss) private var dismiss
    @State private var selectedFields: [DataFieldType] = []

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let iconSize = w * 0.08
            let titleFont = w * 0.09
            let bodyFont = w * 0.075
            let captionFont = w * 0.06
            let numFont = w * 0.065
            let rowPadH = w * 0.05
            let rowPadV = w * 0.035

            ZStack {
                WatchTheme.Colors.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: w * 0.05) {
                        // 제목
                        Text("데이터 필드")
                            .font(.system(size: titleFont, weight: .bold))
                            .foregroundColor(WatchTheme.Colors.neonOrange)

                        Text("\(selectedFields.count)개 선택")
                            .font(.system(size: captionFont, weight: .medium))
                            .foregroundColor(WatchTheme.Colors.textSecondary)

                        // 현재 선택된 필드 (순서대로)
                        ForEach(Array(selectedFields.enumerated()), id: \.offset) { index, field in
                            HStack(spacing: w * 0.03) {
                                Text("\(index + 1)")
                                    .font(.system(size: numFont, weight: .bold, design: .rounded))
                                    .foregroundColor(WatchTheme.Colors.neonOrange)
                                    .frame(width: w * 0.08)

                                Image(systemName: field.icon)
                                    .font(.system(size: iconSize))
                                    .foregroundColor(WatchTheme.Colors.neonCyan)

                                Text(field.displayName)
                                    .font(.system(size: bodyFont, weight: .semibold))
                                    .foregroundColor(WatchTheme.Colors.textPrimary)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)

                                Spacer()

                                // 삭제 버튼 (1개 이상일 때만)
                                if selectedFields.count > 1 {
                                    Button {
                                        selectedFields.remove(at: index)
                                        HapticHelper.click()
                                    } label: {
                                        Image(systemName: "minus.circle.fill")
                                            .font(.system(size: iconSize * 1.2))
                                            .foregroundColor(WatchTheme.Colors.neonRed)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, rowPadH)
                            .padding(.vertical, rowPadV)
                            .watchGlass()
                        }

                        // 추가 가능한 필드
                        if selectedFields.count < 6 {
                            Divider().background(WatchTheme.Colors.surfaceLight)

                            Text("추가 가능")
                                .font(.system(size: captionFont, weight: .medium))
                                .foregroundColor(WatchTheme.Colors.textTertiary)

                            let available = DataFieldType.allCases.filter { !selectedFields.contains($0) }
                            ForEach(available) { field in
                                Button {
                                    selectedFields.append(field)
                                    HapticHelper.click()
                                } label: {
                                    HStack(spacing: w * 0.03) {
                                        Image(systemName: field.icon)
                                            .font(.system(size: iconSize))
                                            .foregroundColor(WatchTheme.Colors.textSecondary)

                                        Text(field.displayName)
                                            .font(.system(size: bodyFont))
                                            .foregroundColor(WatchTheme.Colors.textSecondary)
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.7)

                                        Spacer()

                                        Image(systemName: "plus.circle.fill")
                                            .font(.system(size: iconSize * 1.2))
                                            .foregroundColor(WatchTheme.Colors.neonGreen)
                                    }
                                    .padding(.horizontal, rowPadH)
                                    .padding(.vertical, rowPadV)
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        Divider().background(WatchTheme.Colors.surfaceLight)

                        // 확인 버튼
                        Button {
                            settings.saveIntervalDataFields(selectedFields)
                            HapticHelper.click()
                            dismiss()
                        } label: {
                            Text("확인")
                                .font(.system(size: titleFont, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, w * 0.06)
                                .background(
                                    RoundedRectangle(cornerRadius: w * 0.12)
                                        .fill(WatchTheme.Colors.neonOrange)
                                )
                        }
                        .buttonStyle(.plain)

                        // 기본값 초기화
                        Button {
                            selectedFields = DataFieldType.defaultFields
                            HapticHelper.click()
                        } label: {
                            Text("기본값으로 초기화")
                                .font(.system(size: captionFont))
                                .foregroundColor(WatchTheme.Colors.textTertiary)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, w * 0.04)
                    .padding(.vertical, w * 0.02)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            selectedFields = settings.intervalDataFields
        }
    }
}

#Preview {
    NavigationStack {
        DataFieldSettingsView()
    }
}
