import SwiftUI
import UIKit

// MARK: - HIIT Design System (Mobile-First: iPhone SE 375pt 기준)
enum Theme {

    // MARK: - Layout (Adaptive Sizing)
    enum Layout {
        // Mobile-first: iPhone SE (375pt) as reference
        private static let referenceWidth: CGFloat = 375.0
        private static let referenceHeight: CGFloat = 667.0

        nonisolated(unsafe) private static var _screenWidth: CGFloat = 0
        static var screenWidth: CGFloat {
            if _screenWidth > 0 { return _screenWidth }
            if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = scene.windows.first {
                _screenWidth = window.bounds.width
            }
            if _screenWidth == 0 {
                _screenWidth = UIScreen.main.bounds.width
            }
            if _screenWidth == 0 {
                _screenWidth = 375 // safe fallback (iPhone SE)
            }
            return _screenWidth
        }
        static var scale: CGFloat { screenWidth / referenceWidth }

        nonisolated(unsafe) private static var _screenHeight: CGFloat = 0
        static var screenHeight: CGFloat {
            if _screenHeight > 0 { return _screenHeight }
            if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = scene.windows.first {
                _screenHeight = window.bounds.height
            }
            if _screenHeight == 0 {
                _screenHeight = UIScreen.main.bounds.height
            }
            if _screenHeight == 0 {
                _screenHeight = 667 // safe fallback (iPhone SE)
            }
            return _screenHeight
        }
        static var verticalScale: CGFloat { screenHeight / referenceHeight }

        // MARK: Spacing (generous whitespace — Nike-inspired)
        static var spacingXXS: CGFloat { 2 * scale }
        static var spacingXS: CGFloat { 4 * scale }
        static var spacingIconText: CGFloat { 6 * scale }
        static var spacingS: CGFloat { 8 * scale }
        static var spacingM: CGFloat { 14 * scale }
        static var spacingCardInner: CGFloat { 16 * scale }
        static var spacingL: CGFloat { 20 * scale }
        static var spacingXL: CGFloat { 28 * scale }
        static var spacingXXL: CGFloat { 40 * scale }
        static var spacingHuge: CGFloat { 48 * scale }

        // MARK: Padding
        static var paddingH: CGFloat { 20 * scale }
        static var paddingHLarge: CGFloat { 32 * scale }

        // MARK: Buttons
        static var buttonHeight: CGFloat { 52 * scale }
        static var buttonHeightLarge: CGFloat { 56 * scale }
        static var guestButtonHeight: CGFloat { 48 * scale }
        static var startButtonWidth: CGFloat { 200 * scale }
        static var startButtonHeight: CGFloat { 60 * scale }

        // MARK: Avatars
        static var avatarSmall: CGFloat { 36 * scale }
        static var avatarMedium: CGFloat { 44 * scale }
        static var avatarLarge: CGFloat { 80 * scale }

        // MARK: Icons
        static var iconCircleSmall: CGFloat { 48 * scale }
        static var iconCircleMedium: CGFloat { 64 * scale }
        static var iconCircleLarge: CGFloat { 80 * scale }

        // MARK: Login
        static var logoSize: CGFloat { 130 * scale }
        static var logoContainer: CGFloat { 160 * scale }
        static var orbLarge: CGFloat { 300 * scale }
        static var orbMedium: CGFloat { 250 * scale }
        static var orbSmall: CGFloat { 200 * scale }

        // MARK: Running controls
        static var controlButtonSmall: CGFloat { 64 * scale }
        static var controlButtonLarge: CGFloat { 96 * scale }
        static var controlSpacing: CGFloat { 36 * scale }
        static var preStartCircle: CGFloat { 120 * scale }
        static var progressBarHeight: CGFloat { 6 * scale }

        // MARK: Components
        static var metricTileWidth: CGFloat { 150 * scale }
        static var goalCardWidth: CGFloat { 140 * scale }
        static var goalRingSize: CGFloat { 72 * scale }
        static var goalRingWidth: CGFloat { 8 * scale }
        static var mapHeight: CGFloat { 200 * scale }
        static var settingIconWidth: CGFloat { 28 * scale }
        static var lapLabelWidth: CGFloat { 60 * scale }
        static var tabIndicatorHeight: CGFloat { 2 * scale }

        // MARK: Sheets & Pickers
        static var sheetHeight: CGFloat { 320 * scale }
        static var sheetHeightLarge: CGFloat { 360 * scale }
        static var pickerWidth: CGFloat { 100 * scale }

        // MARK: Helper
        static func scaled(_ value: CGFloat) -> CGFloat { value * scale }
    }

    // MARK: - Scaled Font Sizes
    enum FontSize {
        static var hero: CGFloat { 48 * Layout.scale }
        static var heroLarge: CGFloat { 56 * Layout.scale }
        static var title: CGFloat { 24 * Layout.scale }
        static var titleLarge: CGFloat { 28 * Layout.scale }
        static var subtitle: CGFloat { 18 * Layout.scale }
        static var body: CGFloat { 16 * Layout.scale }
        static var bodySmall: CGFloat { 15 * Layout.scale }
        static var captionSmall: CGFloat { 13 * Layout.scale }
        static var caption: CGFloat { 12 * Layout.scale }
        static var captionLarge: CGFloat { 14 * Layout.scale }
        static var unitLabel: CGFloat { 11 * Layout.scale }
        static var metric: CGFloat { 32 * Layout.scale }
        static var metricLarge: CGFloat { 36 * Layout.scale }
        static var metricSmall: CGFloat { 20 * Layout.scale }
    }

    // MARK: - Colors
    enum Colors {
        // Backgrounds
        static let background = Color(hex: "0A0A0F")
        static let backgroundSecondary = Color(hex: "1A1A2E")
        static let cardBackground = Color(hex: "16162A")
        static let surfaceLight = Color.white.opacity(0.06)

        // Primary Accent
        static let neonOrange = Color(hex: "FF6B35")
        static let neonCyan = Color(hex: "00E5FF")

        // Semantic only (used sparingly)
        static let neonGreen = Color(hex: "69F0AE")
        static let neonRed = Color(hex: "FF5252")

        // Deprecated → mapped to primary accents for minimal palette
        static let neonPurple = neonCyan
        static let neonYellow = neonOrange
        static let neonPink = neonOrange

        // Text
        static let textPrimary = Color.white
        static let textSecondary = Color.white.opacity(0.6)
        static let textTertiary = Color.white.opacity(0.35)

        // Semantic
        static let success = neonGreen
        static let warning = neonOrange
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

        static let purpleGlow = LinearGradient(
            colors: [Colors.neonCyan, Colors.neonCyan.opacity(0.6)],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )

        static let greenGlow = LinearGradient(
            colors: [Colors.neonGreen, Colors.neonGreen.opacity(0.6)],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )

        static let fireGradient = LinearGradient(
            colors: [Colors.neonOrange, Colors.neonRed],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )

        static let iceGradient = LinearGradient(
            colors: [Colors.neonCyan, Colors.neonCyan.opacity(0.6)],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )

        static let cardGradient = LinearGradient(
            colors: [Colors.cardBackground, Colors.cardBackground.opacity(0.8)],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
    }

    // MARK: - Fonts
    enum Fonts {
        static func hero(_ size: CGFloat = FontSize.hero) -> Font {
            .system(size: size, weight: .black, design: .rounded)
        }

        static func title(_ size: CGFloat = FontSize.title) -> Font {
            .system(size: size, weight: .bold, design: .rounded)
        }

        static func subtitle(_ size: CGFloat = FontSize.subtitle) -> Font {
            .system(size: size, weight: .semibold, design: .rounded)
        }

        static func body(_ size: CGFloat = FontSize.body) -> Font {
            .system(size: size, weight: .medium, design: .default)
        }

        static func caption(_ size: CGFloat = FontSize.caption) -> Font {
            .system(size: size, weight: .regular, design: .default)
        }

        static func metric(_ size: CGFloat = FontSize.metric) -> Font {
            .system(size: size, weight: .bold, design: .monospaced)
        }

        static func metricSmall(_ size: CGFloat = FontSize.metricSmall) -> Font {
            .system(size: size, weight: .semibold, design: .monospaced)
        }
    }

    // MARK: - Shadows
    enum Shadows {
        static func neonGlow(color: Color, radius: CGFloat = 12) -> some View {
            EmptyView()
                .shadow(color: color.opacity(0.5), radius: radius, x: 0, y: 0)
        }
    }

    // MARK: - Animation
    enum Animation {
        static let springy = SwiftUI.Animation.spring(response: 0.4, dampingFraction: 0.7)
        static let smooth = SwiftUI.Animation.easeInOut(duration: 0.3)
        static let slow = SwiftUI.Animation.easeInOut(duration: 0.6)
        static let bouncy = SwiftUI.Animation.spring(response: 0.5, dampingFraction: 0.6)
    }

    // MARK: - Corner Radius
    enum Radius {
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 16
        static let xlarge: CGFloat = 24
        static let full: CGFloat = 100
    }
}

// MARK: - Color Hex Extension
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

// MARK: - View Modifiers
struct GlassBackground: ViewModifier {
    var cornerRadius: CGFloat = Theme.Radius.large

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(Theme.Colors.cardBackground.opacity(0.7))
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
            )
    }
}

struct NeonBorder: ViewModifier {
    let color: Color
    var cornerRadius: CGFloat = Theme.Radius.large

    func body(content: Content) -> some View {
        content
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(color.opacity(0.5), lineWidth: 1)
            )
            .shadow(color: color.opacity(0.3), radius: 8, x: 0, y: 0)
    }
}

extension View {
    func glassBackground(cornerRadius: CGFloat = Theme.Radius.large) -> some View {
        modifier(GlassBackground(cornerRadius: cornerRadius))
    }

    func neonBorder(_ color: Color, cornerRadius: CGFloat = Theme.Radius.large) -> some View {
        modifier(NeonBorder(color: color, cornerRadius: cornerRadius))
    }
}
