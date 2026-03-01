import SwiftUI

struct IntervalSetupView: View {
    @Binding var config: IntervalConfig
    @Binding var isPresented: Bool
    @State private var showRunning = false
    @State private var showDistancePicker = false
    @State private var showSprintPacePicker = false
    @State private var showRecoveryPacePicker = false
    @State private var showDataFieldSettings = false
    @State private var animateIn = false

    var body: some View {
        ZStack {
            Theme.Gradients.backgroundGradient.ignoresSafeArea()

            if showRunning {
                IntervalRunningView(
                    config: config,
                    isPresented: Binding(
                        get: { showRunning },
                        set: { val in
                            if !val {
                                showRunning = false
                                isPresented = false
                            }
                        }
                    )
                )
            } else {
                setupContent
            }
        }
    }

    // MARK: - Setup Content

    private var setupContent: some View {
        VStack(spacing: 0) {
            // Navigation Bar
            HStack {
                Button {
                    withAnimation(Theme.Animation.springy) {
                        isPresented = false
                    }
                } label: {
                    HStack(spacing: Theme.Layout.spacingXS) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: Theme.FontSize.body, weight: .semibold))
                        Text("뒤로")
                            .font(Theme.Fonts.body(Theme.FontSize.body))
                    }
                    .foregroundColor(Theme.Colors.neonOrange)
                }

                Spacer()

                Text("인터벌 설정")
                    .font(Theme.Fonts.subtitle(Theme.FontSize.subtitle))
                    .foregroundColor(Theme.Colors.textPrimary)

                Spacer()

                // Invisible spacer for centering
                Color.clear.frame(width: Theme.Layout.lapLabelWidth, height: 1)
            }
            .padding(.horizontal, Theme.Layout.paddingH)
            .padding(.top, Theme.Layout.spacingS)
            .padding(.bottom, Theme.Layout.spacingM)

            ScrollView(showsIndicators: false) {
                VStack(spacing: Theme.Layout.spacingCardInner) {
                    // Sets
                    settingCard(
                        icon: "repeat",
                        title: "세트 수",
                        color: Theme.Colors.neonOrange
                    ) {
                        HStack(spacing: 0) {
                            Spacer()
                            Button {
                                if config.totalSets > 1 { config.totalSets -= 1 }
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .font(.system(size: Theme.FontSize.titleLarge))
                                    .foregroundColor(Theme.Colors.neonOrange.opacity(config.totalSets > 1 ? 1 : 0.3))
                            }
                            .disabled(config.totalSets <= 1)

                            Text("\(config.totalSets)")
                                .font(Theme.Fonts.metric(Theme.FontSize.metric))
                                .foregroundColor(Theme.Colors.textPrimary)
                                .frame(width: Theme.Layout.lapLabelWidth)

                            Button {
                                if config.totalSets < 20 { config.totalSets += 1 }
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: Theme.FontSize.titleLarge))
                                    .foregroundColor(Theme.Colors.neonOrange.opacity(config.totalSets < 20 ? 1 : 0.3))
                            }
                            .disabled(config.totalSets >= 20)
                        }
                    }
                    .offset(y: animateIn ? 0 : 20)
                    .opacity(animateIn ? 1 : 0)

                    // Sprint Distance
                    settingCard(
                        icon: "ruler",
                        title: "질주 거리",
                        color: Theme.Colors.neonRed
                    ) {
                        Button {
                            showDistancePicker = true
                        } label: {
                            HStack(spacing: Theme.Layout.spacingXS) {
                                Text("\(config.sprintDistance)")
                                    .font(Theme.Fonts.metric(Theme.FontSize.titleLarge))
                                    .foregroundColor(Theme.Colors.textPrimary)
                                Text("m")
                                    .font(Theme.Fonts.caption(Theme.FontSize.captionLarge))
                                    .foregroundColor(Theme.Colors.textTertiary)
                                Image(systemName: "chevron.down")
                                    .font(.system(size: Theme.FontSize.caption, weight: .semibold))
                                    .foregroundColor(Theme.Colors.neonRed)
                            }
                        }
                    }
                    .offset(y: animateIn ? 0 : 30)
                    .opacity(animateIn ? 1 : 0)

                    // Sprint Pace
                    settingCard(
                        icon: "hare.fill",
                        title: "질주 목표 페이스",
                        color: Theme.Colors.neonRed
                    ) {
                        Button {
                            showSprintPacePicker = true
                        } label: {
                            HStack(spacing: Theme.Layout.spacingXS) {
                                Text(config.sprintPaceString)
                                    .font(Theme.Fonts.metric(Theme.FontSize.titleLarge))
                                    .foregroundColor(Theme.Colors.neonRed)
                                Text("/km")
                                    .font(Theme.Fonts.caption(Theme.FontSize.captionSmall))
                                    .foregroundColor(Theme.Colors.textTertiary)
                                Image(systemName: "chevron.down")
                                    .font(.system(size: Theme.FontSize.caption, weight: .semibold))
                                    .foregroundColor(Theme.Colors.neonRed)
                            }
                        }
                    }
                    .offset(y: animateIn ? 0 : 40)
                    .opacity(animateIn ? 1 : 0)

                    // Recovery Pace
                    settingCard(
                        icon: "tortoise.fill",
                        title: "회복 목표 페이스",
                        color: Theme.Colors.neonCyan
                    ) {
                        Button {
                            showRecoveryPacePicker = true
                        } label: {
                            HStack(spacing: Theme.Layout.spacingXS) {
                                Text(config.recoveryPaceString)
                                    .font(Theme.Fonts.metric(Theme.FontSize.titleLarge))
                                    .foregroundColor(Theme.Colors.neonCyan)
                                Text("/km")
                                    .font(Theme.Fonts.caption(Theme.FontSize.captionSmall))
                                    .foregroundColor(Theme.Colors.textTertiary)
                                Image(systemName: "chevron.down")
                                    .font(.system(size: Theme.FontSize.caption, weight: .semibold))
                                    .foregroundColor(Theme.Colors.neonCyan)
                            }
                        }
                    }
                    .offset(y: animateIn ? 0 : 50)
                    .opacity(animateIn ? 1 : 0)

                    // Pace Alert Threshold
                    settingCard(
                        icon: "bell.badge.fill",
                        title: "페이스 알람 오차",
                        color: Theme.Colors.neonYellow
                    ) {
                        HStack(spacing: 0) {
                            Spacer()
                            Button {
                                if config.paceAlertThreshold > 1 { config.paceAlertThreshold -= 1 }
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .font(.system(size: Theme.FontSize.titleLarge))
                                    .foregroundColor(Theme.Colors.neonYellow.opacity(config.paceAlertThreshold > 1 ? 1 : 0.3))
                            }
                            .disabled(config.paceAlertThreshold <= 1)

                            Text("±\(config.paceAlertThreshold)s")
                                .font(Theme.Fonts.metric(Theme.FontSize.titleLarge))
                                .foregroundColor(Theme.Colors.textPrimary)
                                .frame(width: Theme.Layout.iconCircleLarge)

                            Button {
                                if config.paceAlertThreshold < 30 { config.paceAlertThreshold += 1 }
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: Theme.FontSize.titleLarge))
                                    .foregroundColor(Theme.Colors.neonYellow.opacity(config.paceAlertThreshold < 30 ? 1 : 0.3))
                            }
                            .disabled(config.paceAlertThreshold >= 30)
                        }
                    }
                    .offset(y: animateIn ? 0 : 60)
                    .opacity(animateIn ? 1 : 0)

                    // Track Lane
                    settingCard(
                        icon: "circle.circle",
                        title: "트랙 레인",
                        color: Theme.Colors.neonPurple
                    ) {
                        HStack(spacing: 0) {
                            Spacer()
                            Button {
                                if config.lane > 1 { config.lane -= 1 }
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .font(.system(size: Theme.FontSize.titleLarge))
                                    .foregroundColor(Theme.Colors.neonPurple.opacity(config.lane > 1 ? 1 : 0.3))
                            }
                            .disabled(config.lane <= 1)

                            VStack(spacing: Theme.Layout.spacingXXS) {
                                Text("\(config.lane)")
                                    .font(Theme.Fonts.metric(Theme.FontSize.metric))
                                    .foregroundColor(Theme.Colors.textPrimary)
                                Text("\(config.lapDistance)m/랩")
                                    .font(Theme.Fonts.caption(Theme.FontSize.unitLabel))
                                    .foregroundColor(Theme.Colors.textTertiary)
                            }
                            .frame(width: Theme.Layout.iconCircleLarge)

                            Button {
                                if config.lane < 8 { config.lane += 1 }
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: Theme.FontSize.titleLarge))
                                    .foregroundColor(Theme.Colors.neonPurple.opacity(config.lane < 8 ? 1 : 0.3))
                            }
                            .disabled(config.lane >= 8)
                        }
                    }
                    .offset(y: animateIn ? 0 : 70)
                    .opacity(animateIn ? 1 : 0)

                    // Data Fields
                    settingCard(
                        icon: "square.grid.2x2",
                        title: "화면 구성",
                        color: Theme.Colors.neonCyan
                    ) {
                        Button {
                            showDataFieldSettings = true
                        } label: {
                            HStack(spacing: Theme.Layout.spacingXS) {
                                Text("\(iPhoneAppSettings.shared.intervalDataFields.count)개 필드")
                                    .font(Theme.Fonts.metric(Theme.FontSize.titleLarge))
                                    .foregroundColor(Theme.Colors.textPrimary)
                                Image(systemName: "chevron.right")
                                    .font(.system(size: Theme.FontSize.caption, weight: .semibold))
                                    .foregroundColor(Theme.Colors.neonCyan)
                            }
                        }
                    }
                    .offset(y: animateIn ? 0 : 80)
                    .opacity(animateIn ? 1 : 0)

                    // Summary Info
                    HStack(spacing: Theme.Layout.spacingL) {
                        infoTag(
                            label: "예상 거리",
                            value: String(format: "%.1fkm", Double(config.estimatedTotalDistance) / 1000),
                            color: Theme.Colors.neonOrange
                        )
                        infoTag(
                            label: "질주",
                            value: "\(config.totalSets)회",
                            color: Theme.Colors.neonRed
                        )
                        infoTag(
                            label: "회복",
                            value: "\(config.totalSets)회",
                            color: Theme.Colors.neonCyan
                        )
                    }
                    .padding(.horizontal, Theme.Layout.spacingXS)
                    .padding(.top, Theme.Layout.spacingXS)

                    // Start Button
                    Button {
                        config.save()
                        withAnimation(Theme.Animation.springy) {
                            showRunning = true
                        }
                    } label: {
                        HStack(spacing: Theme.Layout.scaled(10)) {
                            Image(systemName: "flame.fill")
                                .font(.system(size: Theme.FontSize.metricSmall))
                            Text("시작하기")
                                .font(Theme.Fonts.subtitle(Theme.FontSize.subtitle))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: Theme.Layout.buttonHeightLarge)
                        .background(Theme.Gradients.fireGradient)
                        .cornerRadius(Theme.Radius.xlarge)
                        .shadow(color: Theme.Colors.neonOrange.opacity(0.4), radius: 16, y: 4)
                    }
                    .padding(.top, Theme.Layout.spacingS)
                    .padding(.bottom, Theme.Layout.spacingHuge)
                }
                .padding(.horizontal, Theme.Layout.paddingH)
            }
        }
        .onAppear {
            withAnimation(Theme.Animation.springy.delay(0.1)) {
                animateIn = true
            }
        }
        // Distance Picker Sheet
        .sheet(isPresented: $showDistancePicker) {
            distancePickerSheet
        }
        // Sprint Pace Picker Sheet
        .sheet(isPresented: $showSprintPacePicker) {
            pacePickerSheet(
                title: "질주 목표 페이스",
                color: Theme.Colors.neonRed,
                paceSeconds: $config.sprintPaceSeconds
            )
        }
        // Data Field Settings Sheet
        .sheet(isPresented: $showDataFieldSettings) {
            iPhoneDataFieldSettingsView(isPresented: $showDataFieldSettings)
        }
        // Recovery Pace Picker Sheet
        .sheet(isPresented: $showRecoveryPacePicker) {
            pacePickerSheet(
                title: "회복 목표 페이스",
                color: Theme.Colors.neonCyan,
                paceSeconds: $config.recoveryPaceSeconds
            )
        }
    }

    // MARK: - Setting Card

    private func settingCard<Content: View>(
        icon: String,
        title: String,
        color: Color,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(spacing: Theme.Layout.spacingM) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: Theme.FontSize.bodySmall, weight: .semibold))
                    .foregroundColor(color)
                Text(title)
                    .font(Theme.Fonts.body(Theme.FontSize.bodySmall))
                    .foregroundColor(Theme.Colors.textSecondary)
                Spacer()
            }

            content()
        }
        .padding(Theme.Layout.spacingL)
        .glassBackground()
    }

    // MARK: - Info Tag

    private func infoTag(label: String, value: String, color: Color) -> some View {
        VStack(spacing: Theme.Layout.spacingXS) {
            Text(label)
                .font(Theme.Fonts.caption(Theme.FontSize.unitLabel))
                .foregroundColor(Theme.Colors.textTertiary)
            Text(value)
                .font(Theme.Fonts.metricSmall(Theme.FontSize.body))
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Layout.scaled(10))
        .glassBackground(cornerRadius: Theme.Radius.medium)
    }

    // MARK: - Distance Picker Sheet

    private var distancePickerSheet: some View {
        ZStack {
            Theme.Colors.background.ignoresSafeArea()

            VStack(spacing: Theme.Layout.spacingXL) {
                // Handle
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.white.opacity(0.2))
                    .frame(width: Theme.Layout.spacingHuge, height: 5)
                    .padding(.top, Theme.Layout.spacingM)

                Text("질주 거리")
                    .font(Theme.Fonts.title(Theme.FontSize.metricSmall))
                    .foregroundColor(Theme.Colors.textPrimary)

                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: Theme.Layout.spacingM) {
                    ForEach(IntervalConfig.distanceOptions, id: \.self) { dist in
                        Button {
                            config.sprintDistance = dist
                            showDistancePicker = false
                        } label: {
                            VStack(spacing: Theme.Layout.spacingXS) {
                                Text("\(dist)")
                                    .font(Theme.Fonts.metric(Theme.FontSize.title))
                                    .foregroundColor(
                                        config.sprintDistance == dist
                                            ? Theme.Colors.neonRed
                                            : Theme.Colors.textPrimary
                                    )
                                Text("m")
                                    .font(Theme.Fonts.caption(Theme.FontSize.captionSmall))
                                    .foregroundColor(Theme.Colors.textTertiary)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: Theme.Layout.goalRingSize)
                            .glassBackground()
                            .overlay(
                                RoundedRectangle(cornerRadius: Theme.Radius.large)
                                    .stroke(
                                        config.sprintDistance == dist
                                            ? Theme.Colors.neonRed
                                            : Color.clear,
                                        lineWidth: 2
                                    )
                            )
                        }
                    }
                }
                .padding(.horizontal, Theme.Layout.spacingXL)

                Spacer()
            }
        }
        .presentationDetents([.height(Theme.Layout.sheetHeight)])
        .presentationDragIndicator(.hidden)
    }

    // MARK: - Pace Picker Sheet

    private func pacePickerSheet(
        title: String,
        color: Color,
        paceSeconds: Binding<Int>
    ) -> some View {
        PacePickerView(
            title: title,
            color: color,
            totalSeconds: paceSeconds,
            onDone: {
                showSprintPacePicker = false
                showRecoveryPacePicker = false
            }
        )
        .presentationDetents([.height(Theme.Layout.sheetHeightLarge)])
        .presentationDragIndicator(.hidden)
    }
}

// MARK: - Pace Picker View

struct PacePickerView: View {
    let title: String
    let color: Color
    @Binding var totalSeconds: Int
    let onDone: () -> Void

    @State private var minutes: Int = 0
    @State private var seconds: Int = 0

    var body: some View {
        ZStack {
            Theme.Colors.background.ignoresSafeArea()

            VStack(spacing: Theme.Layout.paddingH) {
                // Handle
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.white.opacity(0.2))
                    .frame(width: Theme.Layout.spacingHuge, height: 5)
                    .padding(.top, Theme.Layout.spacingM)

                Text(title)
                    .font(Theme.Fonts.title(Theme.FontSize.metricSmall))
                    .foregroundColor(Theme.Colors.textPrimary)

                // Picker
                HStack(spacing: 0) {
                    // Minutes
                    Picker("분", selection: $minutes) {
                        ForEach(2...12, id: \.self) { m in
                            Text("\(m)")
                                .font(Theme.Fonts.metric(Theme.FontSize.titleLarge))
                                .foregroundColor(color)
                                .tag(m)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(width: Theme.Layout.pickerWidth)

                    Text("'")
                        .font(Theme.Fonts.metric(Theme.FontSize.titleLarge))
                        .foregroundColor(Theme.Colors.textSecondary)

                    // Seconds
                    Picker("초", selection: $seconds) {
                        ForEach(0..<60, id: \.self) { s in
                            Text(String(format: "%02d", s))
                                .font(Theme.Fonts.metric(Theme.FontSize.titleLarge))
                                .foregroundColor(color)
                                .tag(s)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(width: Theme.Layout.pickerWidth)

                    Text("\"")
                        .font(Theme.Fonts.metric(Theme.FontSize.titleLarge))
                        .foregroundColor(Theme.Colors.textSecondary)

                    Text("/km")
                        .font(Theme.Fonts.caption(Theme.FontSize.captionLarge))
                        .foregroundColor(Theme.Colors.textTertiary)
                        .padding(.leading, Theme.Layout.spacingXS)
                }

                Button {
                    totalSeconds = minutes * 60 + seconds
                    onDone()
                } label: {
                    Text("확인")
                        .font(Theme.Fonts.subtitle(Theme.Layout.scaled(17)))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: Theme.Layout.buttonHeight)
                        .background(color.opacity(0.8))
                        .cornerRadius(Theme.Radius.xlarge)
                }
                .padding(.horizontal, Theme.Layout.paddingHLarge)
                .padding(.bottom, Theme.Layout.paddingH)
            }
        }
        .onAppear {
            minutes = totalSeconds / 60
            seconds = totalSeconds % 60
        }
    }
}
