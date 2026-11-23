#!/usr/bin/env python3
"""
Quick validator for CloudFormation stacks in this repo.

Checks:
- Collects export names (strings using the pattern ${NameTag}-<suffix>) declared under an Export: Name: !Sub ${NameTag}-... block
- Collects import names referenced with !ImportValue / Fn::ImportValue + Fn::Sub ${NameTag}-... pattern
- Reports imports that don't have a matching export.

This is a lightweight, regex/line-based validator (does not parse YAML fully).
"""
import re
from pathlib import Path

root = Path(__file__).resolve().parents[1]

export_pattern = re.compile(r"Name:\s*!Sub\s*['\"]?\$\{NameTag\}-([A-Za-z0-9_-]+)['\"]?")
import_pattern = re.compile(r"\$\{NameTag\}-([A-Za-z0-9_-]+)")

exports = {}  # name -> list of files
imports = {}  # name -> list of files

for path in sorted(root.glob('*.yml')):
    text = path.read_text(encoding='utf-8')
    lines = text.splitlines()
    # find Export blocks
    for i, line in enumerate(lines):
        if line.strip().startswith('Export:') or line.strip().startswith('Export:'):
            # scan next 6 lines for Name: !Sub ${NameTag}-...
            for j in range(1, 7):
                if i + j < len(lines):
                    m = export_pattern.search(lines[i + j])
                    if m:
                        name = m.group(1)
                        exports.setdefault(name, []).append(str(path.name))
                        break

    # find imports (simple - look for !ImportValue or Fn::ImportValue and following lines)
    for i, line in enumerate(lines):
        if '!ImportValue' in line or 'Fn::ImportValue' in line:
            # scan next 4 lines for ${NameTag}-...
            for j in range(1, 5):
                if i + j < len(lines):
                    m = import_pattern.search(lines[i + j])
                    if m:
                        name = m.group(1)
                        imports.setdefault(name, []).append(str(path.name))
                        break

# Print summary
print('Found exports:')
for k, v in exports.items():
    print(f"  {k} -> {v}")

print('\nFound imports:')
for k, v in imports.items():
    print(f"  {k} -> {v}")

# Check for missing
missing = []
for name, files in imports.items():
    if name not in exports:
        missing.append((name, files))

print('\nValidation results:')
if not missing:
    print('  All imports have matching exports (by ${NameTag}-... pattern).')
else:
    print('  Missing exports for the following imported names:')
    for name, files in missing:
        print(f"    {name} imported in {files} but no Export found")
    raise SystemExit(2)
