"""Run on a dedicated Android 11 AOSP emulator, 1080x1920 at 420 dpi."""
from pathlib import Path
import os
import subprocess
import time
import xml.etree.ElementTree as ET

root = Path(__file__).resolve().parents[3]
out = root / "target/android"
serial = os.environ["ANDROID_SERIAL"]


def adb(*args):
    return subprocess.check_output(["adb", "-s", serial, *args], text=True).strip()


def shell(*args):
    return adb("shell", *args)


def require(value, label):
    if not value:
        raise RuntimeError(label)


def focused():
    return "uz.alifbox.probe" in next(
        (line for line in shell("dumpsys", "window").splitlines() if "mCurrentFocus=" in line), "")


keys = {"space": (585, 1833), "enter": (990, 1833), "del": (990, 1680), "shift": (90, 1680),
        "toggle": (174, 1260), "gg": (555, 1260), "sh": (702, 1260)}
for row, y, x in [("qwertyuiop", 1392, 60), ("asdfghjkl", 1542, 114),
                  ("zxcvbnm", 1680, 219), ("1234567890", 1392, 60)]:
    for i, ch in enumerate(row):
        keys[ch] = (x + i * 106, y)


def enter(index, sequence):
    require(focused(), "Probe not focused")
    shell("input", "tap", "300", str(144 + 160 * index))
    time.sleep(0.8)
    require(focused() and "mInputShown=true" in shell("dumpsys", "input_method"), "Keyboard not shown")
    shell("; ".join("input tap %s %s" % keys[key] for key in sequence.split()))


require(shell("getprop", "ro.kernel.qemu") == "1", "Use a disposable emulator")
require("1080x1920" in shell("wm", "size") and "420" in shell("wm", "density"), "Unexpected display")
require(shell("settings", "get", "secure", "default_input_method") == "uz.alifbox.ime/.Keyboard",
        "Select the AlifboX keyboard first")
adb("install", "--no-incremental", "-r", str(out / "probe.apk"))
shell("am", "start", "-S", "-W", "-n", "uz.alifbox.probe/.Probe")
time.sleep(1)
enter(0, "c del c h o y space s h a x del h a r space shift gg i sh t space toggle c h o y space toggle c h o y space del")
enter(1, "c h o y space")
enter(2, "1 2 3 4")
enter(3, "c h o y space")
enter(4, "c del s h a h a r space c h o y space")
enter(5, "c h o y space c h o y enter")
require(focused(), "Lost focus")
shell("uiautomator", "dump", "/data/local/tmp/alifbox-probe.xml")
tree = ET.fromstring(shell("cat", "/data/local/tmp/alifbox-probe.xml"))
status = next(n.get("text") for n in tree.iter("node") if n.get("text", "").startswith("Result "))
shell("rm", "/data/local/tmp/alifbox-probe.xml")
print("Ordinary text, password, PIN, email, slow app, send:", status)
require(status == "Result YYYYYY", "Unexpected field result")
