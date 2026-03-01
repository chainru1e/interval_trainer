import SwiftUI

struct iPhoneDataFieldSettingsView: View {
    @ObservedObject var settings = iPhoneAppSettings.shared
    @Binding var isPresented: Bool
    @State private var selectedFields: [DataFieldType] = []

    var body: some View {
        ZStack {
            Theme.Colors.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HStack {
                    Button {
                        isPresented = false
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: Theme.FontSize.body, weight: .semibold))
                            .foregroundColor(Theme.Colors.textSecondary)
                    }

                    Spacer()

                    Text("데이터 필드")
                        .font(Theme.Fonts.subtitle(Theme.FontSize.subtitle))
                        .foregroundColor(Theme.Colors.textPrimary)

                    Spacer()

                    // Invisible spacer
                    Color.clear.frame(width: Theme.FontSize.body, height: 1)
                }
                .padding(.horizontal, Theme.Layout.paddingH)
                .padding(.top, Theme.Layout.spacingL)
                .padding(.bottom, Theme.Layout.spacingM)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: Theme.Layout.spacingM) {
                        // Count
                        Text("\(selectedFields.count)개 선택 (최대 6개)")
                            .font(Theme.Fonts.caption(Theme.FontSize.captionLarge))
                            .foregroundColor(Theme.Colors.textSecondary)

                        // Selected fields
                        ForEach(Array(selectedFields.enumerated()), id: \.offset) { index, field in
                            HStack(spacing: Theme.Layout.spacingM) {
                                Text("\(index + 1)")
                                    .font(Theme.Fonts.metric(Theme.FontSize.body))
                                    .foregroundColor(Theme.Colors.neonOrange)
                                    .frame(width: 28)

                                Image(systemName: field.icon)
                                    .font(.system(size: Theme.FontSize.body))
                                    .foregroundColor(Theme.Colors.neonCyan)

                                Text(field.displayName)
                                    .font(Theme.Fonts.body(Theme.FontSize.body))
                                    .foregroundColor(Theme.Colors.textPrimary)
                                    .lineLimit(1)

                                Spacer()

                                if selectedFields.count > 3 {
                                    Button {
                                        withAnimation(Theme.Animation.smooth) {
                                            let idx: Int = index
                                            selectedFields.remove(at: idx)
                                        }
                                    } label: {
                                        Image(systemName: "minus.circle.fill")
                                            .font(.system(size: Theme.FontSize.subtitle))
                                            .foregroundColor(Theme.Colors.neonRed)
                                    }
                                }
                            }
                            .padding(.horizontal, Theme.Layout.paddingH)
                            .padding(.vertical, Theme.Layout.spacingCardInner)
                            .glassBackground()
                        }

                        // Add section
                        if selectedFields.count < 6 {
                            Divider()
                                .background(Theme.Colors.surfaceLight)
                                .padding(.vertical, Theme.Layout.spacingS)

                            Text("추가 가능")
                                .font(Theme.Fonts.caption(Theme.FontSize.captionLarge))
                                .foregroundColor(Theme.Colors.textTertiary)

                            let available = DataFieldType.allCases.filter { !selectedFields.contains($0) }
                            ForEach(available) { field in
                                Button {
                                    withAnimation(Theme.Animation.smooth) {
                                        selectedFields.append(field)
                                    }
                                } label: {
                                    HStack(spacing: Theme.Layout.spacingM) {
                                        Image(systemName: field.icon)
                                            .font(.system(size: Theme.FontSize.body))
                                            .foregroundColor(Theme.Colors.textSecondary)

                                        Text(field.displayName)
                                            .font(Theme.Fonts.body(Theme.FontSize.body))
                                            .foregroundColor(Theme.Colors.textSecondary)
                                            .lineLimit(1)

                                        Spacer()

                                        Image(systemName: "plus.circle.fill")
                                            .font(.system(size: Theme.FontSize.subtitle))
                                            .foregroundColor(Theme.Colors.neonGreen)
                                    }
                                    .padding(.horizontal, Theme.Layout.paddingH)
                                    .padding(.vertical, Theme.Layout.spacingCardInner)
                                }
                            }
                        }

                        Divider()
                            .background(Theme.Colors.surfaceLight)
                            .padding(.vertical, Theme.Layout.spacingS)

                        // Confirm
                        Button {
                            settings.saveIntervalDataFields(selectedFields)
                            isPresented = false
                        } label: {
                            Text("확인")
                                .font(Theme.Fonts.subtitle(Theme.FontSize.subtitle))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: Theme.Layout.buttonHeight)
                                .background(Theme.Colors.neonOrange)
                                .cornerRadius(Theme.Radius.xlarge)
                        }

                        // Reset
                        Button {
                            withAnimation(Theme.Animation.smooth) {
                                selectedFields = DataFieldType.defaultFields
                            }
                        } label: {
                            Text("기본값으로 초기화")
                                .font(Theme.Fonts.caption(Theme.FontSize.captionLarge))
                                .foregroundColor(Theme.Colors.textTertiary)
                        }
                        .padding(.bottom, Theme.Layout.spacingHuge)
                    }
                    .padding(.horizontal, Theme.Layout.paddingH)
                }
            }
        }
        .onAppear {
            selectedFields = settings.intervalDataFields
        }
    }
}
