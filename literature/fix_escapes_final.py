#!/usr/bin/env python3
import re as re_mod
with open('extract_tables.py', 'r') as f:
    content = f.read()

# All regex pattern replacements
replacements = {
    '\\\\s': '\\s',
    '\\\\d': '\\d',
    '\\\\w': '\\w',
    '\\\\b': '\\b',
    '\\\\x': '\\x',
    '\\\\u': '\\u',
    '\\\\p': '\\p',
    '\\\\.': '.',
    '\\\\-': '-',
    '\\\\_': '_',
    '\\\\^': '^',
    '\\\\%': '%',
}

for old, new in replacements.items():
    content = content.replace(old, new)

with open('extract_tables.py', 'w') as f:
    f.write(content)

# Verify
with open('extract_tables.py', 'r') as f:
    lines = f.readlines()
print(f'File: {len(lines)} lines')
for i, line in enumerate(lines[:30], 1):
    print(f'{i}: {repr(line[:80])}')