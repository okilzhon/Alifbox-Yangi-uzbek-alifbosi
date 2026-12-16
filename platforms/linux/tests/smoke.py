"""Drive real IBus and Fcitx5 contexts over isolated D-Bus sessions."""
import sys
import time
import subprocess
from gi.repository import Gio, GLib

commits = []


def wait_for(predicate):
    deadline = time.monotonic() + 8
    while time.monotonic() < deadline:
        while GLib.MainContext.default().iteration(False):
            pass
        if predicate():
            return
        time.sleep(0.025)
    raise RuntimeError(f"timeout: {predicate}, commits={commits}")


def ibus():
    import gi
    gi.require_version("IBus", "1.0")
    from gi.repository import IBus
    IBus.init()
    bus = IBus.Bus.new()
    wait_for(bus.is_connected)
    ic = bus.create_input_context("alifbox-test")
    ic.connect("commit-text", lambda _, text: commits.append(text.get_text()))
    ic.set_capabilities(int(IBus.Capabilite.PREEDIT_TEXT | IBus.Capabilite.FOCUS))
    ic.focus_in()
    assert any(e.get_name() == "alifbox" for e in bus.list_engines())
    assert bus.set_global_engine("alifbox")
    wait_for(lambda: ic.get_engine() and ic.get_engine().get_name() == "alifbox")
    key = lambda code: ic.process_key_event(code, 0, 0)
    # A new context without a reported purpose must pass keys through.
    assert not key(ord("c"))
    ic.set_content_type(IBus.InputPurpose.FREE_FORM, IBus.InputHints.SPELLCHECK)
    assert key(ord("c")) and key(0xff08)
    ic.reset()
    for purpose in (IBus.InputPurpose.PASSWORD, IBus.InputPurpose.PIN, IBus.InputPurpose.URL):
        ic.set_content_type(purpose, 0)
        assert not key(ord("c"))
    ic.set_content_type(IBus.InputPurpose.FREE_FORM, IBus.InputHints.PRIVATE)
    assert not key(ord("c"))
    ic.set_content_type(IBus.InputPurpose.FREE_FORM, 0)
    exercise(key)
    assert key(ord("s"))
    ic.focus_out()
    ic.focus_in()
    ic.set_content_type(IBus.InputPurpose.PASSWORD, 0)
    assert not key(ord("h"))
    assert not key(32)
    ic.set_content_type(IBus.InputPurpose.ALPHA, 0)
    assert key(ord("h"))
    ic.reset()
    assert not key(32)
    print("ibus OK", flush=True)


def fcitx():
    bus = Gio.bus_get_sync(Gio.BusType.SESSION)
    name = "org.fcitx.Fcitx5"
    wait_for(lambda: bus.call_sync("org.freedesktop.DBus", "/org/freedesktop/DBus",
        "org.freedesktop.DBus", "NameHasOwner", GLib.Variant("(s)", (name,)),
        None, 0, 1000, None).unpack()[0])
    path, _ = bus.call_sync(name, "/org/freedesktop/portal/inputmethod",
        "org.fcitx.Fcitx.InputMethod1", "CreateInputContext",
        GLib.Variant("(a(ss))", ([("program", "alifbox-test")],)), None, 0, 2000, None).unpack()
    interface = "org.fcitx.Fcitx.InputContext1"

    def call(method, fmt="", *args):
        return bus.call_sync(name, path, interface, method, GLib.Variant(f"({fmt})", args),
                             None, 0, 2000, None).unpack()

    bus.signal_subscribe(name, interface, "CommitString", path, None, 0,
        lambda conn, sender, obj, iface, signal, data: commits.append(data.unpack()[0]))
    call("FocusIn")
    subprocess.run(["fcitx5-remote", "-s", "alifbox"], check=True)
    key = lambda code: call("ProcessKeyEvent", "uuubu", code, 0, 0, False, 0)[0]
    for caps in (2, 2 | 1 << 21 | 8, 2 | 1 << 21 | 1 << 36, 2 | 1 << 21 | 1 << 8):
        call("SetCapability", "t", caps)
        assert not key(ord("c"))
    call("SetCapability", "t", 2 | 1 << 21)
    exercise(key)
    assert key(ord("s"))
    call("FocusOut")
    call("FocusIn")
    call("SetCapability", "t", 2 | 8)
    assert not key(ord("h"))
    assert not key(32)
    call("SetCapability", "t", 2 | 1 << 21)
    assert key(ord("h"))
    call("Reset")
    assert not key(32)
    print("fcitx OK", flush=True)


def exercise(key):
    for original, target in [("choy", "çoy "), ("c\bchoy", "çoy "), ("shax\bhar", "şahar "),
                             ("@shahar", "@shahar "), ("sh123", "sh123 "), ("G'isht", "Ğişt ")]:
        for char in original + " ":
            assert key(0xff08 if char == "\b" else ord(char)), (original, char)
        wait_for(lambda: commits)
        assert commits.pop(0) == target, target
    assert not key(32)
    # Enter commits the converted word and is not consumed, so the app still gets it.
    assert all(key(ord(char)) for char in "choy") and not key(0xff0d)
    wait_for(lambda: commits)
    assert commits.pop(0) == "çoy"
    assert key(ord("s")) and key(ord("h")) and key(0xff1b)
    wait_for(lambda: commits)
    assert commits.pop(0) == "sh"


if __name__ == "__main__":
    (ibus if sys.argv[1] == "ibus" else fcitx)()
