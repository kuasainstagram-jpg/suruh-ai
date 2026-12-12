"""Download a video from a Google Drive share link (file must be 'Anyone with the link').
python3 fetch.py <drive link or file id> <out.mp4>"""
import re, subprocess, sys
link, out = sys.argv[1], sys.argv[2]
m = re.search(r"/d/([A-Za-z0-9_-]{20,})", link) or re.search(r"[?&]id=([A-Za-z0-9_-]{20,})", link) or re.fullmatch(r"([A-Za-z0-9_-]{20,})", link)
if not m:
    sys.exit("Link Google Drive tidak dikenali. Guna link fail (…/file/d/<ID>/view), bukan link folder.")
fid = m.group(1)
url = f"https://drive.usercontent.google.com/download?id={fid}&export=download&confirm=t"
r = subprocess.run(["curl", "-sSL", "--fail", "--retry", "2", "--max-time", "1800", url, "-o", out], capture_output=True, text=True)
if r.returncode != 0:
    err = (r.stderr or "").strip()
    if "403" in err or "CONNECT" in err or "Could not resolve" in err or r.returncode in (5, 6, 7, 56):
        sys.exit("RANGKAIAN_DISEKAT: sesi ini tak dibenarkan buka Google Drive.\n"
                 "Betulkan sekali: dalam sesi ini tekan menu ⋯ sebelah tajuk sesi -> Edit environment -> Network access: Full -> Save, kemudian buka sesi baharu dan tampal arahan semula (upload semula video jika perlu). Atau upload video terus dalam chat ini.\n" + err)
    sys.exit("Muat turun gagal: " + err + "\nPastikan akses fail = 'Sesiapa yang ada pautan' (Anyone with the link).")
head = open(out, "rb").read(512)
if head.lstrip().startswith(b"<"):
    sys.exit("Drive memulangkan halaman web, bukan video. Pastikan akses fail = 'Sesiapa yang ada pautan' (Anyone with the link).")
print("ok", out)
