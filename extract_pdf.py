import sys
import io
sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')

import pypdf
reader = pypdf.PdfReader(r'd:\chips\Rainfall Monitoring System - MVP Design Document.pdf')
text = ''
for i, page in enumerate(reader.pages):
    text += f'\n=== PAGE {i+1} ===\n'
    t = page.extract_text()
    if t:
        text += t
print(text)
