# Cara pasang dan guna Suruh AI (dari phone)

Skill ini bernama **`suruh-ai-edit-video`**. Arahan dari dashboard sentiasa bermula dengan **`Suruh AI:`**, jadi Claude tahu nak guna skill ini, bukan skill video lain yang anda mungkin sudah pasang.

## Yang anda perlukan
- Akaun **Claude** yang ada Claude Code (Pro atau lebih tinggi).
- Akaun **GitHub** percuma.

## Pasang (sekali sahaja, ±5 minit)
1. Buka https://github.com/kuasainstagram-jpg/suruh-ai dan tekan **Fork** → **Create fork**. Skill sudah ada di dalam repo ini.
2. Buka app **Claude** → tab **Code**. Kali pertama, sambungkan GitHub bila diminta, kemudian pilih repo **suruh-ai** (fork anda).
3. **Buka akses rangkaian** supaya Claude boleh ambil video dari Google Drive dan muat turun model transkrip:
   ketik nama environment di bawah kotak mesej (biasanya **Default**) → ikon tetapan → **Network access** → pilih **Full** → **Save**.
   Jika sesi sudah berjalan: menu **⋯** sebelah tajuk sesi → **Edit environment** → **Network access: Full** → Save, kemudian buka sesi baharu.

## Guna
1. Di [suruhaieditvideogunaphone.com](https://suruhaieditvideogunaphone.com), pilih gaya dan tekan **Salin arahan**.
2. Dalam Claude → Code (repo suruh-ai anda), tampal arahan itu, tambah **link Google Drive** video anda (akses fail: *Sesiapa yang ada pautan*) atau upload video terus dalam chat.
3. Tunggu ±5–10 minit. Claude akan hantar MP4, atau beri link GitHub untuk muat turun.

Contoh arahan:
```
Suruh AI: edit video saya guna skill suruh-ai-edit-video.
Gaya: H01 C01 K04 X03 E02
Video: https://drive.google.com/file/d/....../view
Format: 9:16 (1080×1920). Kekalkan suara asal saya.
```

## Jika ada masalah
- **"RANGKAIAN_DISEKAT"** atau **"TRANSKRIP_GAGAL"**: langkah 3 di atas belum dibuat. Tukar Network access kepada Full, buka sesi baharu, tampal arahan semula.
- **"Drive memulangkan halaman web"**: tukar akses fail Google Drive kepada *Sesiapa yang ada pautan* (guna link fail, bukan link folder).

## Cara lain: pasang sebagai skill akaun
Muat turun [`dist/suruh-ai-edit-video.zip`](dist/suruh-ai-edit-video.zip) dan upload di claude.ai (bahagian **Skills**, pastikan *code execution* dihidupkan). Skill akan ada dalam setiap sesi Claude Code anda. Anda masih perlu buka sesi Code dengan mana-mana repo dan tetapkan Network access: Full seperti langkah 3.
