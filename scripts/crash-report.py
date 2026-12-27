#!/usr/bin/env python3
"""Prints what a crash report of macOS (.ips) says of the crash: why, and the frames of the thread that crashed.

    scripts/crash-report.py <report.ips>
"""
import json
import sys

text = open(sys.argv[1], errors="replace").read()
_, _, body = text.partition("\n")   # the first line is a summary of its own
report = json.loads(body)
print(report.get("procName"), report.get("captureTime"))
for key in ("exception", "termination", "asi", "lastExceptionBacktrace"):
    if key in report:
        print(f"{key}: {json.dumps(report[key])}")
images = report.get("usedImages", [])
for thread in report.get("threads", []):
    if not thread.get("triggered"):
        continue
    print("crashed:", thread.get("name") or thread.get("queue") or thread.get("id"))
    for number, frame in enumerate(thread.get("frames", [])):
        image = images[frame["imageIndex"]].get("name", "?") if frame.get("imageIndex", -1) < len(images) else "?"
        where = f"{frame.get('symbol', '?')} + {frame.get('symbolLocation', 0)}"
        line = f" ({frame['sourceFile']}:{frame.get('sourceLine')})" if "sourceFile" in frame else ""
        print(f"  {number:2} {image}  {where}{line}")
