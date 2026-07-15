#!/bin/bash
set -u

mkdir -p /logs/verifier

pytest /tests/test_outputs.py -rA
status=$?

if [ "$status" -eq 0 ]; then
  echo 1 > /logs/verifier/reward.txt
else
  echo 0 > /logs/verifier/reward.txt
fi

python3 - "$status" <<'PY'
import json
import sys
from pathlib import Path

passed = int(sys.argv[1]) == 0

result = {
    "results": {
        "tool": {
            "name": "pytest"
        },
        "summary": {
            "tests": 5,
            "passed": 5 if passed else 0,
            "failed": 0 if passed else 1,
            "pending": 0,
            "skipped": 0,
            "other": 0,
            "start": 0,
            "stop": 0
        },
        "tests": []
    }
}

Path("/logs/verifier/ctrf.json").write_text(json.dumps(result, indent=2))
PY

exit "$status"
