import SwiftUI

enum FredColor {
    static let ink = Color(red: 0.06, green: 0.13, blue: 0.20)
    static let cloud = Color(red: 0.96, green: 0.98, blue: 1.00)
    static let mist = Color(red: 0.92, green: 0.95, blue: 0.99)
    static let sky = Color(red: 0.44, green: 0.84, blue: 1.00)
    static let mint = Color(red: 0.49, green: 0.85, blue: 0.34)
    static let sun = Color(red: 1.00, green: 0.88, blue: 0.42)
    static let violet = Color(red: 0.43, green: 0.39, blue: 1.00)
    static let lavender = Color(red: 0.71, green: 0.58, blue: 0.95)
    static let grape = Color(red: 0.48, green: 0.24, blue: 0.86)
    static let coral = Color(red: 1.00, green: 0.47, blue: 0.38)
    static let amber = Color(red: 1.00, green: 0.74, blue: 0.30)
    static let cardGrey = Color(red: 0.67, green: 0.71, blue: 0.76)
    static let textSecondary = Color(red: 0.35, green: 0.40, blue: 0.48)
    static let pathLine = Color(red: 0.70, green: 0.55, blue: 0.94)
}

enum FredSpacing {
    static let small: CGFloat = 8
    static let medium: CGFloat = 14
    static let large: CGFloat = 20
    static let xLarge: CGFloat = 28
}

extension View {
    func fredCard(radius: CGFloat = 28) -> some View {
        padding(FredSpacing.large)
            .background(.white, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .shadow(color: FredColor.ink.opacity(0.08), radius: 18, x: 0, y: 10)
    }
}

struct FredPressableButtonStyle: ButtonStyle {
    var pressedScale: CGFloat = 0.95
    var pressedOffset: CGFloat = 5

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? pressedScale : 1)
            .offset(y: configuration.isPressed ? pressedOffset : 0)
            .animation(.spring(response: 0.22, dampingFraction: 0.68), value: configuration.isPressed)
    }
}
