import SwiftUI

enum EchoDesignTokens {
    enum Color {
        static let primaryPurple = SwiftUI.Color(hex: 0x6D3DF5)
        static let lightPurple = SwiftUI.Color(hex: 0xF2ECFF)
        static let mintGreen = SwiftUI.Color(hex: 0x72E6A3)
        static let lightGreen = SwiftUI.Color(hex: 0xEEFFF5)
        static let limeYellow = SwiftUI.Color(hex: 0xF6E85F)
        static let lightYellow = SwiftUI.Color(hex: 0xFFF9D8)
        static let warningOrange = SwiftUI.Color(hex: 0xFFB25C)
        static let pageBackground = SwiftUI.Color(hex: 0xF8F7FC)
        static let cardBackground = SwiftUI.Color(hex: 0xFFFFFF)
        static let borderSubtle = SwiftUI.Color(hex: 0xECE8F5)
        static let borderLight = SwiftUI.Color(hex: 0xEFEAF7)
        static let textPrimary = SwiftUI.Color(hex: 0x201A2D)
        static let textSecondary = SwiftUI.Color(hex: 0x6E687A)
        static let textTertiary = SwiftUI.Color(hex: 0xA29AAE)

        static let disabledBackground = SwiftUI.Color(hex: 0xEEEAF4)
        static let disabledText = SwiftUI.Color(hex: 0xB5ADBF)
        static let neutralChipBackground = SwiftUI.Color(hex: 0xF4F1F8)
    }

    enum CornerRadius {
        static let chip: CGFloat = 12
        static let smallCard: CGFloat = 16
        static let card: CGFloat = 20
        static let hero: CGFloat = 24
        static let sheet: CGFloat = 28
    }

    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 20
        static let xxl: CGFloat = 24
    }

    enum Shadow {
        static let cardShadow = EchoShadow(
            x: 0,
            y: 8,
            blur: 24,
            color: SwiftUI.Color(red: 91 / 255, green: 62 / 255, blue: 196 / 255).opacity(0.06)
        )

        static let subtleCardShadow = EchoShadow(
            x: 0,
            y: 8,
            blur: 24,
            color: SwiftUI.Color(red: 91 / 255, green: 62 / 255, blue: 196 / 255).opacity(0.04)
        )

        static let floatingShadow = EchoShadow(
            x: 0,
            y: 16,
            blur: 40,
            color: SwiftUI.Color(red: 91 / 255, green: 62 / 255, blue: 196 / 255).opacity(0.14)
        )
    }

    enum Font {
        static let pageTitle = SwiftUI.Font.system(size: 34, weight: .bold, design: .rounded)
        static let sectionTitle = SwiftUI.Font.system(size: 20, weight: .semibold, design: .rounded)
        static let body = SwiftUI.Font.system(size: 16, weight: .regular, design: .default)
        static let englishScript = SwiftUI.Font.system(size: 17, weight: .regular, design: .default)
        static let caption = SwiftUI.Font.system(size: 13, weight: .regular, design: .default)
        static let button = SwiftUI.Font.system(size: 17, weight: .semibold, design: .rounded)
        static let number = SwiftUI.Font.system(size: 28, weight: .bold, design: .rounded)
    }
}

struct EchoShadow {
    var x: CGFloat
    var y: CGFloat
    var blur: CGFloat
    var color: SwiftUI.Color
}

extension View {
    func echoShadow(_ shadow: EchoShadow) -> some View {
        self.shadow(color: shadow.color, radius: shadow.blur / 2, x: shadow.x, y: shadow.y)
    }
}

private extension SwiftUI.Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
