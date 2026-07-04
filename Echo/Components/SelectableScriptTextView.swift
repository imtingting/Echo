import SwiftUI
import UIKit

struct ScriptHighlightSet: Equatable {
    var recommended: [String]
    var saved: [String]
    var selected: String?
}

struct SelectableScriptTextView: UIViewRepresentable {
    var text: String
    var highlights: ScriptHighlightSet
    @Binding var dynamicHeight: CGFloat
    var onSelectExpression: (String) -> Void

    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        textView.delegate = context.coordinator
        textView.isEditable = false
        textView.isSelectable = true
        textView.isScrollEnabled = false
        textView.backgroundColor = .clear
        textView.textContainerInset = .zero
        textView.textContainer.lineFragmentPadding = 0
        textView.textContainer.lineBreakMode = .byWordWrapping
        textView.textContainer.widthTracksTextView = true
        textView.adjustsFontForContentSizeCategory = true
        textView.dataDetectorTypes = []
        textView.textDragInteraction?.isEnabled = false
        textView.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        textView.setContentHuggingPriority(.defaultLow, for: .horizontal)
        return textView
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UITextView, context: Context) -> CGSize? {
        let width = proposal.width ?? 320
        let fittingSize = CGSize(width: width, height: .greatestFiniteMagnitude)
        let height = uiView.sizeThatFits(fittingSize).height
        return CGSize(width: width, height: max(1, height))
    }

    func updateUIView(_ textView: UITextView, context: Context) {
        context.coordinator.parent = self
        let signature = context.coordinator.signature(for: text, highlights: highlights)

        if context.coordinator.renderedSignature != signature {
            context.coordinator.isRendering = true
            textView.attributedText = attributedText()
            textView.selectedRange = NSRange(location: NSNotFound, length: 0)
            context.coordinator.renderedSignature = signature
            context.coordinator.isRendering = false
        }

        updateHeight(for: textView)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    private func updateHeight(for textView: UITextView) {
        DispatchQueue.main.async {
            let width = max(1, textView.bounds.width)
            let fittingSize = CGSize(width: width, height: .greatestFiniteMagnitude)
            let height = textView.sizeThatFits(fittingSize).height
            if height > 0, abs(dynamicHeight - height) > 1 {
                dynamicHeight = height
            }
        }
    }

    private func attributedText() -> NSAttributedString {
        let attributed = NSMutableAttributedString(
            string: text,
            attributes: [
                .font: UIFont.preferredFont(forTextStyle: .body),
                .foregroundColor: UIColor(Color.echoText),
                .paragraphStyle: paragraphStyle
            ]
        )

        applyHighlights(highlights.recommended, to: attributed, style: .recommended)
        applyHighlights(highlights.saved, to: attributed, style: .saved)

        if let selected = highlights.selected {
            applyHighlights([selected], to: attributed, style: .selected)
        }

        return attributed
    }

    private var paragraphStyle: NSParagraphStyle {
        let style = NSMutableParagraphStyle()
        style.lineSpacing = 5
        return style
    }

    private func applyHighlights(_ expressions: [String], to attributed: NSMutableAttributedString, style: HighlightStyle) {
        for expression in expressions.sorted(by: { $0.count > $1.count }) {
            let key = expression.dictionaryLookupKey
            guard !key.isEmpty else { continue }

            for range in ranges(of: key, in: text) {
                attributed.addAttributes(style.attributes, range: range)
            }
        }
    }

    private func ranges(of expression: String, in text: String) -> [NSRange] {
        let pattern = #"(?i)(?<![A-Za-z])"# + NSRegularExpression.escapedPattern(for: expression) + #"(?![A-Za-z])"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return []
        }

        return regex.matches(in: text, range: NSRange(text.startIndex..., in: text)).map(\.range)
    }

    final class Coordinator: NSObject, UITextViewDelegate {
        var parent: SelectableScriptTextView
        var renderedSignature = ""
        var isRendering = false
        private var lastSelectedExpression = ""
        private var pendingSelectionWorkItem: DispatchWorkItem?

        init(parent: SelectableScriptTextView) {
            self.parent = parent
        }

        func textViewDidChangeSelection(_ textView: UITextView) {
            guard !isRendering else { return }

            let range = textView.selectedRange
            guard range.location != NSNotFound, range.length > 0 else { return }
            guard let textRange = Range(range, in: textView.text) else { return }

            let expression = String(textView.text[textRange]).dictionaryLookupKey
            guard expression.isLookupEligibleExpression else { return }
            guard expression != lastSelectedExpression else { return }

            pendingSelectionWorkItem?.cancel()
            let workItem = DispatchWorkItem { [weak self] in
                guard let self, expression != self.lastSelectedExpression else { return }

                self.lastSelectedExpression = expression
                self.parent.onSelectExpression(expression)
            }
            pendingSelectionWorkItem = workItem
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35, execute: workItem)
        }

        func signature(for text: String, highlights: ScriptHighlightSet) -> String {
            [
                text,
                highlights.recommended.map(\.dictionaryLookupKey).sorted().joined(separator: "|"),
                highlights.saved.map(\.dictionaryLookupKey).sorted().joined(separator: "|"),
                highlights.selected?.dictionaryLookupKey ?? ""
            ].joined(separator: "\n---\n")
        }
    }
}

private enum HighlightStyle {
    case recommended
    case saved
    case selected

    var attributes: [NSAttributedString.Key: Any] {
        switch self {
        case .recommended:
            return [
                .backgroundColor: UIColor.systemGreen.withAlphaComponent(0.12),
                .underlineColor: UIColor.systemGreen.withAlphaComponent(0.72),
                .underlineStyle: NSUnderlineStyle.single.rawValue
            ]
        case .saved:
            return [
                .backgroundColor: UIColor.systemOrange.withAlphaComponent(0.18),
                .underlineColor: UIColor.systemOrange,
                .underlineStyle: NSUnderlineStyle.thick.rawValue
            ]
        case .selected:
            return [
                .backgroundColor: UIColor(Color.echoPurple).withAlphaComponent(0.22),
                .underlineColor: UIColor(Color.echoPurple),
                .underlineStyle: NSUnderlineStyle.thick.rawValue
            ]
        }
    }
}
