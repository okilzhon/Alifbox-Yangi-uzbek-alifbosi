"""Verify both native PE builds before creating standalone Windows packages."""
import hashlib
from pathlib import Path
import re
import struct
import subprocess
from zipfile import ZIP_DEFLATED, ZipFile

root = Path(__file__).resolve().parent
dist = root / "dist"
for arch, cpu, machine in (("x64", "AMD64", 0x8664), ("ARM64", "ARM64", 0xAA64)):
    folder = dist / arch
    files = {}
    for name in ("AlifboX.dll", "Check.exe"):
        path = folder / name
        data = path.read_bytes()
        offset = struct.unpack_from("<I", data, 60)[0]
        if data[:2] != b"MZ" or struct.unpack_from("<4sH", data, offset) != (b"PE\0\0", machine):
            raise ValueError(f"unexpected PE architecture in {path}")
        files[name] = data
    exports = subprocess.check_output(
        ["llvm-readobj", "--coff-exports", folder / "AlifboX.dll"], text=True
    )
    if set(re.findall(r"Name: (\w+)", exports)) != {
        "DllCanUnloadNow", "DllGetClassObject", "DllRegisterServer", "DllUnregisterServer"
    }:
        raise ValueError(f"unexpected exports for {arch}")
    imports = subprocess.check_output(
        ["llvm-readobj", "--coff-imports", folder / "AlifboX.dll"], text=True
    ).lower()
    # The text service never talks to the network.
    if any(f"name: {dll}" in imports for dll in ("ws2_32.dll", "wininet.dll", "winhttp.dll", "wsock32.dll")):
        raise ValueError(f"network import in {arch} AlifboX.dll")
    setup = (root / "Setup.ps1").read_text(encoding="ascii")
    digest = hashlib.sha256(files["AlifboX.dll"]).hexdigest()
    files["Setup.ps1"] = setup.replace("@DLL_SHA256@", digest).replace("@CPU@", cpu).replace("\n", "\r\n").encode()
    files["README.md"] = (root / "README.md").read_bytes()
    files["LICENSE.txt"] = (root.parent.parent / "LICENSE").read_bytes()
    files["THIRD_PARTY_LICENSES.txt"] = (root.parent.parent / "THIRD_PARTY_LICENSES.txt").read_bytes()
    files["SHA256SUMS.txt"] = "".join(
        f"{hashlib.sha256(blob).hexdigest()}  {name}\r\n" for name, blob in files.items()
    ).encode()
    archive = dist / f"AlifboX-Windows-{arch}.zip"
    with ZipFile(archive, "w", ZIP_DEFLATED) as z:
        for name, blob in files.items():
            z.writestr(name, blob)
    with ZipFile(archive) as z:
        if z.testzip() is not None:
            raise ValueError(f"corrupt archive {archive}")
    print(archive.name, hashlib.sha256(archive.read_bytes()).hexdigest())
