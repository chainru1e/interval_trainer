import SwiftUI
import WatchKit

// MARK: - Watch Design System (iPhone Theme과 통일)
enum WatchTheme {

    // MARK: - Colors (iPhone Theme.Colors와 동일)
    enum Colors {
        static let background = Color(hex: "0A0A0F")
        static let backgroundSecondary = Color(hex: "1A1A2E")
        static let cardBackground = Color(hex: "16162A")
        static let surfaceLight = Color.white.opacity(0.06)

        // Accent Colors
        static let neonOrange = Color(hex: "FF6B35")
        static let neonCyan = Color(hex: "00E5FF")
        static let neonPurple = Color(hex: "B388FF")
        static let neonGreen = Color(hex: "69F0AE")
        static let neonRed = Color(hex: "FF5252")
        static let neonYellow = Color(hex: "FFD740")
        static let neonPink = Color(hex: "FF80AB")

        // Text
        static let textPrimary = Color.white
        static let textSecondary = Color.white.opacity(0.6)
        static let textTertiary = Color.white.opacity(0.35)

        // Semantic
        static let success = neonGreen
        static let warning = neonYellow
        static let error = neonRed
    }

    // MARK: - Gradients
    enum Gradients {
        static let backgroundGradient = LinearGradient(
            colors: [Colors.background, Colors.backgroundSecondary],
            startPoint: .top, endPoint: .bottom
        )

        static let orangeGlow = LinearGradient(
            colors: [Colors.neonOrange, Colors.neonOrange.opacity(0.6)],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )

        static let cyanGlow = LinearGradient(
            colors: [Colors.neonCyan, Colors.neonCyan.opacity(0.6)],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
    }

    // MARK: - Fonts (watchOS 최적화 크기)
    enum Fonts {
        static func title(_ size: CGFloat = 20) -> Font {
            .system(size: size, weight: .bold, design: .rounded)
        }

        static func subtitle(_ size: CGFloat = 14) -> Font {
            .system(size: size, weight: .semibold, design: .rounded)
        }

        static func body(_ size: CGFloat = 13) -> Font {
            .system(size: size, weight: .medium, design: .default)
        }

        static func caption(_ size: CGFloat = 10) -> Font {
            .system(size: size, weight: .regular, design: .default)
        }

        static func metric(_ size: CGFloat = 28) -> Font {
            .system(size: size, weight: .bold, design: .monospaced)
        }

        static func metricLarge(_ size: CGFloat = 36) -> Font {
            .system(size: size, weight: .bold, design: .rounded)
        }
    }

    // MARK: - Radius
    enum Radius {
        static let small: CGFloat = 6
        static let medium: CGFloat = 10
        static let large: CGFloat = 14
    }

    // MARK: - Layout
    enum Layout {
        private static let referenceWidth: CGFloat = 162.0 // 41mm Watch (mobile-first)
        static var screenWidth: CGFloat {
            WKInterfaceDevice.current().screenBounds.width
        }
        static var scale: CGFloat { screenWidth / referenceWidth }

        // Apple minimum tap target - never scale down
        static let controlButton: CGFloat = 44

        // Scaled layout constants
        static var bannerHeight: CGFloat { 50 * scale }
        static var hrSectionHeight: CGFloat { 28 * scale }
        static var buttonAreaHeight: CGFloat { 55 * scale }
        static var topSectionHeight: CGFloat { 50 * scale }
        static var timerSectionHeight: CGFloat { 40 * scale }

        // Spacing
        static var spacingS: CGFloat { 4 * scale }
        static var spacingM: CGFloat { 8 * scale }
        static var spacingL: CGFloat { 12 * scale }
        static var spacingXL: CGFloat { 16 * scale }
        static var spacingXXL: CGFloat { 20 * scale }

        // Padding
        static var paddingV: CGFloat { 14 * scale }
        static var paddingH: CGFloat { 10 * scale }

        // Icons
        static var iconLarge: CGFloat { 60 * scale }
        static var iconMedium: CGFloat { 28 * scale }
        static var iconFrameSmall: CGFloat { 30 * scale }

        // Corner radius
        static var cornerRadiusButton: CGFloat { 25 * scale }
        static var cornerRadiusLarge: CGFloat { 20 * scale }

        // Components
        static var summaryMaxHeight: CGFloat { 150 * scale }
        static var pickerHeight: CGFloat { 80 * scale }
        static var stepperValueWidth: CGFloat { 100 * scale }
        static var lapRowWidth: CGFloat { 30 * scale }

        // Helper
        static func scaled(_ value: CGFloat) -> CGFloat { value * scale }
        static func proportional(_ base: CGFloat, screen: CGFloat, max: CGFloat) -> CGFloat {
            min(screen * base, max)
        }
    }

    // MARK: - FontSize
    enum FontSize {
        static var bannerLap: CGFloat { 11 * Layout.scale }
        static var bannerMedium: CGFloat { 13 * Layout.scale }
        static var bannerLarge: CGFloat { 18 * Layout.scale }
        static var bannerClose: CGFloat { 16 * Layout.scale }
        static var zoneLabel: CGFloat { 8 * Layout.scale }
        static var controlIcon: CGFloat { 16 * Layout.scale }
        static var summaryTitle: CGFloat { 24 * Layout.scale }
        static var summaryButton: CGFloat { 18 * Layout.scale }
        static var lapBody: CGFloat { 12 * Layout.scale }
        static var chevron: CGFloat { 12 * Layout.scale }
        static var permissionIcon: CGFloat { 60 * Layout.scale }
        static var permissionRowIcon: CGFloat { 20 * Layout.scale }
        static var paceColon: CGFloat { 20 * Layout.scale }
        static var infoSmall: CGFloat { 14 * Layout.scale }
        static var infoLarge: CGFloat { 16 * Layout.scale }
        static var infoValueSmall: CGFloat { 18 * Layout.scale }
        static var infoValueLarge: CGFloat { 22 * Layout.scale }
    }

    // MARK: - FontScale
    enum FontScale {
        static func big(_ w: CGFloat) -> CGFloat { min(w * 0.16, 28) }
        static func medium(_ w: CGFloat) -> CGFloat { min(w * 0.12, 22) }
        static func small(_ w: CGFloat) -> CGFloat { min(w * 0.06, 11) }
        static func label(_ w: CGFloat) -> CGFloat { min(w * 0.05, 9) }
        static func title(_ w: CGFloat) -> CGFloat { min(w * 0.18, 32) }
        static func subtitle(_ w: CGFloat) -> CGFloat { min(w * 0.10, 16) }
    }
}

// MARK: - Color Hex Extension (Watch용)
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Watch View Modifiers
struct WatchGlassBackground: ViewModifier {
    var cornerRadius: CGFloat = WatchTheme.Radius.medium

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(WatchTheme.Colors.cardBackground.opacity(0.7))
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(Color.white.opacity(0.08), lineWidth: 0.5)
                    )
            )
    }
}

struct WatchNeonBorder: ViewModifier {
    let color: Color
    var cornerRadius: CGFloat = WatchTheme.Radius.medium

    func body(content: Content) -> some View {
        content
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(color.opacity(0.4), lineWidth: 0.5)
            )
            .shadow(color: color.opacity(0.2), radius: 4, x: 0, y: 0)
    }
}

extension View {
    func watchGlass(cornerRadius: CGFloat = WatchTheme.Radius.medium) -> some View {
        modifier(WatchGlassBackground(cornerRadius: cornerRadius))
    }

    func watchNeonBorder(_ color: Color, cornerRadius: CGFloat = WatchTheme.Radius.medium) -> some View {
        modifier(WatchNeonBorder(color: color, cornerRadius: cornerRadius))
    }
}
