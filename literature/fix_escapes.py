import re
with open('extract_tables.py', 'r') as f:
    content = f.read()
content = content.replace('\\\\', '\\')
with open('extract_tables.py', 'w') as f:
    f.write(content)
print('Fixed all double-escaped backslashes')