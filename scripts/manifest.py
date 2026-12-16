#!/usr/bin/env python3
"""Manifest tool: validate, record a build, promote nightly to stable.

Usage:
  manifest.py validate
  manifest.py set-build --driver ID --version V --tag T --asset FILE --sha256 H [--channel nightly]
  manifest.py promote --driver ID --report FILE
"""
import argparse
import json
import re
import sys
from pathlib import Path

MANIFEST = Path(__file__).resolve().parent.parent / "manifest.json"
STATUSES = {"reserved", "untested", "experimental", "stable"}
KINDS = {"vulkan-icd", "vulkan-layer"}
CHANNELS = ("nightly", "stable")
HEX64 = re.compile(r"^[0-9a-f]{64}$")


def load():
    return json.loads(MANIFEST.read_text(encoding="utf-8"))


def save(data):
    MANIFEST.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


def errors(data):
    errs = []
    if data.get("schema") != 1:
        errs.append("schema must be 1")
    seen = set()
    for d in data.get("drivers", []):
        i = d.get("id", "?")
        if i in seen:
            errs.append(f"{i}: duplicate id")
        seen.add(i)
        for k in ("id", "name", "kind", "library", "gpu_vendor", "gpu_families", "status", "env", "channels"):
            if k not in d:
                errs.append(f"{i}: missing {k}")
        if d.get("kind") not in KINDS:
            errs.append(f"{i}: bad kind")
        if d.get("status") not in STATUSES:
            errs.append(f"{i}: bad status")
        ch = d.get("channels", {})
        for c in CHANNELS:
            if c not in ch:
                errs.append(f"{i}: missing channel {c}")
                continue
            b = ch[c]
            if b is None:
                continue
            for k in ("version", "tag", "asset", "sha256"):
                if k not in b:
                    errs.append(f"{i}/{c}: missing {k}")
            if "sha256" in b and not HEX64.match(b["sha256"]):
                errs.append(f"{i}/{c}: bad sha256")
        if d.get("status") == "stable" and not ch.get("stable"):
            errs.append(f"{i}: status stable but no stable build")
    return errs


def find(data, driver):
    for d in data["drivers"]:
        if d["id"] == driver:
            return d
    sys.exit(f"unknown driver: {driver}")


def main():
    p = argparse.ArgumentParser()
    sub = p.add_subparsers(dest="cmd", required=True)
    sub.add_parser("validate")
    s = sub.add_parser("set-build")
    s.add_argument("--driver", required=True)
    s.add_argument("--version", required=True)
    s.add_argument("--tag", required=True)
    s.add_argument("--asset", required=True)
    s.add_argument("--sha256", required=True)
    s.add_argument("--channel", default="nightly", choices=["nightly"])
    r = sub.add_parser("promote")
    r.add_argument("--driver", required=True)
    r.add_argument("--report", required=True, help="on-device test report; must exist")
    a = p.parse_args()

    data = load()
    if a.cmd == "validate":
        errs = errors(data)
        for e in errs:
            print("ERROR:", e)
        print("manifest ok" if not errs else f"{len(errs)} error(s)")
        sys.exit(1 if errs else 0)

    d = find(data, a.driver)
    if a.cmd == "set-build":
        d["channels"]["nightly"] = {
            "version": a.version, "tag": a.tag, "asset": a.asset, "sha256": a.sha256,
        }
        if d["status"] == "reserved":
            d["status"] = "untested"
    else:
        if not Path(a.report).is_file():
            sys.exit("promotion needs an on-device test report file")
        nightly = d["channels"]["nightly"]
        if not nightly:
            sys.exit("nothing in nightly to promote")
        d["channels"]["stable"] = dict(nightly)
        d["status"] = "stable"
    errs = errors(data)
    if errs:
        sys.exit("\n".join(errs))
    save(data)
    print("updated", a.driver)


if __name__ == "__main__":
    main()
