import AppKit
import Carbon
import InputMethodKit

@objc(AlifboXInputController)
final class Controller: IMKInputController {
    private var composer = Composer()
    private let automatic = NSRange(location:NSNotFound,length:0)
    private var active = false
    override func recognizedEvents(_ sender: Any!) -> Int { Int(NSEvent.EventTypeMask.keyDown.rawValue) }
    private var expectedMark: NSRange?

    private func reset() {
        composer.reset()
        expectedMark = nil
    }

    override func activateServer(_ sender:Any!) {
        super.activateServer(sender)
        reset()
        active = true
    }

    override func deactivateServer(_ sender:Any!) {
        commitComposition(sender)
        active = false
        reset()
        super.deactivateServer(sender)
    }

    override func inputControllerWillClose() {
        active = false
        reset()
        super.inputControllerWillClose()
    }

    // Terminals ask for passwords without Secure Event Input; password managers hold secrets.
    private static let blocked: Set<String> = [
        "com.apple.Terminal", "com.googlecode.iterm2", "dev.warp.Warp-Stable", "com.mitchellh.ghostty",
        "net.kovidgoyal.kitty", "org.alacritty", "com.github.wez.wezterm", "co.zeit.hyper",
        "com.apple.Passwords", "com.apple.keychainaccess", "com.1password.1password",
        "com.agilebits.onepassword7", "com.bitwarden.desktop", "org.keepassxc.keepassxc"]

    private func session(_ sender:Any?) -> IMKTextInput? {
        guard active, !IsSecureEventInputEnabled(), let client=sender as? IMKTextInput,
              client.supportsUnicode(), let id=client.bundleIdentifier(), !id.isEmpty, !Self.blocked.contains(id),
              client.selectedRange().location != NSNotFound else {
            reset()
            return nil
        }
        let mark=client.markedRange()
        if let expectedMark {
            guard mark == expectedMark else {reset(); return nil}
        } else if mark.location != NSNotFound && mark.length != 0 { return nil }
        return client
    }

    private func apply(_ key: Composer.Key, client:IMKTextInput) -> Bool {
        switch composer.process(key) {
        case .pass: return false
        case .mark(let value):
            client.setMarkedText(value,selectionRange:NSRange(location:value.utf16.count,length:0),replacementRange:automatic)
            let mark=client.markedRange()
            guard mark.location != NSNotFound,mark.length==value.utf16.count else {
                reset()
                return true
            }
            expectedMark=mark
            return true
        case .finish(let value,let pass):
            expectedMark=nil
            // Chromium keeps its marked range after an empty insert; an empty mark ends the composition everywhere.
            if value.isEmpty {
                client.setMarkedText("",selectionRange:NSRange(location:0,length:0),replacementRange:automatic)
            } else {
                client.insertText(value,replacementRange:automatic)
            }
            return !pass
        }
    }

    override func inputText(_ string:String!, key keyCode:Int, modifiers flags:Int, client sender:Any!) -> Bool {
        let modifiers = NSEvent.ModifierFlags(rawValue:UInt(bitPattern:flags))
        guard let client=session(sender) else {return false}
        if !modifiers.intersection([.command,.control,.option]).isEmpty {
            return apply(.shortcut,client:client)
        }
        switch keyCode {
        case 51: return apply(.backspace,client:client)
        case 53: return apply(.cancel,client:client)
        case 36,76: return apply(.accept,client:client)
        case 48,115,116,117,119,121,123...126: return apply(.boundary,client:client)
        default:
            guard !modifiers.contains(.function),let value=string,!value.isEmpty,
                  !value.unicodeScalars.contains(where:{CharacterSet.controlCharacters.contains($0)})
            else {return apply(.shortcut,client:client)}
            return apply(.text(value),client:client)
        }
    }

    override func commitComposition(_ sender:Any!) {
        guard !composer.token.isEmpty,let client=session(sender) else {reset();return}
        _ = apply(.accept,client:client)
    }
}

let application=NSApplication.shared
guard let name=Bundle.main.object(forInfoDictionaryKey:"InputMethodConnectionName") as? String,
      let id=Bundle.main.bundleIdentifier,let server=IMKServer(name:name,bundleIdentifier:id) else {exit(1)}
withExtendedLifetime(server) {application.run()}
