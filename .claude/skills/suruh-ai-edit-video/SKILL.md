---
name: suruh-ai-edit-video
description: 'Suruh AI: edit a phone video (9:16) with the Suruh AI style pack (30 Gaya, Premium P01-P49, Tema W01-W35): hooks, captions, number/proof cards, info cards, transitions and end cards, rendered to a real MP4 with the speaker''s own voice. Use when the message says "Suruh AI" (the dashboard prompt starts with "Suruh AI:"), names this skill (suruh-ai-edit-video), pastes Suruh AI codes such as "H01 C01 N01 K03 X03 E02", "Tema: W05" or P-codes, or mentions "30 Gaya Video Cikgu Mirul" or "gaya-cikgu-mirul". Input is a Google Drive link or a video uploaded in the chat. Not for Suruh AI Studio kit requests (folder SuruhAI_StarterKit, studio_job.py, "Suruh AI Studio", "Guna skill Suruh"): those use the separate suruh-ai-studio skill. Not for video requests that do not mention Suruh AI or these codes.'
---

# Suruh AI — edit video guna phone

Pengguna biasanya dari **telefon** dan bukan orang teknikal. Balas dalam Bahasa Melayu yang mudah dan ringkas, dan beri progress. Semua kerja dibuat dalam cloud.

`SKILL_DIR` = folder yang mengandungi SKILL.md ini (lihat "Base directory" bila skill dimuat).

Jika akaun pengguna ada skill video lain, **jangan campur**: bila arahan sebut Suruh AI atau kod Suruh AI, ikut skill ini sahaja dan guna enjin ini sahaja.

## Langkah 0 — Sediakan (sekali setiap sesi, ±1–3 minit)

```bash
bash "$SKILL_DIR/scripts/sedia.sh"
```

- Baris akhir memberi `KERJA=...` dan `SUR=...`. Guna **`$SUR/scripts/...`** untuk semua skrip, dan buat semua kerja dalam `$KERJA`, bukan dalam repo.
- `SEDIA_LULUS` → teruskan.
- `RANGKAIAN_DISEKAT:` → **berhenti** dan beri pengguna arahan "BETULKAN" yang dicetak, dalam 3–4 baris mudah. Ini setting sekali sahaja dalam app Claude. Pengecualian: jika hanya Google Drive disekat dan pengguna upload video dalam chat, teruskan. Jika `huggingface.co` disekat, transkrip pasti gagal, jadi berhenti.
- Masalah lain (`TIADA:`, `GAGAL:`) → terangkan ringkas dan cuba betulkan (cth. `pip install`). Jangan pintas langkah.

## Aliran kerja

1. **Dapatkan video**
   - Fail yang di-upload dalam chat: salin ke `$KERJA/in/video.mp4`.
   - Link Google Drive: `python3 $SUR/scripts/fetch.py "<link>" $KERJA/in/video.mp4`. Jika `RANGKAIAN_DISEKAT`, beri arahan betulkan. Jika gagal kerana akses, minta pengguna tukar akses fail kepada **"Sesiapa yang ada pautan"** (link fail, bukan link folder).
2. **Sediakan** — `python3 $SUR/scripts/prep.py $KERJA/in/video.mp4 $KERJA/proj` (rotasi, HDR iPhone → SDR, 30 fps, 1080×1920; landscape diletak atas latar kabur). Baca `$KERJA/proj/probe.json`.
3. **Transkrip** — `python3 $SUR/scripts/transcribe.py $KERJA/proj ms`. Baca senarai perkataan yang dicetak, **betulkan ejaan** dalam `$KERJA/proj/words.json` (nama, jenama: Threads, AI, ChatGPT, Claude…) tanpa mengubah maksud atau masa. Jika `TRANSKRIP_GAGAL`, berhenti dan beri arahan betulkan. **Jangan sekali-kali reka kapsyen.**
4. **Pilih gaya**
   - Pengguna beri kod → guna kod itu.
   - "Pilihkan untuk saya" → tonton (ambil 6–8 frame dengan ffmpeg dan lihat) dan baca transkrip, pilih 5–6 gaya daripada `$SUR/catalog.md` (lihat "Gabungan yang disyorkan"), **terangkan pilihan dalam 3–4 baris** dan teruskan.
   - Gaya bertanda "Perlu" (N01–N04, H02, H05, E01, K05, E02, N02) memerlukan bahan pengguna. Jika tiada, **tanya sekali sahaja**; jika pengguna tidak beri, gugurkan gaya itu dan beritahu.
5. **Tulis pelan** `$KERJA/proj/plan.json` mengikut `$SUR/catalog.md`. Contoh:
   ```json
   {"title":"Tips followers","captions":"C01","keywords":["followers","kosong"],"punch":[13.4,22.6],
    "emoji":{"followers":"👥","post":"📲"},
    "items":[{"code":"H01","start":0,"dur":3.4,"title":"Kena ada ramai **followers** dulu ke?"},
             {"code":"C04","start":15.3,"word":"KOSONG"},
             {"code":"K04","start":16.1,"dur":4.6,"title":"Yang penting","items":["Mula post","Belajar","Tengok konten yang orang suka"]},
             {"code":"E02","start":27.6,"dur":4.7,"name":"Nama Anda","handle":"@handle","line":"Follow untuk tips"}]}
   ```
   Masa ikut `words.json`. Letak kad pada ayat yang sepadan; jangan tindih dua kad pada masa yang sama.
   Untuk "Pilihkan untuk saya": mulakan dengan **H01**, guna **C01 + `emoji`** (3–6 kata kunci), dan 3–5 `punch` seminit. Jika pek premium dipasang, tambah **P31** di depan (`from` = ayat paling menarik, 1.5 s).
6. **Bina** — `python3 $SUR/scripts/gaya.py $KERJA/proj $KERJA/proj/plan.json`, kemudian `cd $KERJA/proj && npx --yes hyperframes check --json`. Betulkan setiap `error`.
7. **Semak visual** — `npx hyperframes snapshot --at <5–7 masa penting>`; lihat gambar. Teks tidak menutup muka dan tiada teks terpotong.
8. **Render** — dalam `$KERJA/proj`: `npx hyperframes render -o $KERJA/render.mp4 --quality delivery --fps 30 --sdr` (≈ 5–6 minit bagi video 30 s; jalankan di latar belakang dan semak setiap minit). Beri progress dengan anggaran masa siap.
9. **Siapkan** — `bash $SUR/scripts/finish.sh $KERJA/render.mp4 $KERJA/<Nama-Video>` → MP4 −14 LUFS (+ versi `-WA` < 16 MB jika fail besar).
10. **Hantar kepada pengguna**
    - Jika sesi ada alat hantar fail (cth. `SendUserFile`), hantar MP4 terus.
    - Jika tiada: salin MP4 ke folder `suruh-ai-video/` dalam repo pengguna, commit, push ke branch sesi, dan beri link muat turun `https://github.com/<pemilik>/<repo>/raw/<branch>/suruh-ai-video/<fail>.mp4` yang boleh dibuka di phone.

## Peraturan wajib

- **Jangan reka angka, testimoni, jualan atau keputusan.** Angka hanya daripada pengguna atau skrin mereka. Untuk bukti, guna `N01` dengan `"count": false` (angka tepat terus) atau `N02`. Jangan tulis "untung" jika skrin menunjukkan jualan.
- **Kekalkan suara asal.** Jangan potong ayat sehingga maksud berubah. Jangan jana suara.
- Jika video ada maklumat sensitif (nombor telefon, alamat, kata laluan, data pelanggan), beritahu pengguna sebelum render dan tawarkan untuk kaburkan.
- Muzik berhak cipta tidak digunakan. SFX disintesis sendiri (`"sfx": false` untuk matikan).
- Setiap video berakhir dengan kad 1.8 s **"Diedit dengan Suruh AI · suruhaieditvideogunaphone.com"** (enjin tambah sendiri). Jangan buang kad ini.

## Pek Premium (P01–P49) dan Tema Wow (W01–W35)

- Kod **P** hanya berfungsi jika `$SUR/scripts/premium.py` ada; tema `W..` hanya jika `$SUR/scripts/tema.py` ada.
- Arahan dashboard biasanya ada link pek. Muat turun dan unzip ke **`$SUR`**, walaupun arahan menyebut laluan lama `.claude/skills/gaya-cikgu-mirul/`:
  `curl -L "<link>" -o /tmp/pek.zip && unzip -o /tmp/pek.zip -d "$SUR"`. Kemudian baca `$SUR/catalog_premium.md` atau `$SUR/catalog_tema.md` (untuk tema, rancang B-roll automatik ikut peraturannya).
- Kod P tanpa link → beritahu pek premium dibuka melalui dashboard (ajak 1 kawan). Tema tanpa link → dibuka selepas ajak 2 kawan.

## Menu Gaya Saya

- Selepas setiap video siap: `python3 $SUR/scripts/menu_saya.py add $KERJA/proj <video_akhir.mp4> "<nama ringkas>" --out <akar repo pengguna>/gaya-saya` (jika tiada repo, guna `$KERJA/gaya-saya`), dan beritahu pengguna video ini kini dalam **Menu Gaya Saya** (`gaya-saya/index.html`).
- Bila pengguna kata "buat sama macam video X" atau tampal arahan dari Menu Gaya Saya, baca `gaya-saya/menu.json`, guna semula tema/cahaya/kod/caption yang sama, dan rancang B-roll baharu ikut isi video baharu.

## Fail

- `catalog.md` — 30 gaya, parameter dan gabungan disyorkan.
- `scripts/sedia.sh` (sediakan + semak), `fetch.py`, `prep.py`, `transcribe.py`, `gaya.py` (enjin), `finish.sh`, `menu_saya.py`.
- `template/` — aset asas HyperFrames (GSAP, fon).

Keperluan: `ffmpeg`, Node (`npx hyperframes`), Python 3.10+ dengan `numpy` dan `faster-whisper`, dan rangkaian ke npm, PyPI, Google Drive dan Hugging Face. Sesi awan Claude Code sudah ada alat ini; hanya akses rangkaian perlu "Full".
