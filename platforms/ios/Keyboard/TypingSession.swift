import Foundation

// No API to read the document. Only the token marked by this keyboard is editable.
struct TypingSession {
    enum Edit: Equatable {
        case insert(String), mark(String), unmark, delete
    }
    private var composer = Composer()
    private var document: UUID?

    mutating func reset() {
        composer.reset()
        document = nil
    }

    mutating func finish(in id: UUID) -> [Edit] {
        defer { reset() }
        return document == id && !composer.token.isEmpty ? [.unmark] : []
    }

    mutating func type(_ text: String, in id: UUID, enabled: Bool) -> [Edit] {
        if document != id { reset(); document = id }
        let erase = text == "⌫"
        guard enabled else {
            return finish(in: id) + [erase ? .delete : .insert(text)]
        }
        var edits: [Edit] = []
        for character in text {
            // Return converts the word, then the line break or the field action follows.
            let action = composer.process(erase ? .backspace : character == "\n" ? .accept : .text(String(character)))
            switch action {
            case .pass: edits.append(erase ? .delete : .insert(String(character)))
            case .mark(let word): edits.append(.mark(word))
            case .finish(let word, let pass):
                edits += [.mark(word), .unmark]
                if pass { edits.append(.insert(String(character))) }
            }
        }
        return edits
    }
}
