#!/usr/bin/env bash
# Suruh AI — sediakan enjin sekali setiap sesi, dan semak semua keperluan.
#   bash <SKILL_DIR>/scripts/sedia.sh
# Hasil:
#   ~/.suruh-ai/enjin   salinan skill yang boleh ditulis (pek premium/tema di-unzip ke sini)
#   ~/suruh-ai-kerja    folder kerja (video masuk, projek, render)
# Baris terakhir sentiasa "SUR=..." supaya Claude tahu folder enjin.
set -u
SKILL_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SUR="${SURUH_HOME:-$HOME/.suruh-ai/enjin}"
KERJA="${SURUH_KERJA:-$HOME/suruh-ai-kerja}"
OK=1
say(){ printf '%s\n' "$*"; }

# 1) salinan enjin yang boleh ditulis (folder skill mungkin baca sahaja bila dipasang melalui claude.ai)
mkdir -p "$SUR" "$KERJA/in"
if [ "$SKILL_DIR" != "$SUR" ]; then
  chmod -R u+w "$SUR" 2>/dev/null || true
  cp -R "$SKILL_DIR/." "$SUR/" 2>/dev/null || { say "GAGAL: tak dapat salin enjin ke $SUR"; OK=0; }
fi
chmod -R u+w "$SUR" 2>/dev/null || true
chmod +x "$SUR"/scripts/*.sh 2>/dev/null || true

# 2) alat asas
for t in ffmpeg ffprobe node npx python3 curl; do
  command -v "$t" >/dev/null 2>&1 || { say "TIADA: $t"; OK=0; }
done
python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3,10) else 1)' || { say "Python 3.10+ diperlukan"; OK=0; }

# 3) rangkaian (disemak dahulu supaya pengguna tak tunggu lama): Google Drive (video) dan Hugging Face (model transkrip)
net(){ # host url -> 0 boleh, 1 disekat
  code=$(curl -s -o /dev/null -m 15 -w '%{http_code}' "$2" 2>/dev/null); [ "$code" != "000" ] && [ "$code" != "403" ]
}
BLOCK=""
net drive "https://drive.usercontent.google.com/" || BLOCK="$BLOCK drive.usercontent.google.com"
net hf "https://huggingface.co/api/models/Systran/faster-whisper-small" || BLOCK="$BLOCK huggingface.co"
if [ -n "$BLOCK" ]; then
  OK=0
  say "RANGKAIAN_DISEKAT:$BLOCK"
  say "BETULKAN (sekali sahaja): dalam sesi ini tekan menu ⋯ sebelah tajuk sesi -> Edit environment"
  say "  -> Network access: pilih 'Full' -> Save. Kemudian buka SESI BAHARU, tampal arahan sekali lagi (dan upload semula video jika tadi anda upload dalam chat)."
  say "  (Atau kekal 'Limited' dan isi Allowed domains: drive.google.com, drive.usercontent.google.com, *.googleusercontent.com, huggingface.co, *.huggingface.co, *.hf.co)"
else
  say "ok: rangkaian (Drive + model transkrip)"
fi

# 4) pakej Python (numpy wajib; faster-whisper untuk transkrip)
python3 -c 'import numpy' 2>/dev/null || python3 -m pip install -q numpy 2>/dev/null || python3 -m pip install -q --break-system-packages numpy 2>/dev/null
python3 -c 'import numpy' 2>/dev/null || { say "GAGAL: numpy tak dapat dipasang"; OK=0; }
python3 -c 'import faster_whisper' 2>/dev/null || python3 -m pip install -q faster-whisper 2>/dev/null || python3 -m pip install -q --break-system-packages faster-whisper 2>/dev/null
python3 -c 'import faster_whisper' 2>/dev/null && say "ok: faster-whisper" || say "AMARAN: faster-whisper tak dapat dipasang (transkrip akan cuba npx hyperframes)"

# 5) renderer HyperFrames (dimuat turun dari npm sekali; Chrome sesi awan digunakan jika ada)
if (cd "$KERJA" && timeout 300 npx --yes hyperframes --version >/dev/null 2>&1); then say "ok: hyperframes"; else say "GAGAL: npx hyperframes tak jalan (semak akses npm)"; OK=0; fi

[ "$OK" = 1 ] && say "SEDIA_LULUS" || say "SEDIA_ADA_MASALAH"
say "KERJA=$KERJA"
say "SUR=$SUR"
