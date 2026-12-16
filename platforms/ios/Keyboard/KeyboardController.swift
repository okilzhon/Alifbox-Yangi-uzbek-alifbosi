import UIKit

final class KeyboardController: UIInputViewController {
    private var session = TypingSession()
    private var automatic = true
    private var shift = false
    private var caps = false
    private var lastShift = 0.0
    private var page = 0
    private var drawnOrdinary: Bool?
    private let board = UIStackView()
    private var height: NSLayoutConstraint?
    private let green = UIColor(red: 0.06, green: 0.35, blue: 0.30, alpha: 1)
    private let pages = [
        ["qwertyuiop", "asdfghjkl", "zxcvbnm"],
        ["1234567890", "@#$%&-+()", "!?/:;_*"],
        ["[]{}<>~^=|", "€£¥•\\©®…'", "№°§«»–—"]
    ]

    // Only explicitly ordinary, non-secure editors may use the converter.
    private var ordinary: Bool {
        let proxy = textDocumentProxy
        guard proxy.isSecureTextEntry == false, let type = proxy.keyboardType else { return false }
        // A login, e-mail, link or code field may use the default keyboard: only plain text and names pass.
        if let content = proxy.textContentType.flatMap({ $0 }),
           ![.name, .givenName, .middleName, .familyName, .nickname, .namePrefix, .nameSuffix].contains(content) {
            return false
        }
        switch type {
        case .default, .asciiCapable, .webSearch:
            return true
        default: return false
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        board.axis = .vertical
        board.spacing = 6
        board.distribution = .fillEqually
        board.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(board)
        let area = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            board.topAnchor.constraint(equalTo: area.topAnchor, constant: 6),
            board.bottomAnchor.constraint(equalTo: area.bottomAnchor, constant: -5),
            board.leadingAnchor.constraint(equalTo: area.leadingAnchor, constant: 4),
            board.trailingAnchor.constraint(equalTo: area.trailingAnchor, constant: -4)
        ])
        height = view.heightAnchor.constraint(equalToConstant: 260)
        height?.priority = .defaultHigh
        height?.isActive = true
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        session.reset()
        page = 0
        shift = false
        caps = false
        drawKeys()
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        height?.constant = traitCollection.verticalSizeClass == .compact ? 190 : 260
    }

    override func viewWillDisappear(_ animated: Bool) {
        finish()
        super.viewWillDisappear(animated)
    }

    override func textWillChange(_ textInput: UITextInput?) {
        session.reset()
    }

    // Called after every edit: redraw only when the field kind changes, not on each key.
    override func textDidChange(_ textInput: UITextInput?) {
        if ordinary != drawnOrdinary { drawKeys() }
    }

    private func apply(_ edits: [TypingSession.Edit], to proxy: UITextDocumentProxy) {
        for edit in edits {
            switch edit {
            case .mark(let text):
                proxy.setMarkedText(text, selectedRange: NSRange(location: text.utf16.count, length: 0))
            case .unmark: proxy.unmarkText()
            case .delete: proxy.deleteBackward()
            case .insert(let text): proxy.insertText(text)
            }
        }
    }

    private func finish() {
        let proxy = textDocumentProxy
        let edits = session.finish(in: proxy.documentIdentifier)
        apply(edits, to: proxy)
    }

    private func input(_ text: String) {
        let proxy = textDocumentProxy
        let enabled = automatic && ordinary
        let edits = session.type(text, in: proxy.documentIdentifier, enabled: enabled)
        apply(edits, to: proxy)
    }

    private func row() -> UIStackView {
        let r = UIStackView()
        r.spacing = 4
        board.addArrangedSubview(r)
        return r
    }

    @discardableResult
    private func button(_ row: UIStackView, _ label: String, _ weight: CGFloat = 1,
                        _ color: UIColor = .secondarySystemGroupedBackground,
                        _ size: CGFloat = 20, _ id: String? = nil) -> UIButton {
        let b = UIButton(type: .system)
        b.setTitle(label, for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: size, weight: size < 18 ? .medium : .regular)
        b.titleLabel?.adjustsFontSizeToFitWidth = true
        b.titleLabel?.minimumScaleFactor = 0.65
        b.backgroundColor = color
        b.setTitleColor(color == green ? .white : .label, for: .normal)
        b.layer.cornerRadius = 7
        b.accessibilityIdentifier = "ax." + (id ?? label)
        b.tag = Int(weight * 10)
        // Add first: activating a constraint to a view outside the hierarchy throws.
        row.addArrangedSubview(b)
        if let first = row.arrangedSubviews.first, first !== b {
            b.widthAnchor.constraint(equalTo: first.widthAnchor, multiplier: weight / CGFloat(first.tag) * 10).isActive = true
        }
        b.addAction(UIAction { [weak self] _ in self?.press(id ?? label) }, for: .touchUpInside)
        return b
    }

    private func drawKeys() {
        board.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let muted = UIColor.systemGray4
        let top = row()
        let enabled = ordinary
        drawnOrdinary = enabled
        let toggle = button(top, enabled && automatic ? "A → Ö" : "A → A",
                            2, enabled && automatic ? green : muted, 15, "toggle")
        toggle.isEnabled = enabled
        toggle.accessibilityLabel = enabled ? "Avtomatik o‘girish" : "Oddiy kiritish"
        for key in ["o‘","g‘","sh","ch","’"] {
            button(top, shift ? key.uppercased() : key, 1, .tertiarySystemGroupedBackground, 17)
        }
        for (index, chars) in pages[page].enumerated() {
            let r = row()
            if index == 1 {
                r.isLayoutMarginsRelativeArrangement = true
                r.layoutMargins = UIEdgeInsets(top: 0, left: 17, bottom: 0, right: 17)
            }
            if index == 2 {
                button(r, page == 0 ? (caps ? "⇪" : "⇧") : (page == 1 ? "#+=" : "123"),
                       1.5, shift ? green : muted, 18, "shift")
            }
            for key in chars { button(r, shift && page == 0 ? key.uppercased() : String(key)) }
            if index == 2 { button(r,"⌫",1.5,muted,20,"delete").accessibilityLabel = "O‘chirish" }
        }
        let bottom = row()
        button(bottom, page == 0 ? "123" : "ABC",1.4,muted,16,"numbers")
        if needsInputModeSwitchKey {
            let globe = button(bottom,"",1,muted,16,"globe")
            globe.setImage(UIImage(systemName: "globe"), for: .normal)
            globe.tintColor = .label
            globe.accessibilityLabel = "Klaviaturani almashtirish"
            globe.addTarget(self, action: #selector(handleInputModeList(from:with:)), for: .allTouchEvents)
        }
        button(bottom,",")
        button(bottom,"AlifboX",4,.secondarySystemGroupedBackground,15,"space").accessibilityLabel = "Bo‘sh joy"
        button(bottom,".")
        button(bottom,"↵",1.5,green,21,"return").accessibilityLabel = "Enter"
    }

    private func press(_ key: String) {
        switch key {
        case "globe": return
        case "toggle": finish(); automatic.toggle()
        case "numbers": page = page == 0 ? 1 : 0
        case "shift":
            if page != 0 { page = 3 - page }
            else {
                let now = Date().timeIntervalSinceReferenceDate // systemUptime needs a privacy-manifest reason
                caps = shift && !caps && now - lastShift < 0.42
                shift = caps || !shift
                lastShift = now
            }
        case "delete": input("⌫"); return
        default:
            input(key == "space" ? " " : key == "return" ? "\n" : key)
            guard shift && !caps else { return }
            shift = false
        }
        drawKeys()
    }
}
