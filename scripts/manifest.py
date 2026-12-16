#!/usr/bin/env python3
"""Manifest tool: validate, record builds, promote nightly to stable.

Usage:
  manifest.py validate
  manifest.py set-builds --info out/BUILDINFO-<driver>.json --tag nightly
  manifest.py promote --driver ID --report FILE [--tag stable-YYYYMMDD]

A channel entry is null or {"tag": T, "builds": {VARIANT: {"version", "asset", "sha256"}}}.
Single-variant drivers use the variant name "default". Asset names are fixed (see docs/RELEASES.md).
"""
import argparse
import datetime
import json
import re
import sys
from pathlib import Path

MANIFEST = Path(__file__).resolve().parent.parent / "manifest.json"
STATUSES = {"reserved", "untested", "experimental", "stable"}
KINDS = {"vulkan-icd", "vulkan-layer"}
CHANNELS = ("nightly", "stable")
HEX64 = re.compile(r"^[0-9a-f]{64}$")
ASSET = re.compile(r"^youri-[a-z0-9]+(-[a-z0-9]+)*\.zip$")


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
            if "tag" not in b or not b.get("builds"):
                errs.append(f"{i}/{c}: needs tag and builds")
                continue
            for v, e in b["builds"].items():
                for k in ("version", "asset", "sha256"):
                    if k not in e:
                        errs.append(f"{i}/{c}/{v}: missing {k}")
                if "sha256" in e and not HEX64.match(e["sha256"]):
                    errs.append(f"{i}/{c}/{v}: bad sha256")
                if "asset" in e and not ASSET.match(e["asset"]):
                    errs.append(f"{i}/{c}/{v}: asset name must be fixed, like youri-{i}.zip")
        if d.get("status") == "stable" and not ch.get("stable"):
            errs.append(f"{i}: status stable but no stable build")
        req = d.get("requires")
        if req is not None and (not isinstance(req, list) or any(not isinstance(x, str) for x in req)):
            errs.append(f"{i}: requires must be a list of driver ids")
    for d in data.get("drivers", []):
        for x in d.get("requires", []):
            if x not in seen:
                errs.append(f"{d.get('id', '?')}: requires unknown driver {x}")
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
    s = sub.add_parser("set-builds")
    s.add_argument("--info", required=True)
    s.add_argument("--tag", required=True)
    r = sub.add_parser("promote")
    r.add_argument("--driver", required=True)
    r.add_argument("--report", required=True, help="report file; must exist")
    r.add_argument("--tag", default=None, help="default: stable-<driver>-YYYYMMDD")
    a = p.parse_args()

    data = load()
    if a.cmd == "validate":
        errs = errors(data)
        for e in errs:
            print("ERROR:", e)
        print("manifest ok" if not errs else f"{len(errs)} error(s)")
        sys.exit(1 if errs else 0)

    if a.cmd == "set-builds":
        info = json.loads(Path(a.info).read_text(encoding="utf-8"))
        grouped = {}
        for b in info["builds"]:
            grouped.setdefault(b["driver"], {})[b["variant"]] = {
                "version": b["version"], "asset": b["asset"], "sha256": b["sha256"]}
        for drv, builds in grouped.items():
            d = find(data, drv)
            old = d["channels"].get("nightly")
            if old and old.get("tag") == a.tag:
                builds = {**old["builds"], **builds}   # a new build of one variant keeps the others
            d["channels"]["nightly"] = {"tag": a.tag, "builds": builds}
            if d["status"] == "reserved":
                d["status"] = "untested"
    else:
        if not Path(a.report).is_file():
            sys.exit("promotion needs a report file")
        d = find(data, a.driver)
        nightly = d["channels"]["nightly"]
        if not nightly:
            sys.exit("nothing in nightly to promote")
        tag = a.tag or "stable-%s-%s" % (a.driver, datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%d"))
        d["channels"]["stable"] = {"tag": tag, "builds": json.loads(json.dumps(nightly["builds"]))}
        d["status"] = "stable"
    errs = errors(data)
    if errs:
        sys.exit("\n".join(errs))
    save(data)
    print("updated")


if __name__ == "__main__":
    main()
