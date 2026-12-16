import AppKit

// Only this application's plain-text editor can trigger an inline conversion.
final class Editor: NSTextView {
    var commitsWords = false

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        if string.isEmpty && !hasMarkedText() {
            let attributes: [NSAttributedString.Key: Any] = [
                .font: font ?? NSFont.systemFont(ofSize: 20),
                .foregroundColor: NSColor.placeholderTextColor
            ]
            ("Matn yozing yoki joylang…" as NSString).draw(
                at: NSPoint(x: textContainerInset.width + 5, y: textContainerInset.height),
                withAttributes: attributes)
        }
    }

    private func commit(_ separator: String, replacing range: NSRange) -> Bool {
        guard commitsWords, !hasMarkedText(), isEditable,
              selectedRange().length == 0,
              range.location == NSNotFound || range == selectedRange(),
              separator == " " || separator == "\n" else { return false }
        let raw = string as NSString
        let end = selectedRange().location
        guard end > 0, end <= raw.length else { return false }
        // Never split a word when typing in the middle of existing text.
        if end < raw.length, !raw.substring(from: end).prefix(1).allSatisfy({ $0.isWhitespace }) { return false }
        let line = raw.lineRange(for: NSRange(location: end, length: 0))
        let length = end - line.location
        guard length > 0, length <= 8192 else { return false }
        let prefix = raw.substring(with: NSRange(location: line.location, length: length))
        let word = String(prefix.reversed().prefix(while: { !$0.isWhitespace }).reversed())
        guard !word.isEmpty, let result = Engine.convert(prefix) else { return false }
        let start = length - word.utf16.count
        guard !result.warnings.contains(where: { $0.sourceRange[1] > start }) else { return false }
        let converted = String(result.text.reversed().prefix(while: { !$0.isWhitespace }).reversed())
        guard !converted.isEmpty, converted != word else { return false }
        let replace = NSRange(location: line.location + start, length: length - start)
        breakUndoCoalescing()
        super.insertText(converted + separator, replacementRange: replace)
        breakUndoCoalescing()
        return true
    }

    override func insertText(_ string: Any, replacementRange range: NSRange) {
        if let value = string as? String, commit(value, replacing: range) { return }
        super.insertText(string, replacementRange: range)
    }

    override func insertNewline(_ sender: Any?) {
        if !commit("\n", replacing: selectedRange()) { super.insertNewline(sender) }
    }
}

func configureText(_ text: NSTextView, label: String, editable: Bool) -> NSScrollView {
    let scroll = NSScrollView()
    scroll.hasVerticalScroller = true
    scroll.autohidesScrollers = true
    scroll.drawsBackground = false
    text.isRichText = false
    text.importsGraphics = false
    text.isEditable = editable
    text.isSelectable = true
    text.isAutomaticQuoteSubstitutionEnabled = false
    text.isAutomaticDashSubstitutionEnabled = false
    text.isAutomaticTextReplacementEnabled = false
    text.isAutomaticSpellingCorrectionEnabled = false
    text.isContinuousSpellCheckingEnabled = false
    text.isGrammarCheckingEnabled = false
    text.isAutomaticDataDetectionEnabled = false
    text.isAutomaticLinkDetectionEnabled = false
    text.isAutomaticTextCompletionEnabled = false
    if #available(macOS 15, *) { text.writingToolsBehavior = .none }
    text.allowsUndo = editable
    text.drawsBackground = false
    text.textColor = .labelColor
    text.font = .systemFont(ofSize: 20)
    text.textContainerInset = NSSize(width: 15,height: 14)
    text.isHorizontallyResizable = false
    text.isVerticallyResizable = true
    text.autoresizingMask = [.width]
    text.maxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
    text.textContainer?.widthTracksTextView = true
    text.textContainer?.containerSize = NSSize(width: 400, height: CGFloat.greatestFiniteMagnitude)
    text.setAccessibilityLabel(label)
    scroll.documentView = text
    return scroll
}
