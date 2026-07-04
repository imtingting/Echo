import SwiftUI

struct EchoDesignSystemPreview: View {
    private let colors: [(String, Color)] = [
        ("primaryPurple", EchoDesignTokens.Color.primaryPurple),
        ("lightPurple", EchoDesignTokens.Color.lightPurple),
        ("mintGreen", EchoDesignTokens.Color.mintGreen),
        ("lightGreen", EchoDesignTokens.Color.lightGreen),
        ("limeYellow", EchoDesignTokens.Color.limeYellow),
        ("lightYellow", EchoDesignTokens.Color.lightYellow),
        ("warningOrange", EchoDesignTokens.Color.warningOrange),
        ("pageBackground", EchoDesignTokens.Color.pageBackground),
        ("cardBackground", EchoDesignTokens.Color.cardBackground),
        ("borderSubtle", EchoDesignTokens.Color.borderSubtle),
        ("borderLight", EchoDesignTokens.Color.borderLight),
        ("textPrimary", EchoDesignTokens.Color.textPrimary),
        ("textSecondary", EchoDesignTokens.Color.textSecondary),
        ("textTertiary", EchoDesignTokens.Color.textTertiary)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: EchoDesignTokens.Spacing.xxl) {
                header
                colorSwatches
                typography
                cards
                buttons
                chips
                exampleJournalCard
                exampleVocabularyCard
                exampleReviewCard
            }
            .padding(EchoDesignTokens.Spacing.xxl)
        }
        .background(EchoDesignTokens.Color.pageBackground)
    }
}

private extension EchoDesignSystemPreview {
    var header: some View {
        VStack(alignment: .leading, spacing: EchoDesignTokens.Spacing.sm) {
            Text("Echo Design System")
                .font(EchoDesignTokens.Font.pageTitle)
                .foregroundStyle(EchoDesignTokens.Color.textPrimary)

            Text("基础视觉变量、卡片、按钮和标签组件预览")
                .font(EchoDesignTokens.Font.body)
                .foregroundStyle(EchoDesignTokens.Color.textSecondary)
        }
    }

    var colorSwatches: some View {
        previewSection("Colors") {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: EchoDesignTokens.Spacing.md)], spacing: EchoDesignTokens.Spacing.md) {
                ForEach(colors, id: \.0) { name, color in
                    EchoCard(.listItem) {
                        HStack(spacing: EchoDesignTokens.Spacing.md) {
                            RoundedRectangle(cornerRadius: EchoDesignTokens.CornerRadius.chip, style: .continuous)
                                .fill(color)
                                .frame(width: 42, height: 42)
                                .overlay {
                                    RoundedRectangle(cornerRadius: EchoDesignTokens.CornerRadius.chip, style: .continuous)
                                        .stroke(EchoDesignTokens.Color.borderLight)
                                }

                            Text(name)
                                .font(EchoDesignTokens.Font.caption)
                                .foregroundStyle(EchoDesignTokens.Color.textPrimary)
                        }
                    }
                }
            }
        }
    }

    var typography: some View {
        previewSection("Typography") {
            EchoCard(.section) {
                VStack(alignment: .leading, spacing: EchoDesignTokens.Spacing.md) {
                    fontSample("pageTitle", font: EchoDesignTokens.Font.pageTitle)
                    fontSample("sectionTitle", font: EchoDesignTokens.Font.sectionTitle)
                    fontSample("body", font: EchoDesignTokens.Font.body)
                    fontSample("englishScript", font: EchoDesignTokens.Font.englishScript)
                    fontSample("caption", font: EchoDesignTokens.Font.caption)
                    fontSample("button", font: EchoDesignTokens.Font.button)
                    fontSample("number", font: EchoDesignTokens.Font.number)
                }
            }
        }
    }

    var cards: some View {
        previewSection("EchoCard") {
            VStack(spacing: EchoDesignTokens.Spacing.lg) {
                EchoCard(.hero) {
                    VStack(alignment: .leading, spacing: EchoDesignTokens.Spacing.sm) {
                        Text("Hero Card")
                            .font(EchoDesignTokens.Font.sectionTitle)
                            .foregroundStyle(EchoDesignTokens.Color.textPrimary)
                        Text("用于录音波形卡、AI 英文脚本主卡和复习大卡片。")
                            .font(EchoDesignTokens.Font.body)
                            .foregroundStyle(EchoDesignTokens.Color.textSecondary)
                    }
                }

                EchoCard(.section) {
                    cardLabel(title: "Section Card", subtitle: "用于中文原文、英文脚本和表达分组。")
                }

                EchoCard(.listItem) {
                    cardLabel(title: "List Item Card", subtitle: "用于时间轴、词汇列表和设置入口。")
                }

                HStack(spacing: EchoDesignTokens.Spacing.md) {
                    EchoCard(.mini, tone: .purple) {
                        miniContent(value: "32", title: "词汇")
                    }

                    EchoCard(.mini, tone: .green) {
                        miniContent(value: "8", title: "待复习")
                    }

                    EchoCard(.mini, tone: .yellow) {
                        miniContent(value: "7", title: "连续天数")
                    }
                }

                EchoCard(.bottomSheet) {
                    cardLabel(title: "Bottom Sheet Card", subtitle: "用于查词卡、AI 解释卡和确认操作。")
                }
            }
        }
    }

    var buttons: some View {
        previewSection("EchoButton") {
            VStack(spacing: EchoDesignTokens.Spacing.md) {
                EchoButton("Primary Button", systemImage: "sparkles", variant: .primary) {}
                EchoButton("Secondary Button", systemImage: "book", variant: .secondary) {}
                EchoButton("Ghost Button", systemImage: "arrow.clockwise", variant: .ghost) {}
                EchoButton("Disabled Button", systemImage: "lock", variant: .disabled) {}
            }
        }
    }

    var chips: some View {
        previewSection("EchoChip") {
            FlowLayout(spacing: EchoDesignTokens.Spacing.sm) {
                EchoChip("AI 推荐", variant: .aiRecommend, systemImage: "sparkles")
                EchoChip("已收藏", variant: .userSaved, systemImage: "star.fill")
                EchoChip("当前选中", variant: .selected, systemImage: "text.cursor")
                EchoChip("Neutral", variant: .neutral)
            }
        }
    }

    var exampleJournalCard: some View {
        previewSection("Example: 日记列表卡") {
            EchoCard(.listItem) {
                HStack(spacing: EchoDesignTokens.Spacing.md) {
                    VStack(alignment: .leading, spacing: EchoDesignTokens.Spacing.xs) {
                        Text("21:40")
                            .font(EchoDesignTokens.Font.caption)
                            .foregroundStyle(EchoDesignTokens.Color.textTertiary)

                        Text("突然的雷阵雨")
                            .font(EchoDesignTokens.Font.sectionTitle)
                            .foregroundStyle(EchoDesignTokens.Color.textPrimary)

                        Text("今天晚上突然下了雷阵雨，朋友说甚至下了冰雹...")
                            .font(EchoDesignTokens.Font.caption)
                            .foregroundStyle(EchoDesignTokens.Color.textSecondary)

                        Text("推荐 6 个表达 ›")
                            .font(EchoDesignTokens.Font.caption.weight(.semibold))
                            .foregroundStyle(EchoDesignTokens.Color.mintGreen)
                    }

                    Spacer()

                    RoundedRectangle(cornerRadius: EchoDesignTokens.CornerRadius.chip, style: .continuous)
                        .fill(EchoDesignTokens.Color.lightPurple)
                        .frame(width: 68, height: 68)
                        .overlay {
                            Image(systemName: "cloud.rain")
                                .foregroundStyle(EchoDesignTokens.Color.primaryPurple)
                        }
                }
            }
        }
    }

    var exampleVocabularyCard: some View {
        previewSection("Example: 词汇卡") {
            EchoCard(.section) {
                VStack(alignment: .leading, spacing: EchoDesignTokens.Spacing.sm) {
                    HStack {
                        Text("drained")
                            .font(EchoDesignTokens.Font.sectionTitle)
                            .foregroundStyle(EchoDesignTokens.Color.textPrimary)

                        EchoChip("自选", variant: .userSaved)

                        Spacer()

                        Image(systemName: "star.fill")
                            .foregroundStyle(EchoDesignTokens.Color.warningOrange)
                    }

                    Text("v. 使精力耗尽；使疲惫")
                        .font(EchoDesignTokens.Font.body)
                        .foregroundStyle(EchoDesignTokens.Color.textSecondary)

                    Text("By the time I got off work, I felt completely drained.")
                        .font(EchoDesignTokens.Font.englishScript)
                        .foregroundStyle(EchoDesignTokens.Color.textPrimary)
                }
            }
        }
    }

    var exampleReviewCard: some View {
        previewSection("Example: 复习卡") {
            EchoCard(.hero) {
                VStack(spacing: EchoDesignTokens.Spacing.lg) {
                    EchoChip("2 / 8", variant: .selected)

                    Text("drained")
                        .font(EchoDesignTokens.Font.number)
                        .foregroundStyle(EchoDesignTokens.Color.textPrimary)

                    Text("点击显示答案，按掌握程度复习")
                        .font(EchoDesignTokens.Font.body)
                        .foregroundStyle(EchoDesignTokens.Color.textSecondary)

                    EchoButton("显示答案", systemImage: "eye", variant: .primary) {}
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    func previewSection<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: EchoDesignTokens.Spacing.md) {
            Text(title)
                .font(EchoDesignTokens.Font.sectionTitle)
                .foregroundStyle(EchoDesignTokens.Color.textPrimary)

            content()
        }
    }

    func fontSample(_ name: String, font: Font) -> some View {
        HStack {
            Text(name)
                .font(EchoDesignTokens.Font.caption)
                .foregroundStyle(EchoDesignTokens.Color.textTertiary)
                .frame(width: 110, alignment: .leading)

            Text("Echo learns from every day.")
                .font(font)
                .foregroundStyle(EchoDesignTokens.Color.textPrimary)
        }
    }

    func cardLabel(title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: EchoDesignTokens.Spacing.xs) {
            Text(title)
                .font(EchoDesignTokens.Font.sectionTitle)
                .foregroundStyle(EchoDesignTokens.Color.textPrimary)

            Text(subtitle)
                .font(EchoDesignTokens.Font.body)
                .foregroundStyle(EchoDesignTokens.Color.textSecondary)
        }
    }

    func miniContent(value: String, title: String) -> some View {
        VStack(alignment: .leading, spacing: EchoDesignTokens.Spacing.xs) {
            Text(value)
                .font(EchoDesignTokens.Font.number)
                .foregroundStyle(EchoDesignTokens.Color.textPrimary)

            Text(title)
                .font(EchoDesignTokens.Font.caption)
                .foregroundStyle(EchoDesignTokens.Color.textSecondary)
        }
    }
}

private struct FlowLayout: Layout {
    var spacing: CGFloat

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout Void
    ) -> CGSize {
        let rows = rows(for: subviews, proposal: proposal)
        return rows.reduce(CGSize.zero) { size, row in
            CGSize(
                width: max(size.width, row.width),
                height: size.height + row.height + (size.height == 0 ? 0 : spacing)
            )
        }
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout Void
    ) {
        var y = bounds.minY

        for row in rows(for: subviews, proposal: proposal) {
            var x = bounds.minX
            for item in row.items {
                item.subview.place(
                    at: CGPoint(x: x, y: y),
                    proposal: ProposedViewSize(item.size)
                )
                x += item.size.width + spacing
            }
            y += row.height + spacing
        }
    }

    private func rows(for subviews: Subviews, proposal: ProposedViewSize) -> [Row] {
        let maxWidth = proposal.width ?? 320
        var rows: [Row] = []
        var current = Row()

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if current.width + size.width + (current.items.isEmpty ? 0 : spacing) > maxWidth,
               !current.items.isEmpty {
                rows.append(current)
                current = Row()
            }

            current.append(subview: subview, size: size, spacing: spacing)
        }

        if !current.items.isEmpty {
            rows.append(current)
        }

        return rows
    }

    private struct Row {
        var items: [Item] = []
        var width: CGFloat = 0
        var height: CGFloat = 0

        mutating func append(subview: LayoutSubview, size: CGSize, spacing: CGFloat) {
            width += size.width + (items.isEmpty ? 0 : spacing)
            height = max(height, size.height)
            items.append(Item(subview: subview, size: size))
        }
    }

    private struct Item {
        var subview: LayoutSubview
        var size: CGSize
    }
}

struct EchoDesignSystemPreview_Previews: PreviewProvider {
    static var previews: some View {
        EchoDesignSystemPreview()
    }
}
