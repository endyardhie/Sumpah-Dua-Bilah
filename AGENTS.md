# SUMPAH DUA BILAH - aturan proyek

Game Android 3D, orang pertama, satu duel pedang melawan satu bos ninja, dengan sinematik pembuka dan penutup. Rancangan lengkap ada di `RANCANGAN.md`. Baca dulu sebelum mengerjakan apa pun.

Pemilik proyek bukan programmer. Jelaskan hasil dalam Bahasa Indonesia sederhana dan kerjakan sendiri semua langkah teknis yang bisa dikerjakan.

## Larangan mutlak
1. **Tidak ada wajah.** Semua tokoh memakai topeng polos atau penutup kepala penuh. Tidak ada mata, hidung, mulut, atau ukiran wajah pada topeng, patung, poster, dan ikon.
2. **Tidak ada musik.** Tidak ada lagu, melodi, tabuhan berirama, atau jingle. Hanya suara alam, efek suara, dan dialog.
3. **Tidak ada TTS perangkat.** Dialog memakai file rekaman. Kalau file belum ada, tampilkan subtitle tanpa suara dan catat di laporan.
4. **Darah secukupnya.** Percikan dan noda boleh. Tidak ada potongan tubuh, organ, atau penyiksaan. Harus ada tombol untuk mematikan darah.
5. **Jangan meniru game atau film lain:** nama, tokoh, lambang, dan adegan harus buatan sendiri.
6. **Jangan commit rahasia:** keystore, password, token.
7. **Jangan tambah** SDK iklan, analitik, login, atau izin Android tanpa persetujuan pemilik.

## Teknologi
- Godot 4 versi stabil terbaru, dikunci di `.godot-version`. GDScript bertipe statis. Renderer Mobile. Landscape. Offline.
- Nama paket: `id.noken.sumpahduabilah`.
- Semua angka pertarungan ada di `data/combat.json`. Semua dialog ada di `data/dialogue.json`.

## Aset
- Catat setiap aset di `ASSETS.md`: nama, sumber, lisensi, tanggal. Utamakan CC0. Tolak lisensi non-komersial.
- File mentah karakter dan animasi tidak boleh masuk repo public.
- Kalau aset belum ada, pakai pengganti sederhana dan tulis di `ASSETS-KURANG.md`. Jangan diam-diam menganggapnya selesai.

## Cara kerja
- Satu fase per sesi. Jangan lompat fase.
- Sebelum bilang selesai: jalankan tes, jalankan game tanpa error, ambil screenshot, lihat hasilnya, dan cocokkan dengan kriteria fase itu.
- Kalau sesuatu hanya bisa diuji di HP asli, katakan terus terang dan beri langkah ujinya.
- Perbarui `PROGRESS.md` di akhir sesi.
