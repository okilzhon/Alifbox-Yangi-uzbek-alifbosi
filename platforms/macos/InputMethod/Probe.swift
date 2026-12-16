import AppKit
import Carbon
import WebKit

func wait(_ seconds:Double) {
    let deadline=Date(timeIntervalSinceNow:seconds)
    while Date()<deadline {
        if let e = NSApp.nextEvent(matching:.any,until:deadline,inMode:.default,dequeue:true) {
            NSApp.sendEvent(e)
        }
        NSApp.updateWindows()
    }
}
func sourceID()->String {
    let s=TISCopyCurrentKeyboardInputSource().takeRetainedValue()
    return Unmanaged<CFString>.fromOpaque(TISGetInputSourceProperty(s,kTISPropertyInputSourceID)).takeUnretainedValue() as String
}
func test()->Bool {
    let app = NSApplication.shared
    app.setActivationPolicy(.regular)
    app.finishLaunching()
    let window=NSWindow(contentRect:NSRect(x:100,y:100,width:480,height:160),styleMask:[.titled],backing:.buffered,defer:false)
    window.title="AlifboX · InputMethodKit sinovi"
    window.isReleasedWhenClosed=false
    let field=NSTextView(frame:window.contentView!.bounds)
    field.font = .systemFont(ofSize:22)
    field.isRichText=false
    field.isAutomaticQuoteSubstitutionEnabled=false
    window.contentView!.addSubview(field)
    window.center()
    window.makeKeyAndOrderFront(nil)
    window.makeFirstResponder(field)
    app.activate(ignoringOtherApps:true)
    wait(1.0)
    defer {window.close()}
    guard window.isKeyWindow,window.firstResponder===field else{print("Test window not focused",window.isKeyWindow,window.firstResponder===field,app.isActive);return false}
    let old=TISCopyCurrentKeyboardInputSource().takeRetainedValue()
    let id="local.inputmethod.AlifboX"
    let filter=[kTISPropertyInputSourceID as String:id] as CFDictionary
    let sources=TISCreateInputSourceList(filter,false).takeRetainedValue() as! [TISInputSource]
    guard let ime=sources.first else {print("Input method unavailable");return false}
    defer {
        if sourceID()==id{ print("restore",TISSelectInputSource(old));wait(0.3) }
        print("current",sourceID())
    }
    print("select",TISSelectInputSource(ime))
    field.inputContext?.activate()
    field.inputContext?.selectedKeyboardInputSource=id
    wait(1.4)
    print("context",field.inputContext?.selectedKeyboardInputSource ?? "-")
    print("source",sourceID())
    guard sourceID()==id else{return false}
    let letters:[Character:UInt16]=["s":1,"h":4,"a":0,"r":15," ":49,"o":31,"'":39,"z":6,"c":8,"y":16,"⌫":51]
    // In-process test only. Events are never posted to the global event stream.
    func type(_ text:String, into view:NSView) -> Bool {
        for c in text {
            guard window.isKeyWindow, let responder=window.firstResponder as? NSView,
                  responder === view || responder.isDescendant(of:view) else {return false}
            guard let key=CGEvent(keyboardEventSource:nil,virtualKey:letters[c]!,keyDown:true),
                  let event=NSEvent(cgEvent:key) else {return false}
            responder.keyDown(with:event)
            wait(0.08)
        }
        wait(0.35)
        return true
    }
    guard type("c⌫shahar o'z choy ",into:field),field.string=="şahar öz çoy " else {print("AppKit failed"); return false}
    print("PASS AppKit: şahar öz çoy")
    let web=WKWebView(frame:field.frame)
    window.contentView!.addSubview(web)
    web.loadHTMLString("<textarea id='test' rows='4' autofocus></textarea>",baseURL:nil)
    wait(1.2)
    window.makeFirstResponder(web)
    web.evaluateJavaScript("document.getElementById('test').focus()")
    wait(0.4)
    guard type("c⌫choy ",into:web) else {print("No WebKit focus");return false}
    var value:String?
    web.evaluateJavaScript("document.getElementById('test').value") {result,_ in value=result as? String}
    wait(0.4)
    let webOK = value=="çoy "
    print("WebKit conversion",webOK)
    web.removeFromSuperview()
    let secure=NSSecureTextField(frame:NSRect(x:8,y:20,width:320,height:32))
    window.contentView!.addSubview(secure)
    window.makeFirstResponder(secure)
    wait(0.4)
    guard let editor=secure.currentEditor(), type("choy ",into:editor) else {print("No secure editor");return false}
    let unchanged=secure.currentEditor()?.string == "choy "
    print("Secure field unchanged",unchanged)
    window.makeFirstResponder(field)
    wait(0.3)
    return unchanged && webOK
}
exit(test() ? 0 : 1)
