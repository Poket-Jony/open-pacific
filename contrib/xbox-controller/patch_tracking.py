#!/usr/bin/env python3
"""Apply only original virtual-controller additions to locally deodexed firmware."""
import hashlib
import re
import sys
from pathlib import Path

here = Path(__file__).resolve().parent
stock = Path(sys.argv[1]) / "com/oculus/bleremote"
remote = stock / "RemoteDevice.smali"
source = remote.read_bytes()
expected = "433b922a8a077d2906a53d28e4378c9733f9f18ec2bc5d7a13f78815dbad31aa"
if hashlib.sha256(source).hexdigest() != expected:
    sys.exit("Unsupported RemoteDevice disassembly; do not apply offsets to another firmware.")
s = source.decode()

def replace_once(old, new):
    global s
    if s.count(old) != 1:
        sys.exit("Unexpected smali anchor")
    s = s.replace(old, new, 1)

def fragment(name):
    return (here / "smali" / name).read_text()

replace_once(".field private ranFirmwareUpdate:Z",
    ".field private virtualTestConnected:Z\n"
    ".field private virtualPump:Lcom/oculus/bleremote/VirtualRemotePump;\n\n"
    ".field private ranFirmwareUpdate:Z")
pattern = r"^\.method declared-synchronized beginConnection\(\)V\n.*?^\.end method\n"
s, n = re.subn(pattern, lambda _: "\n" + fragment("beginConnection.inc") + "\n", s, flags=re.M | re.S)
if n != 1:
    sys.exit("Unexpected beginConnection method")
anchor = "    :cond_f\n    :try_start_f\n"
replace_once(anchor, anchor + fragment("disconnect.inc") + "\n")
s = s.rstrip("\n") + "\n\n" + fragment("methods.inc")
helpers = list((here / "smali").glob("Virtual*.smali"))
if any((stock / f.name).exists() for f in helpers):
    sys.exit("Virtual-controller helper already exists")
remote.write_text(s)
for f in helpers:
    (stock / f.name).write_bytes(f.read_bytes())
