import SwiftUI

// MARK: - HIIT Design System
enum Theme {

    // MARK: - Colors
    enum Colors {
        // Backgrounds
        static let background = Color(hex: "0A0A0F")
        static let backgroundSecondary = Color(hex: "1A1A2E")
        static let cardBackground = Color(hex: "16162A")
        static let surfaceLight = Color.white.opacity(0.06)

        // Accent Colors (per workout type)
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

        static let purpleGlow = LinearGradient(
            colors: [Colors.neonPurple, Colors.neonPurple.opacity(0.6)],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )

        static let greenGlow = LinearGradient(
            colors: [Colors.neonGreen, Colors.neonGreen.opacity(0.6)],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )

        static let fireGradient = LinearGradient(
            colors: [Colors.neonOrange, Colors.neonRed, Colors.neonPink],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )

        static let iceGradient = LinearGradient(
            colors: [Colors.neonCyan, Colors.neonPurple],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )

        static let cardGradient = LinearGradient(
            colors: [Colors.cardBackground, Colors.cardBackground.opacity(0.8)],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
    }

    // MARK: - Fonts
    enum Fonts {
        static func hero(_ size: CGFloat = 48) -> Font {
            .system(size: size, weight: .black, design: .rounded)
        }

        static func title(_ size: CGFloat = 24) -> Font {
            .system(size: size, weight: .bold, design: .rounded)
        }

        static func subtitle(_ size: CGFloat = 18) -> Font {
            .system(size: size, weight: .semibold, design: .rounded)
        }

        static func body(_ size: CGFloat = 16) -> Font {
            .system(size: size, weight: .medium, design: .default)
        }

        static func caption(_ size: CGFloat = 12) -> Font {
            .system(size: size, weight: .regular, design: .default)
        }

        static func metric(_ size: CGFloat = 32) -> Font {
            .system(size: size, weight: .bold, design: .monospaced)
        }

        static func metricSmall(_ size: CGFloat = 20) -> Font {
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
