#!/usr/bin/env python3
"""Regression checks for the offline fork. No app launch or network requests."""
import hashlib
import os
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
APP = Path(os.environ.get("SKYPRO_OUTPUT_DIR") or ROOT) / "Skypro.app/Contents"
DRIVER = "Karabiner-DriverKit-VirtualHIDDevice-9.0.0.pkg"
PIN = "854caad5ccd5bbcd06614bb7421b2202f328816cc3a14cb0a7fbb80c680fcc24"

# Do not match file URLs, the plist DTD or the System Settings URL scheme.
ENDPOINT = r"(?:https?|wss?|ftps?)://|github(?:usercontent)?\.com|SDAutoCheckUpdates"
CLIENT = (r"URLSession|URLRequest|NSURLConnection|CFHTTP|CFNetwork|WKWebView|"
          r"NWConnection|NWListener|nw_connection_|getaddrinfo|DNSServiceBrowse|"
          r"gethostbyname|CFSocketConnectToAddress|CFStreamCreatePairWithSocketToHost")
RULE = re.compile(ENDPOINT + "|" + CLIENT +
                  r"|\b(?:[AP]F_INET6?|curl|wget|netcat|ssh|scp|telnet)\b", re.I)
DTD = '<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">'
ERRORS = []


def inspect_source(path):
    text = path.read_text(encoding="utf-8").replace(DTD, "")
    for number, line in enumerate(text.splitlines(), 1):
        if path.suffix == ".sh" and re.search(r"\bnc\b", line):
            ERRORS.append(f"{path.relative_to(ROOT)}:{number}: review nc command")
        hit = RULE.search(line)
        if hit:
            ERRORS.append(f"{path.relative_to(ROOT)}:{number}: review {hit.group()}")
    # Socket calls in the shipped code are exclusively local IPC.
    for match in re.finditer(r"\bsocket\s*\(\s*([^,\s)]+)\s*,", text):
        if match.group(1) not in {"AF_UNIX", "AF_LOCAL"}:
            ERRORS.append(f"{path.relative_to(ROOT)}: check socket family {match.group(1)}")


def inspect_bundle():
    files = ["MacOS/Skypro", "MacOS/SkyproHIDBridge",
             "Helpers/SkyproTester.app/Contents/MacOS/SkyproTester"]
    for name in files:
        binary = APP / name
        data = subprocess.check_output(["/usr/bin/nm", "-u", str(binary)])
        data += subprocess.check_output(["/usr/bin/strings", "-a", str(binary)])
        hits = re.findall(ENDPOINT + "|" + CLIENT, data.decode("utf-8", "replace"), re.I)
        if hits:
            ERRORS.append(f"{name}: review {sorted(set(hits))}")
    for script in ("install_vhid.sh", "uninstall_vhid.sh"):
        if (APP / "Resources" / script).read_bytes() != (ROOT / "scripts" / script).read_bytes():
            ERRORS.append(f"Stale bundled script: {script}")
    pkg = APP / "Resources" / DRIVER
    if pkg.is_file():
        if hashlib.sha256(pkg.read_bytes()).hexdigest() != PIN:
            ERRORS.append("Unexpected driver package hash")
    elif os.environ.get("SKIP_BUNDLE_PKG") != "1":
        ERRORS.append("Missing offline driver package")
    subprocess.run(["/usr/bin/codesign", "--verify", "--strict", "--deep", str(APP.parent)],
                   check=True)


if __name__ == "__main__":
    files = [ROOT / "build.sh", ROOT / "Makefile", ROOT / "tests/sd_e2e_test.m"]
    for subdir in ("src", "tester/src", "scripts", "resources", "tester/resources"):
        files.extend(p for p in (ROOT / subdir).rglob("*")
                     if p.suffix in {".swift", ".c", ".m", ".h", ".mm", ".sh", ".plist", ".py"})
    for path in files:
        inspect_source(path)
    if "--bundle" in sys.argv:
        inspect_bundle()
    if ERRORS:
        sys.exit("\n".join(ERRORS))
    print(f"[PASS] Offline regression check on {len(files)} files" +
          (" and the built app" if "--bundle" in sys.argv else ""))
