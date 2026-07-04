import SwiftUI

struct EchoCard<Content: View>: View {
    enum Variant {
        case hero
        case section
        case listItem
        case mini
        case bottomSheet
    }

    enum Tone {
        case neutral
        case purple
        case green
        case yellow
    }

    private let variant: Variant
    private let tone: Tone
    private let content: Content

    init(
        _ variant: Variant = .section,
        tone: Tone = .neutral,
        @ViewBuilder content: () -> Content
    ) {
        self.variant = variant
        self.tone = tone
        self.content = content()
    }

    init(
        type variant: Variant = .section,
        tone: Tone = .neutral,
        @ViewBuilder content: () -> Content
    ) {
        self.variant = variant
        self.tone = tone
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, minHeight: minHeight, alignment: .leading)
            .background(background)
            .clipShape(shape)
            .overlay {
                shape.stroke(borderColor, lineWidth: borderWidth)
            }
            .echoShadow(shadow)
    }
}

private extension EchoCard {
    var padding: EdgeInsets {
        switch variant {
        case .hero:
            EdgeInsets(
                top: EchoDesignTokens.Spacing.xl,
                leading: EchoDesignTokens.Spacing.xl,
                bottom: EchoDesignTokens.Spacing.xl,
                trailing: EchoDesignTokens.Spacing.xl
            )
        case .section:
            EdgeInsets(
                top: EchoDesignTokens.Spacing.lg,
                leading: EchoDesignTokens.Spacing.lg,
                bottom: EchoDesignTokens.Spacing.lg,
                trailing: EchoDesignTokens.Spacing.lg
            )
        case .listItem:
            EdgeInsets(top: 14, leading: 14, bottom: 14, trailing: 14)
        case .mini:
            EdgeInsets(
                top: EchoDesignTokens.Spacing.md,
                leading: EchoDesignTokens.Spacing.md,
                bottom: EchoDesignTokens.Spacing.md,
                trailing: EchoDesignTokens.Spacing.md
            )
        case .bottomSheet:
            EdgeInsets(
                top: EchoDesignTokens.Spacing.md,
                leading: EchoDesignTokens.Spacing.xxl,
                bottom: EchoDesignTokens.Spacing.xxl,
                trailing: EchoDesignTokens.Spacing.xxl
            )
        }
    }

    var minHeight: CGFloat? {
        switch variant {
        case .hero:
            180
        case .listItem:
            72
        case .mini:
            76
        case .bottomSheet:
            nil
        case .section:
            nil
        }
    }

    var background: Color {
        switch variant {
        case .mini:
            miniBackground
        default:
            EchoDesignTokens.Color.cardBackground
        }
    }

    var miniBackground: Color {
        switch tone {
        case .neutral:
            EchoDesignTokens.Color.cardBackground
        case .purple:
            EchoDesignTokens.Color.lightPurple
        case .green:
            EchoDesignTokens.Color.lightGreen
        case .yellow:
            EchoDesignTokens.Color.lightYellow
        }
    }

    var borderColor: Color {
        switch variant {
        case .listItem:
            EchoDesignTokens.Color.borderLight
        case .mini:
            Color.clear
        default:
            EchoDesignTokens.Color.borderSubtle
        }
    }

    var borderWidth: CGFloat {
        variant == .mini ? 0 : 1
    }

    var shadow: EchoShadow {
        switch variant {
        case .hero:
            EchoDesignTokens.Shadow.cardShadow
        case .section:
            EchoDesignTokens.Shadow.subtleCardShadow
        case .bottomSheet:
            EchoDesignTokens.Shadow.floatingShadow
        case .listItem, .mini:
            EchoShadow(x: 0, y: 2, blur: 10, color: Color(red: 91 / 255, green: 62 / 255, blue: 196 / 255).opacity(0.02))
        }
    }

    var shape: some InsettableShape {
        switch variant {
        case .hero:
            AnyInsettableShape(RoundedRectangle(cornerRadius: EchoDesignTokens.CornerRadius.hero, style: .continuous))
        case .section:
            AnyInsettableShape(RoundedRectangle(cornerRadius: EchoDesignTokens.CornerRadius.card, style: .continuous))
        case .listItem, .mini:
            AnyInsettableShape(RoundedRectangle(cornerRadius: EchoDesignTokens.CornerRadius.smallCard, style: .continuous))
        case .bottomSheet:
            AnyInsettableShape(
                UnevenRoundedRectangle(
                    topLeadingRadius: EchoDesignTokens.CornerRadius.sheet,
                    bottomLeadingRadius: 0,
                    bottomTrailingRadius: 0,
                    topTrailingRadius: EchoDesignTokens.CornerRadius.sheet,
                    style: .continuous
                )
            )
        }
    }
}

private struct AnyInsettableShape: InsettableShape {
    private let makePath: @Sendable (CGRect) -> Path
    private let makeInset: @Sendable (CGFloat) -> AnyInsettableShape

    init<S: InsettableShape>(_ shape: S) {
        makePath = { rect in shape.path(in: rect) }
        makeInset = { amount in AnyInsettableShape(shape.inset(by: amount)) }
    }

    func path(in rect: CGRect) -> Path {
        makePath(rect)
    }

    func inset(by amount: CGFloat) -> AnyInsettableShape {
        makeInset(amount)
    }
}
