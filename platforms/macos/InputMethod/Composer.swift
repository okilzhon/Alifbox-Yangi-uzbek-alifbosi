import Foundation

// Only the current marked token belongs to the input method.
// No surrounding text, file, pasteboard or cross-client history.
struct Composer {
    private(set) var token = ""
    private var skipping = false
    static let limit = 256
    enum Action: Equatable {
        case pass
        case mark(String)
        case finish(String, passKey:Bool)
    }
    enum Key {
        case text(String), backspace, accept, cancel, boundary, shortcut
    }
    mutating func reset() {
        token = ""
        skipping = false
    }
    mutating func finish(convert:Bool,pass:Bool) -> Action {
        defer { reset() }
        guard !token.isEmpty else { return .pass }
        if convert, let result = Engine.convert(token), result.warnings.isEmpty {
            return .finish(result.text,passKey:pass)
        }
        return .finish(token,passKey:pass)
    }
    mutating func process(_ key:Key) -> Action {
        switch key {
        case .backspace:
            guard !token.isEmpty else {return .pass}
            token.removeLast()
            return token.isEmpty ? .finish("",passKey:false) : .mark(token)
        case .cancel: return finish(convert:false,pass:false)
        case .shortcut: return finish(convert:false,pass:true)
        case .boundary: return finish(convert:true,pass:true)
        // Enter converts the word and still reaches the app, so one press sends it.
        case .accept: return finish(convert:true,pass:true)
        case .text(let value):
            guard value.count == 1 else {return finish(convert:false,pass:true)}
            if value.allSatisfy({$0.isWhitespace}) {
                guard case let .finish(word,_) = finish(convert:true,pass:false) else {return .pass}
                return .finish(word + value,passKey:false)
            }
            guard !skipping else {return .pass}
            // Do not retain numeric input in a composition or pass it to Rust.
            if value.allSatisfy({$0.isNumber}) {
                let action=finish(convert:false,pass:true)
                skipping=true
                return action
            }
            guard token.utf16.count + value.utf16.count <= Self.limit else {
                let action=finish(convert:false,pass:true)
                skipping=true
                return action
            }
            token.append(value)
            return .mark(token)
        }
    }
}
