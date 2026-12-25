"""zip.py <dir> <zip>: the same files give the same zip, byte for byte (sorted names, fixed times, Unix modes)."""
import os, sys, zipfile
src, out = sys.argv[1:]
files = sorted(os.path.relpath(os.path.join(d, f), src) for d, _, fs in os.walk(src) for f in fs)
with zipfile.ZipFile(out + ".tmp", "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
    for f in files:
        path = os.path.join(src, f)
        info = zipfile.ZipInfo(f, (2026, 1, 1, 0, 0, 0))
        info.create_system = 3
        info.compress_type = zipfile.ZIP_DEFLATED
        info.external_attr = (0o100755 if os.access(path, os.X_OK) else 0o100644) << 16
        with open(path, "rb") as r: z.writestr(info, r.read())
os.replace(out + ".tmp", out)
