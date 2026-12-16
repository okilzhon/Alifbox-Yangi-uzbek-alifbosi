import Foundation

@main
struct Check {
    static func main() {
        for (source, expected) in [("choy", "çoy"), ("shahar", "şahar"), ("G‘isht", "Ğişt"),
                                   ("O‘zbekiston", "Özbekiston"), ("CHIROYLI!", "ÇIROYLI!"),
                                   ("sH", "sH"), ("https://sh.uz/ch", "https://sh.uz/ch"),
                                   ("@shahar", "@shahar"), ("sh@ch.uz", "sh@ch.uz")] {
            var c = Composer()
            for key in source { _ = c.process(.text(String(key))) }
            precondition(c.process(.text(" ")) == .finish(expected + " ", passKey: false), source)
            precondition(c.token.isEmpty)
        }
        var state = Composer()
        for key in "chox" { _ = state.process(.text(String(key))) }
        precondition(state.process(.backspace) == .mark("cho"))
        precondition(state.process(.text("y")) == .mark("choy"))
        precondition(state.process(.cancel) == .finish("choy", passKey: false))
        _ = state.process(.text("s"))
        state.reset()
        precondition(state.process(.text("h")) == .mark("h"))
        precondition(state.process(.text("1")) == .finish("h", passKey: true))
        precondition(state.process(.text("s")) == .pass)
        precondition(state.process(.text(" ")) == .pass)
        for _ in 0..<256 { _ = state.process(.text("a")) }
        precondition(state.process(.text("z")) == .finish(String(repeating: "a",count:256), passKey:true))
        var keyboard = TypingSession()
        let a = UUID(), b = UUID()
        var committed = "", marked = ""
        func press(_ key: String, expected: String) {
            for edit in keyboard.type(key, in: a, enabled: true) {
                switch edit {
                case .mark(let text): marked = text
                case .unmark: committed += marked; marked = ""
                case .insert(let text): committed += text
                case .delete: committed.removeLast()
                }
            }
            precondition(committed + marked == expected, "Unexpected result after " + key)
        }
        for (key, text) in [("c","c"),("h","ch"),("o","cho"),("x","chox"),("⌫","cho"),
                            ("y","choy"),(" ","çoy "),("sh","çoy sh"),(" ","çoy ş "),
                            ("ch","çoy ş ch"),("\n","çoy ş ç\n"),("\n","çoy ş ç\n\n")] {
            press(key, expected: text)
        }
        _ = keyboard.type("s", in: a, enabled: true)
        precondition(keyboard.type("h", in: b, enabled: true) == [.mark("h")])
        precondition(keyboard.finish(in: b) == [.unmark])
        for c in "choy 1234 " {
            precondition(keyboard.type(String(c), in: a, enabled: false) == [.insert(String(c))])
        }
        precondition(keyboard.type("⌫", in: a, enabled: false) == [.delete])
        print("Keyboard edit sequence, document isolation and literal mode OK")
        print("9 word cases, backspace, cancel, reset, numeric bypass and length limit OK")
    }
}
