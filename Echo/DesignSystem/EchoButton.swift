import SwiftUI

struct EchoButton: View {
    enum Variant {
        case primary
        case secondary
        case ghost
        case disabled
    }

    private let title: String
    private let systemImage: String?
    private let variant: Variant
    private let action: () -> Void

    init(
        _ title: String,
        systemImage: String? = nil,
        variant: Variant = .primary,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.variant = variant
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: EchoDesignTokens.Spacing.sm) {
                if let systemImage {
                    Image(systemName: systemImage)
                }

                Text(title)
            }
            .font(EchoDesignTokens.Font.button)
            .foregroundStyle(foregroundColor)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: EchoDesignTokens.CornerRadius.smallCard, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(variant == .disabled)
        .opacity(variant == .disabled ? 0.82 : 1)
    }
}

private extension EchoButton {
    var foregroundColor: Color {
        switch variant {
        case .primary:
            .white
        case .secondary, .ghost:
            EchoDesignTokens.Color.primaryPurple
        case .disabled:
            EchoDesignTokens.Color.disabledText
        }
    }

    var background: Color {
        switch variant {
        case .primary:
            EchoDesignTokens.Color.primaryPurple
        case .secondary:
            EchoDesignTokens.Color.lightPurple
        case .ghost:
            .clear
        case .disabled:
            EchoDesignTokens.Color.disabledBackground
        }
    }
}
