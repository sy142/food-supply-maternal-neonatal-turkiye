"""Figür ve docx adımlarında kullanılan Python ortamının sürüm kaydı (Results/python_ortam.txt)."""
import importlib.metadata as md
import platform
import sys

PAKETLER = ["matplotlib", "numpy", "pandas", "fonttools", "colorspacious", "python-docx", "lxml", "Pillow", "pywin32", "pymupdf"]
print("Python", sys.version.split()[0], "|", platform.platform())
kurulu = {d.metadata["Name"].lower(): d.version for d in md.distributions() if d.metadata["Name"]}
for p in PAKETLER:
    if p.lower() in kurulu:
        print(p, kurulu[p.lower()])
