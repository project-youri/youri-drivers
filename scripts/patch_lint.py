#!/usr/bin/env python3
"""Check every driver's patch series: files exist, names are well formed, headers carry provenance.

Usage: patch_lint.py
Rules for a .patch: name NNNN-topic.patch; header (text before the first 'diff --git') has
Subject:, Origin:, License:, Status: lines. For a .py script: the same Origin:, License:, Status:
in its first 30 lines. Every file under patches/ must be listed in a series (warning if not).
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
NAME = re.compile(r"^\d{4}-[a-z0-9][a-z0-9-]*\.(patch|py)$")
STATUS = {"draft", "tested", "upstreamed", "dropped"}


def series_entries(pd):
    files = [pd / "series"] + sorted((pd / "variants").glob("*.series"))
    for f in files:
        if not f.is_file():
            continue
        for raw in f.read_text(encoding="utf-8").splitlines():
            line = raw.split("#", 1)[0].strip()
            if line:
                yield f, line


def header_fields(path):
    text = path.read_text(encoding="utf-8", errors="replace")
    if path.suffix == ".patch":
        head = text.split("\ndiff --git", 1)[0]
    else:
        head = "\n".join(text.splitlines()[:30])
    out = {}
    for line in head.splitlines():
        line = line.lstrip("#/* ").rstrip()
        m = re.match(r"^(Subject|Origin|License|Status|Tested):\s*(.+)$", line)
        if m:
            out[m.group(1)] = m.group(2)
    return out


def main():
    errs, warns = [], []
    for pd in sorted(ROOT.glob("drivers/*/patches")):
        listed = set()
        for f, entry in series_entries(pd):
            listed.add(entry)
            p = pd / entry
            if not p.is_file():
                errs.append(f"{p.relative_to(ROOT)}: listed in {f.name} but missing")
                continue
            if not NAME.match(p.name):
                errs.append(f"{p.relative_to(ROOT)}: name must look like 0001-topic.patch")
            fields = header_fields(p)
            need = ["Origin", "License", "Status"] + (["Subject"] if p.suffix == ".patch" else [])
            for k in need:
                if k not in fields:
                    errs.append(f"{p.relative_to(ROOT)}: header lacks {k}:")
            if fields.get("Status") and fields["Status"].split()[0] not in STATUS:
                errs.append(f"{p.relative_to(ROOT)}: Status must be one of {sorted(STATUS)}")
        for p in sorted(pd.rglob("*")):
            if p.is_file() and p.suffix in (".patch", ".py") and str(p.relative_to(pd)) not in listed:
                warns.append(f"{p.relative_to(ROOT)}: not in any series")
    for w in warns:
        print("WARN:", w)
    for e in errs:
        print("ERROR:", e)
    print("patches ok" if not errs else f"{len(errs)} error(s)")
    sys.exit(1 if errs else 0)


if __name__ == "__main__":
    main()
