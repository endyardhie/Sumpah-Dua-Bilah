# Kemajuan

## Sesi 1 (24 Desember 2026): Fase 1, ditambah poster, ikon, dan APK uji

**Sudah jalan**
- Semua gerakan pemain bagian 5 kecuali skill dan labu obat (Fase 2): jalan, tebasan ringan 3 rangkaian, tebasan berat searah geseran, tangkis, tangkis sempurna, hindar.
- Oboro dengan 4 serangan: tebas silang, rangkaian tiga, tusukan, serangan maut. Bisa goyah dan bisa menahan tebasan.
- Bagian 7: jeda kena, percikan api di titik temu bilah, getar, guncangan kamera, reaksi per bagian tubuh, darah dan noda, jubah robek dan goresan lengan di HP 60%/25%, efek HP rendah.
- Layar judul sederhana, jeda, setelan (darah, guncangan, kilatan, getar), layar kalah dengan Coba Lagi, layar menang sementara.
- `build/SumpahDuaBilah.apk`, `art/poster.png` (2000x3000), `art/ikon_512.png`.

**Sudah diperiksa di komputer**
- 63 tes otomatis lulus, termasuk duel penuh, jangkauan setiap serangan, dan sentuhan dua jari.
- Pemain tiruan: pemula menang 16%, terbiasa dan mahir 100% (25 duel per gaya). Asal pencet dan terus menahan tangkis selalu kalah.
- APK: tanpa izin Android sama sekali, target API 36, hanya HP 64-bit (arm64).

**Belum bisa diperiksa tanpa HP asli**
- Rasa sentuhan, getar, kelancaran (fps), panas, suara lewat speaker/headphone, posisi tombol pada layar berponi.

**Keputusan yang diambil**
- Semua angka, termasuk milik bos, ada di `data/combat.json` (sesuai AGENTS.md), jadi `boss.json` tidak dibuat.
- Tusukan hanya bisa ditahan tangkis sempurna; tangkis biasa tembus. Rancangan menyarankan "hindar ke samping".
- Stamina kurang dari 15 saat menangkis: tangkisan jebol dan kerusakan masuk penuh.
- Oboro menahan 40% tebasan yang sudah ia lihat selama 0,25 detik.
- Getar memakai umpan balik sentuh bawaan Android, bukan izin VIBRATE. HP yang mematikan "getar saat disentuh" tidak akan bergetar.
- Langkah maju tebas silang, rangkaian tiga, dan maut diperpanjang menjadi 2,0 / 1,8 / 3,0 m karena sebelumnya tidak sampai ke pemain.

**Perlu perhatian di Fase 2**
- Duel pemain tiruan selesai sekitar 1 menit, targetnya 3-4 menit. Hitung ulang setelah 3 fase bos, ilusi, dan asap ada.

## Perintah
- Tes: `godot --headless --fixed-fps 60 --path . res://tests/run_tests.tscn`
- Angka keseimbangan: `godot --headless --fixed-fps 60 --path . res://tests/balance.tscn`
- Screenshot: `godot --path . res://tools/capture_shots.tscn`
- Poster dan ikon: `godot --rendering-method forward_plus --path . res://tools/render_art.tscn`
- APK: `tools/build_apk.sh`
