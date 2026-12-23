#!/usr/bin/env python3
import datetime
import json
import os
import re
import sys


def main() -> None:
    if len(sys.argv) < 2:
        sys.exit(1)

    base = sys.argv[1]
    print("__NEW__\t+ Начать новую сессию")
    if not os.path.isdir(base):
        sys.exit(0)

    entries = []
    for name in os.listdir(base):
        p = os.path.join(base, name)
        if os.path.isdir(p):
            uid = name
            jsonl = os.path.join(p, f"{uid}.jsonl")
        elif name.endswith(".jsonl"):
            uid = name[:-6]
            jsonl = p
        else:
            continue
        if not os.path.isfile(jsonl):
            continue
        mtime = os.path.getmtime(jsonl)
        preview = ""
        try:
            with open(jsonl, "r", errors="ignore") as f:
                for line in f:
                    obj = json.loads(line)
                    if obj.get("role") == "user":
                        parts = obj.get("message", {}).get("content", [])
                        text = " ".join(
                            c.get("text", "") for c in parts if isinstance(c, dict)
                        )
                        m = re.search(
                            r"<user_query>\s*(.*?)\s*</user_query>", text, re.S
                        )
                        if m:
                            text = m.group(1)
                        preview = " ".join(text.split())[:80]
                        break
        except Exception:
            pass
        dt = datetime.datetime.fromtimestamp(mtime).strftime("%Y-%m-%d %H:%M")
        entries.append((mtime, uid, f"{dt}  {uid[:8]}  {preview}"))

    for _, uid, label in sorted(entries, key=lambda x: x[0], reverse=True):
        print(f"{uid}\t{label}")


if __name__ == "__main__":
    main()
