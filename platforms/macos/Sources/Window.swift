import AppKit

private func label(_ title: String, _ size: CGFloat = 13, _ weight: NSFont.Weight = .regular) -> NSTextField {
    let view = NSTextField(labelWithString: title)
    view.font = .systemFont(ofSize: size, weight: weight)
    view.textColor = .secondaryLabelColor
    view.lineBreakMode = .byTruncatingTail
    return view
}

private func row(_ views: [NSView], spacing: CGFloat = 10) -> NSStackView {
    let stack = NSStackView(views: views)
    stack.orientation = .horizontal
    stack.alignment = .centerY
    stack.spacing = spacing
    stack.detachesHiddenViews = false
    return stack
}

private func vertical(_ views: [NSView], spacing: CGFloat) -> NSStackView {
    let stack = NSStackView(views: views)
    stack.orientation = .vertical
    stack.alignment = .width
    stack.spacing = spacing
    stack.detachesHiddenViews = false
    return stack
}

private func button(_ title: String, _ symbol: String) -> NSButton {
    let b = NSButton(title: title, target: nil, action: nil)
    b.bezelStyle = .rounded
    b.controlSize = .large
    b.image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)
    b.imagePosition = .imageLeading
    return b
}

final class ConverterWindow: NSObject, NSTextViewDelegate {
    let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 940, height: 554),
                          styleMask: [.titled,.closable,.miniaturizable,.resizable], backing: .buffered, defer: false)
    let input = Editor()
    let output = NSTextView()
    let direct = NSButton(checkboxWithTitle: "So‘z tugaganda almashtirish", target: nil, action: nil)
    let swap = button("Yo‘nalish", "arrow.left.arrow.right")
    let copy = button("Nusxalash", "doc.on.doc")
    let clear = button("Tozalash", "trash")
    let restore = button("Tiklash", "arrow.uturn.backward")
    let status = label("Matn faqat shu qurilmada qayta ishlanadi.")
    let sourceTitle = label("",15,.semibold)
    let resultTitle = label("",15,.semibold)
    let sourceCount = label("")
    let resultCount = label("")
    private(set) var reverse = false
    private var original: (String,Bool)?
    private var revision = 0
    private var pending: DispatchWorkItem?
    private let queue = DispatchQueue(label: "alifbox.preview",qos: .userInitiated)
    private(set) var last: Conversion?

    override init() {
        super.init()
        window.title = "AlifboX"
        window.isReleasedWhenClosed = false
        window.isRestorable = false
        window.contentMinSize = NSSize(width: 760,height: 420)
        window.center()
        let name = label("AlifboX",26,.bold)
        name.textColor = .labelColor
        let logo = NSImageView(image: NSApp.applicationIconImage)
        logo.widthAnchor.constraint(equalToConstant: 52).isActive = true
        logo.heightAnchor.constraint(equalToConstant: 52).isActive = true
        logo.imageScaling = .scaleProportionallyUpOrDown
        let title = vertical([name,label("O‘zbek lotin yozuvi konvertori")],spacing: 2)
        let head = row([logo,title,NSView(),restore,swap])
        swap.target = self
        swap.action = #selector(switchDirection)
        restore.target = self
        restore.action = #selector(undoDirection)
        clear.target = self
        clear.action = #selector(erase)
        copy.target = self
        copy.action = #selector(copyResult)
        copy.bezelColor = .systemBlue
        copy.keyEquivalent = "c"
        copy.keyEquivalentModifierMask = [.command,.shift]
        direct.target = self
        direct.action = #selector(updateMode)
        direct.toolTip = "Bo‘sh joy yoki Enter bosilganda so‘nggi so‘zni o‘giradi. Faqat AlifboX ichida."
        sourceTitle.textColor = .labelColor
        resultTitle.textColor = .systemBlue
        let left = pane(input, title: sourceTitle, counter: sourceCount, editable: true)
        let right = pane(output, title: resultTitle, counter: resultCount, editable: false)
        let panes = row([left,right], spacing: 14)
        panes.alignment = .height
        panes.distribution = .fillEqually
        let controls = row([direct,NSView(),clear,copy])
        let shield = NSImageView(image: NSImage(systemSymbolName:"checkmark.shield",accessibilityDescription:nil)!)
        shield.contentTintColor = .systemGreen
        let body = vertical([head,panes,controls,row([shield,status,NSView()])],spacing:18)
        body.translatesAutoresizingMaskIntoConstraints = false
        let container = window.contentView!
        container.addSubview(body)
        NSLayoutConstraint.activate([
            body.leadingAnchor.constraint(equalTo: container.leadingAnchor,constant:24),
            body.trailingAnchor.constraint(equalTo: container.trailingAnchor,constant:-24),
            body.topAnchor.constraint(equalTo: container.topAnchor,constant:16),
            body.bottomAnchor.constraint(equalTo: container.bottomAnchor,constant:-20),
            panes.heightAnchor.constraint(greaterThanOrEqualToConstant:170)
        ])
        input.delegate = self
        window.initialFirstResponder = input
        refresh()
    }

    private func pane(_ text: NSTextView, title: NSTextField, counter: NSTextField, editable: Bool) -> NSView {
        let scroll = configureText(text,label:editable ? "Asl matn":"Natija",editable:editable)
        let box = NSBox()
        box.boxType = .custom
        box.borderWidth = 1
        box.borderColor = .separatorColor
        box.fillColor = .textBackgroundColor
        box.cornerRadius = 15
        box.contentViewMargins = .zero
        let slot = box.contentView!
        let heading = row([title,NSView(),counter])
        let line = NSBox()
        line.boxType = .separator
        for view in [heading,line,scroll] {
            view.translatesAutoresizingMaskIntoConstraints = false
            slot.addSubview(view)
        }
        NSLayoutConstraint.activate([
            heading.leadingAnchor.constraint(equalTo:slot.leadingAnchor,constant:18),
            heading.trailingAnchor.constraint(equalTo:slot.trailingAnchor,constant:-18),
            heading.topAnchor.constraint(equalTo:slot.topAnchor,constant:16),
            line.topAnchor.constraint(equalTo:heading.bottomAnchor,constant:14),
            line.leadingAnchor.constraint(equalTo:slot.leadingAnchor),line.trailingAnchor.constraint(equalTo:slot.trailingAnchor),
            scroll.topAnchor.constraint(equalTo:line.bottomAnchor),scroll.bottomAnchor.constraint(equalTo:slot.bottomAnchor,constant:-6),
            scroll.leadingAnchor.constraint(equalTo:slot.leadingAnchor),scroll.trailingAnchor.constraint(equalTo:slot.trailingAnchor)
        ])
        return box
    }

    @objc func updateMode() {
        direct.isEnabled = !reverse
        input.commitsWords = !reverse && direct.state == .on
        status.stringValue = input.commitsWords ? "Bo‘sh joy yoki Enter so‘zni almashtiradi. Bekor qilish uchun ⌘Z." : "Matn faqat shu qurilmada qayta ishlanadi."
    }

    func textDidChange(_ notification: Notification) {
        original = nil
        refresh()
    }

    func refresh() {
        revision += 1
        pending?.cancel()
        pending = nil
        restore.isEnabled = original != nil
        sourceTitle.stringValue = reverse ? "Yangi lotin · 2026" : "Avvalgi lotin · 1995"
        resultTitle.stringValue = reverse ? "Avvalgi lotin · 1995" : "Yangi lotin · 2026"
        updateMode()
        let text = input.string
        let backwards = reverse
        let ticket = revision
        last = nil
        clear.isEnabled = !text.isEmpty
        copy.isEnabled = false
        swap.isEnabled = false
        if input.hasMarkedText() {
            output.string = ""
            return
        }
        if text.utf8.count < 8192 {
            present(Engine.convert(text,reverse:backwards),count:text.count)
        } else {
            output.string = ""
            resultCount.stringValue = ""
            sourceCount.stringValue = ""
            status.stringValue = "O‘girilmoqda…"
            let job = DispatchWorkItem { [weak self] in
                let result = Engine.convert(text,reverse:backwards)
                let count = text.count
                DispatchQueue.main.async {
                    guard let self, self.revision == ticket else { return }
                    self.present(result,count:count)
                }
            }
            pending = job
            queue.asyncAfter(deadline:.now()+0.06, execute:job)
        }
    }

    private func present(_ conversion: Conversion?, count: Int) {
        last = conversion
        sourceCount.stringValue = "\(count) belgi"
        let result = conversion?.text ?? ""
        if output.string.utf8.elementsEqual(result.utf8) == false { output.string = result }
        resultCount.stringValue = "\(result.count) belgi"
        copy.isEnabled = !result.isEmpty
        swap.isEnabled = conversion != nil
        updateMode()
        guard let conversion else { status.stringValue = "Matnni o‘girib bo‘lmadi."; return }
        for view in [input,output] {
            view.layoutManager?.removeTemporaryAttribute(.backgroundColor,forCharacterRange:NSRange(location:0,length:view.string.utf16.count))
        }
        if !conversion.warnings.isEmpty {
            status.stringValue = "Tekshiring · \(conversion.warnings.count) ta noaniq joy." +
                (conversion.warnings.count > 100 ? " Dastlabki 100 tasi belgilandi." : "")
            for warning in conversion.warnings.prefix(100) {
                for (view,r) in [(input as NSTextView,warning.sourceRange),(output,warning.outputRange)] {
                    view.layoutManager?.addTemporaryAttribute(.backgroundColor,value:NSColor.systemOrange.withAlphaComponent(0.3),
                        forCharacterRange:NSRange(location:r[0],length:r[1]-r[0]))
                }
            }
        }
    }

    private func replace(_ value:String, backwards:Bool) {
        input.string = value
        input.undoManager?.removeAllActions()
        reverse = backwards
        input.setSelectedRange(NSRange(location:value.utf16.count,length:0))
        refresh()
        window.makeFirstResponder(input)
    }

    @objc func switchDirection() {
        guard let last else { return }
        if original == nil && !input.string.isEmpty {original = (input.string,reverse)}
        if !reverse {direct.state = .off}
        replace(last.text,backwards:!reverse)
    }
    @objc func undoDirection() {
        guard let saved = original else { return }
        original = nil
        replace(saved.0,backwards:saved.1)
    }
    @objc func erase() {
        original = (input.string,reverse)
        replace("",backwards:reverse)
    }
    @objc func copyResult() {
        guard let last,!last.text.isEmpty else {return}
        let board = NSPasteboard.general
        board.clearContents()
        if board.setString(last.text,forType:.string) {status.stringValue = "Natija nusxalandi."}
    }
}
