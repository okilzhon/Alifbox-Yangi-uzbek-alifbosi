import Foundation

@main
struct Tests {
    static func main() {
        var c = Composer()
        func type(_ text:String) -> String {
            var result=""
            for ch in text {
                switch c.process(.text(String(ch))) {
                case .mark: break
                case .finish(let word,let pass):
                    result+=word
                    if pass {result.append(ch)}
                case .pass: result.append(ch)
                }
            }
            return result
        }
        for (text,expected) in [
            ("shahar o'z choy ", "şahar öz çoy "),
            ("O‘zbekiston uchun ", "Özbekiston uçun "),
            ("'tog' va tog' ", "'tog' va toğ "),
            ("shahaр sH CH4 1234 ", "shahaр sH CH4 1234 "),
            ("@shahar sh@ch.uz https://sh.uz/ch ", "@shahar sh@ch.uz https://sh.uz/ch "),
            ("Shahar, cho‘l! ", "Şahar, çöl! "),
            ("🙂sh ", "🙂ş ")
        ] {
            precondition(type(text)==expected)
            precondition(c.token.isEmpty)
        }
        _=type("sh")
        precondition(c.process(.backspace) == .mark("s"))
        precondition(c.process(.backspace) == .finish("",passKey:false))
        _=type("sh")
        precondition(c.process(.cancel) == .finish("sh",passKey:false))
        _=type("ch")
        precondition(c.process(.accept) == .finish("ç",passKey:true))
        precondition(c.process(.accept) == .pass)
        _=type("sh")
        precondition(c.process(.shortcut) == .finish("sh",passKey:true))
        let long=String(repeating:"sh",count:150)+" "
        precondition(type(long)==long)
        _=type("sh")
        c.reset()
        precondition(c.token.isEmpty)
        precondition(type("123456")=="123456" && c.token.isEmpty)
        print("PASS: 7 typing sequences, editing, accept, Escape, shortcuts, limit, session reset, numeric passthrough")
    }
}
