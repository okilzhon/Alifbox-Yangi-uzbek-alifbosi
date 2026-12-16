import Carbon
import Foundation

let identifier = "local.inputmethod.AlifboX"
func string(_ s:TISInputSource,_ key:CFString) -> String {
    guard let ptr = TISGetInputSourceProperty(s,key) else {return ""}
    return Unmanaged<CFString>.fromOpaque(ptr).takeUnretainedValue() as String
}
func flag(_ s:TISInputSource,_ key:CFString) -> Bool {
    guard let ptr = TISGetInputSourceProperty(s,key) else {return false}
    return CFBooleanGetValue(Unmanaged<CFBoolean>.fromOpaque(ptr).takeUnretainedValue())
}
func list()->[TISInputSource] {
    TISCreateInputSourceList(nil,true).takeRetainedValue() as! [TISInputSource]
}
func check(_ code:OSStatus, _ action:String) {
    guard code == noErr else { print("\(action) OSStatus \(code)");exit(1) }
}
func current()->String {
    string(TISCopyCurrentKeyboardInputSource().takeRetainedValue(),kTISPropertyInputSourceID)
}
let args = CommandLine.arguments
if args.count == 3 && args[1] == "register" {
    check(TISRegisterInputSource(URL(fileURLWithPath:args[2]) as CFURL),"register")
}
let sources=list().filter{string($0,kTISPropertyBundleID)==identifier || string($0,kTISPropertyInputSourceID)==identifier}
if args.count==2 && args[1]=="current" {print(current());exit(0)}
if args.count==3 && args[1]=="select" {
    guard let source=list().first(where:{string($0,kTISPropertyInputSourceID)==args[2] && flag($0,kTISPropertyInputSourceIsEnabled)}) else{exit(2)}
    check(TISSelectInputSource(source),"select")
    exit(0)
}
if sources.isEmpty {print("AlifboX not registered");exit(2)}
for source in sources {
    let id=string(source,kTISPropertyInputSourceID)
    if args.count==2 && args[1]=="enable" && !flag(source,kTISPropertyInputSourceIsEnabled) {
        check(TISEnableInputSource(source),"enable")
    }
    if args.count==2 && args[1]=="disable" && flag(source,kTISPropertyInputSourceIsEnabled) {
        check(TISDisableInputSource(source),"disable")
    }
    print(id,"enabled:",flag(source,kTISPropertyInputSourceIsEnabled),"selectable:",flag(source,kTISPropertyInputSourceIsSelectCapable))
}
