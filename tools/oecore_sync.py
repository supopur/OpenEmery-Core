#!/usr/bin/env python3
# SPDX-License-Identifier: MIT-0
"""Copies OECore helper blocks into scripts.

Scripts cannot include each other, so a script that uses a helper holds a copy of
it between two marker lines:

    // >>> OECore helper: util/OECoreLog
    // <<< OECore helper: util/OECoreLog

This tool replaces what is between each pair with the block from core/ (or
config/, which you edit). Nothing outside the markers changes, and a script
without markers is left alone.

    python3 oecore_sync.py FOLDER...            update the scripts
    python3 oecore_sync.py --check FOLDER...    only report; exit 1 if stale

Use --config DIR when your mod keeps its own edited copy of config/.
"""

import argparse
import pathlib
import re
import sys

BEGIN = re.compile(r"^\s*// >>> OECore helper: (\S+)\s*$")
END = re.compile(r"^\s*// <<< OECore helper: (\S+)\s*$")
REQUIRES = re.compile(r"^\s*// requires: (.+?)\s*$")


def scripts_in(folder):
    return sorted(p for p in folder.rglob("*") if p.is_file() and p.suffix.lower() == ".script")


def read_lines(path):
    # latin-1 keeps every byte: mod scripts are often Windows-1250 or 1252.
    return path.read_bytes().decode("latin-1").splitlines(keepends=True)


def find_blocks(lines, path):
    """Yields (id, first line index, last line index)."""
    open_id, start = None, 0
    for i, line in enumerate(lines):
        begin, end = BEGIN.match(line), END.match(line)
        if begin:
            if open_id:
                raise ValueError(f"{path}:{i + 1}: block {open_id} is not closed")
            open_id, start = begin.group(1), i
        elif end:
            if end.group(1) != open_id:
                raise ValueError(f"{path}:{i + 1}: unexpected end of block {end.group(1)}")
            yield open_id, start, i
            open_id = None
    if open_id:
        raise ValueError(f"{path}:{start + 1}: block {open_id} is not closed")


def load_sources(core, config):
    sources = {}
    for folder in (core, config):
        for path in scripts_in(folder):
            lines = [line.rstrip("\r\n") for line in read_lines(path)]
            for block_id, first, last in find_blocks(lines, path):
                sources[block_id] = lines[first : last + 1]
    return sources


def sync(path, sources):
    """Returns (new bytes or None when unchanged, problems)."""
    lines = read_lines(path)
    newline = "\r\n" if lines and lines[0].endswith("\r\n") else "\n"
    problems, out, done, seen = [], [], 0, set()
    for block_id, first, last in find_blocks(lines, path):
        source = sources.get(block_id)
        if source is None:
            problems.append(f"{path}: unknown helper {block_id}")
            continue
        for line in source:
            required = REQUIRES.match(line)
            for need in required.group(1).split(",") if required else []:
                if need.strip() not in seen:
                    problems.append(f"{path}: {block_id} needs {need.strip()} above it")
        seen.add(block_id)
        out += lines[done:first]
        out += [line + newline for line in source]
        done = last + 1
    out += lines[done:]
    new = "".join(out).encode("latin-1")
    return (None if new == path.read_bytes() else new), problems


def main():
    bundle = pathlib.Path(__file__).resolve().parent.parent
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("folders", nargs="+", type=pathlib.Path)
    parser.add_argument("--check", action="store_true", help="report only, write nothing")
    parser.add_argument("--core", type=pathlib.Path, default=bundle / "core")
    parser.add_argument("--config", type=pathlib.Path, default=bundle / "config")
    args = parser.parse_args()

    try:
        for folder in (args.core, args.config, *args.folders):
            if not folder.is_dir():
                raise ValueError(f"{folder} is not a folder")
        sources = load_sources(args.core, args.config)
        stale, problems = 0, []
        for folder in args.folders:
            for path in scripts_in(folder):
                new, found = sync(path, sources)
                problems += found
                if new is None or found:
                    continue
                stale += 1
                print(("stale " if args.check else "updated ") + str(path))
                if not args.check:
                    path.write_bytes(new)
    except ValueError as error:
        print(error, file=sys.stderr)
        return 2
    for problem in problems:
        print(problem, file=sys.stderr)
    if problems:
        return 2
    return 1 if args.check and stale else 0


if __name__ == "__main__":
    sys.exit(main())
