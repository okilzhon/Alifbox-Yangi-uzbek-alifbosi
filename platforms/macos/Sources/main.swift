import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    var editor: ConverterWindow?
    func applicationDidFinishLaunching(_ notification: Notification) {
        makeMenus()
        let controller = ConverterWindow()
        editor = controller
        controller.window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps:true)
        controller.window.makeFirstResponder(controller.input)
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool { true }
    func makeMenus() {
        let bar = NSMenu()
        func menu(_ name: String) -> NSMenu {
            let item = bar.addItem(withTitle:name,action:nil,keyEquivalent:"")
            let sub = NSMenu(title:name)
            item.submenu = sub
            return sub
        }
        let app = menu("AlifboX")
        app.addItem(withTitle:"AlifboX haqida",action:#selector(NSApplication.orderFrontStandardAboutPanel(_:)),keyEquivalent:"")
        app.addItem(.separator())
        app.addItem(withTitle:"Yashirish",action:#selector(NSApplication.hide(_:)),keyEquivalent:"h")
        app.addItem(withTitle:"Chiqish",action:#selector(NSApplication.terminate(_:)),keyEquivalent:"q")
        let edit = menu("Tahrirlash")
        edit.addItem(withTitle:"Bekor qilish",action:Selector(("undo:")),keyEquivalent:"z")
        edit.addItem(withTitle:"Qaytarish",action:Selector(("redo:")),keyEquivalent:"Z")
        edit.addItem(.separator())
        edit.addItem(withTitle:"Kesish",action:#selector(NSText.cut(_:)),keyEquivalent:"x")
        edit.addItem(withTitle:"Nusxalash",action:#selector(NSText.copy(_:)),keyEquivalent:"c")
        edit.addItem(withTitle:"Joylash",action:#selector(NSText.paste(_:)),keyEquivalent:"v")
        edit.addItem(withTitle:"Hammasini tanlash",action:#selector(NSText.selectAll(_:)),keyEquivalent:"a")
        let window = menu("Oyna")
        window.addItem(withTitle:"Kichraytirish",action:#selector(NSWindow.performMiniaturize(_:)),keyEquivalent:"m")
        window.addItem(withTitle:"Yopish",action:#selector(NSWindow.performClose(_:)),keyEquivalent:"w")
        NSApp.mainMenu = bar
    }
}

let app = NSApplication.shared
#if TEST_EDITOR
app.setActivationPolicy(.prohibited)
app.finishLaunching()
try runTests()
#else
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.regular)
app.run()
#endif
