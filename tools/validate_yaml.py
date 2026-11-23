#!/usr/bin/env python3
"""
Validate that YAML files in repo are syntactically valid using PyYAML if available.
If PyYAML is not installed, the script will exit indicating it could not run full YAML checks.
"""
import glob
import sys
try:
    import yaml
except Exception as e:
    print('PyYAML not installed; skipping YAML syntax validation:', e)
    sys.exit(0)

ok = True
for f in glob.glob('*.yml') + glob.glob('*.yaml'):
    try:
        with open(f, 'r', encoding='utf-8') as fh:
            yaml.safe_load(fh)
        print(f, 'OK')
    except Exception as e:
        print(f, 'YAML ERROR:', e)
        ok = False

if not ok:
    sys.exit(2)
