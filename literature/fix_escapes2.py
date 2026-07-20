import re as re_module
with open('extract_tables.py', 'r') as f:
    content = f.read()

# Fix all double-escaped backslashes: \\s -> \s, \\d -> \d, etc.
# We need to be careful to only fix regex patterns, not actual double backslashes
# Strategy: replace double backslashes that are followed by regex metacharacters
content = content.replace('\\\\s', '\\s')
content = content.replace('\\\\d', '\\d')
content = content.replace('\\\\w', '\\w')
content = content.replace('\\\\b', '\\b')
content = content.replace('\\\\n', '\\n')
content = content.replace('\\\\x', '\\x')
content = content.replace('\\\\u', '\\u')
content = content.replace('\\\\p', '\\p')
content = content.replace('\\\\[', '[')
content = content.replace('\\\\]', ']')
content = content.replace('\\\\(', '(')
content = content.replace('\\\\)', ')')
content = content.replace('\\\\{', '{')
content = content.replace('\\\\}', '}')
content = content.replace('\\\\.', '.')
content = content.replace('\\\\-', '-')
content = content.replace('\\\\_', '_')
content = content.replace('\\\\^', '^')
content = content.replace('\\\\%', '%')
content = content.replace('\\\\\\/', '/')

with open('extract_tables.py', 'w') as f:
    f.write(content)

print('Fixed all double-escaped backslashes')

# Verify first few lines
with open('extract_tables.py', 'r') as f:
    lines = f.readlines()
print(f'File has {len(lines)} lines')
for i, line in enumerate(lines[:30], 1):
    print(f'{i}: {repr(line[:80])}')