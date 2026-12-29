#!/usr/bin/env python3
"""Fails if any NEXT_PUBLIC_ variable name looks like a secret (rule 1.4)."""
import re, sys
from pathlib import Path

bad = []
for f in Path(".").rglob(".env*"):
    if "node_modules" in f.parts or not f.is_file():
        continue
    for line in f.read_text(errors="ignore").splitlines():
        m = re.match(r"\s*(NEXT_PUBLIC_[A-Z0-9_]*(SECRET|KEY|TOKEN|PASSWORD)[A-Z0-9_]*)\s*=", line)
        if m and m.group(1) != "NEXT_PUBLIC_POSTHOG_KEY":  # PostHog project keys are public by design
            bad.append(f"{f}: {m.group(1)}")
print("\n".join(bad) or "ok")
sys.exit(1 if bad else 0)
