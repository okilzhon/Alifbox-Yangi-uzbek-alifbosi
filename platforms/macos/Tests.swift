import AppKit

private struct Fixture: Decodable {
    struct Side: Decodable { let text: String; let ranges: [[Int]] }
    let id: String
    let from: String
    let source: Side
    let output: Side
    let warnings: [String]
    let protected: [[Int]]
}
private func check(_ ok: Bool, _ name: String) {
    if !ok {
        FileHandle.standardError.write(Data("FAILED: \(name)\n".utf8))
        exit(1)
    }
}
func runTests() throws {
    let lines = try String(contentsOfFile: CommandLine.arguments[1], encoding:.utf8).split(separator:"\n")
    check(lines.count >= 34,"corpus size")
    for line in lines {
        let f = try JSONDecoder().decode(Fixture.self,from:Data(line.utf8))
        guard let result = Engine.convert(f.source.text,reverse:f.from.hasSuffix("2026"),protected:f.protected) else {check(false,f.id);return}
        check(result.text.utf8.elementsEqual(f.output.text.utf8),f.id+" text")
        check(result.warnings.map{$0.code} == f.warnings,f.id+" warnings")
        check(result.warnings.map{$0.sourceRange} == f.source.ranges,f.id+" source")
        check(result.warnings.map{$0.outputRange} == f.output.ranges,f.id+" output")
    }
    print("Swift → Rust corpus: \(lines.count)/\(lines.count)")
    check(Engine.convert("🙂",protected:[[1,2]]) == nil,"invalid range")
    let ui = ConverterWindow()
    let input = ui.input
    ui.window.makeFirstResponder(input)
    ui.window.contentView!.layoutSubtreeIfNeeded()
    func type(_ text: String) {
        for c in text {input.insertText(String(c),replacementRange:input.selectedRange())}
    }
    func reset() {ui.erase()}
    type("s")
    check(ui.output.string == "s","first key")
    type("h")
    check(ui.output.string == "ş","digraph preview")
    input.deleteBackward(nil)
    check(ui.output.string == "s","backspace")
    type("hahar")
    check(input.string == "shahar" && ui.output.string == "şahar","preserve input")
    input.setSelectedRange(NSRange(location:0,length:2))
    type("ch")
    check(ui.output.string == "çahar","selection edit")
    reset()
    type("O‘zbekiston uchun G'isht va cho‘l")
    check(ui.output.string == "Özbekiston uçun Ğişt va çöl","live conversion")
    ui.switchDirection()
    check(ui.output.string == "Oʻzbekiston uchun Gʻisht va choʻl","reverse")
    ui.undoDirection()
    check(input.string == "O‘zbekiston uchun G'isht va cho‘l","restore")
    reset()
    type("🙂sh sH")
    check(ui.last?.warnings.first?.outputRange == [4,6],"UTF-16 highlight")
    reset()
    print("Preview, backspace, selection, reverse, restore, UTF-16 OK")
    ui.direct.state = .on
    ui.updateMode()
    type("Shahar")
    check(input.string == "Shahar","uncommitted word")
    RunLoop.current.run(until:Date(timeIntervalSinceNow:0.05))
    type(" ")
    check(input.string == "Şahar ","space commit")
    check(input.selectedRange().location == 6,"caret")
    RunLoop.current.run(until:Date(timeIntervalSinceNow:0.05))
    input.undoManager?.undo()
    check(input.string == "Shahar","undo automatic replacement")
    reset()
    type("O'zbekiston uchun")
    input.insertNewline(nil)
    check(input.string == "Özbekiston uçun\n","newline commit")
    type("shahaр sH https://example.org/shahar ")
    check(input.string.hasSuffix("shahaр sH https://example.org/shahar "),"mixed script, case and URL")
    reset()
    type("'tog' va tog' ")
    check(input.string == "'tog' va toğ ","quote reset")
    reset()
    input.setMarkedText("sh",selectedRange:NSRange(location:2,length:0),replacementRange:input.selectedRange())
    check(input.hasMarkedText() && input.string == "sh","IME composition")
    input.insertText("sh",replacementRange:NSRange(location:NSNotFound,length:0))
    type(" ")
    check(input.string == "ş ","IME commit")
    reset()
    input.insertText(String(repeating:"sh ",count:10000),replacementRange:input.selectedRange())
    reset()
    type("choy")
    RunLoop.current.run(until:Date(timeIntervalSinceNow:0.2))
    check(ui.output.string == "çoy","stale result")
    print("Space, caret, undo, newline, protected tokens, quotes, IME, rapid edits OK")
    reset()
    ui.direct.state = .off
    ui.updateMode()
    type("O‘zbekiston — boy tarix, go‘zal tabiat va mehmondo‘st insonlar yurti.\n\nHar bir shahar o‘ziga xos jozibaga ega.")
    let view = ui.window.contentView!
    ui.window.displayIfNeeded()
    view.layoutSubtreeIfNeeded()
    check(input.visibleRect.width > 240 && ui.output.visibleRect.width > 240,"pane layout")
    if let rep = view.bitmapImageRepForCachingDisplay(in:view.bounds) {
        view.cacheDisplay(in:view.bounds,to:rep)
        try rep.representation(using:.png,properties:[:])?.write(to:URL(fileURLWithPath:CommandLine.arguments[2]))
    }
}
