import SwiftUI

struct EchoChip: View {
    enum Variant {
        case aiRecommend
        case userSaved
        case selected
        case neutral
    }

    var title: String
    var variant: Variant
    var systemImage: String?

    init(_ title: String, variant: Variant = .neutral, systemImage: String? = nil) {
        self.title = title
        self.variant = variant
        self.systemImage = systemImage
    }

    var body: some View {
        HStack(spacing: EchoDesignTokens.Spacing.xs) {
            if let systemImage {
                Image(systemName: systemImage)
            }

            Text(title)
        }
        .font(EchoDesignTokens.Font.caption.weight(.semibold))
        .foregroundStyle(foregroundColor)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(background)
        .clipShape(RoundedRectangle(cornerRadius: EchoDesignTokens.CornerRadius.chip, style: .continuous))
    }
}

private extension EchoChip {
    var foregroundColor: Color {
        switch variant {
        case .aiRecommend:
            EchoDesignTokens.Color.textPrimary
        case .userSaved:
            EchoDesignTokens.Color.warningOrange
        case .selected:
            EchoDesignTokens.Color.primaryPurple
        case .neutral:
            EchoDesignTokens.Color.textSecondary
        }
    }

    var background: Color {
        switch variant {
        case .aiRecommend:
            EchoDesignTokens.Color.lightGreen
        case .userSaved:
            EchoDesignTokens.Color.lightYellow
        case .selected:
            EchoDesignTokens.Color.lightPurple
        case .neutral:
            EchoDesignTokens.Color.neutralChipBackground
        }
    }
}
