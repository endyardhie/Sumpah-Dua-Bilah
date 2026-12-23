<div align="center">

<img src="art/ikon_512.png" width="112" alt="Ikon Sumpah Dua Bilah: keping kayu terbelah dan dua pedang bersilang">

# ⚔️ Sumpah Dua Bilah

### Satu duel. Satu sumpah.

Game duel pedang 3D orang pertama untuk Android.<br>
Hadapi ninja yang pernah jadi saudaramu.

![Android](https://img.shields.io/badge/Android-64--bit-3DDC84?logo=android&logoColor=white)
![Godot](https://img.shields.io/badge/Godot-4.7.2-478CBF?logo=godotengine&logoColor=white)
![Lisensi](https://img.shields.io/badge/Lisensi-MIT-c9a227)
![Status](https://img.shields.io/badge/Status-Fase%201%20dari%206-8b2a24)
![Izin](https://img.shields.io/badge/Izin%20Android-0-2f6f6a)

**[📥 Unduh APK](https://github.com/endyardhie/Sumpah-Dua-Bilah/releases/tag/v0.1.0)** &nbsp;·&nbsp; [📖 Cerita](#-cerita) &nbsp;·&nbsp; [🎮 Cara bermain](#-cara-bermain) &nbsp;·&nbsp; [🗺️ Rencana](#️-rencana) &nbsp;·&nbsp; [🛠️ Untuk pengembang](#️-untuk-pengembang)

<img src="docs/poster.jpg" width="480" alt="Poster: Oboro berdiri di depan bulan purnama dengan dua pedang, pohon maple merah di belakangnya">

</div>

---

> [!NOTE]
> Ini **versi uji Fase 1**. Duelnya sudah bisa dimainkan dari awal sampai menang atau kalah. Sinematik, rekaman suara, dan bentuk tokoh yang realistis masih dikerjakan. Bagian yang belum ada selalu diberi tanda 🚧.

## 📖 Cerita

🏔️ Di **Gunung Kuro** berdiri Padepokan Dua Bilah. Guru Genzo membesarkan dua murid: **Kaito**, yang belajar jalan pedang samurai, dan **Oboro**, yang belajar jalan bayangan ninja.

🪵 Suatu hari sang guru membelah satu keping kayu menjadi dua. Masing-masing murid memegang separuhnya, lalu bersumpah akan selalu saling menjaga.

🔥 Sepuluh tahun lalu padepokan itu terbakar. Oboro hilang dan dianggap tewas. Sebenarnya ia selamat, tetapi yakin bahwa ia telah **ditinggalkan di dalam api**.

🌑 Malam ini ia kembali. Ia menculik Guru Genzo dan mengirim separuh keping kayunya yang gosong kepada Kaito. Sebuah tantangan.

### 🎭 Tokoh

| | Tokoh | Siapa dia |
|:-:|---|---|
| 🛡️ | **Kaito** (kamu) | Samurai yang tenang dan lelah. Topeng baja abu-abu polos. |
| 🌘 | **Oboro** (lawan) | Ninja berjubah compang-camping, dua pedang, topeng arang yang retak. |
| 👒 | **Guru Genzo** 🚧 | Guru tua bercaping yang membesarkan keduanya. |

Semua tokoh memakai topeng polos atau penutup kepala. Perasaan mereka terlihat dari **bahasa tubuh**: tangan yang gemetar, bahu yang turun, napas yang berat.

## 🎬 Alur permainan

```mermaid
flowchart TD
    A["🏮 Layar judul"] --> B["🎞️ Sinematik pembuka<br/>(segera hadir)"]
    B --> C["⚔️ Duel di halaman kuil"]
    C -->|HP Kaito habis| D["🌧️ Kau tumbang"]
    D -->|Coba lagi| C
    C -->|HP Oboro habis| E["🙇 Oboro berlutut"]
    E --> F["🌅 Sinematik penutup<br/>(segera hadir)"]
    F --> A
```

| Babak | Yang terjadi | Status |
|---|---|:-:|
| 1️⃣ **Panggilan** | Kenangan dua anak, api, lalu keping kayu gosong yang tiba di tangan Kaito. | 🚧 |
| 2️⃣ **Tangga batu** | Kaito mendaki di antara bambu menuju halaman kuil, tempat Oboro menunggu. | 🚧 |
| 3️⃣ **Ujian** | Duel dimulai. Kabut tenang, serangan jelas, dan kamu belajar membaca gerakannya. | ✅ |
| 4️⃣ **Bayangan** | Hujan turun dan Oboro memecah diri menjadi ilusi. Dengarkan langkah yang asli. | 🚧 |
| 5️⃣ **Amarah** | Badai dan petir. Serangannya lebih cepat, tetapi pertahanannya mulai rapuh. | 🚧 |
| 6️⃣ **Pagi** | Akhir dari sumpah yang patah. | 🚧 |

<details>
<summary>🔓 <b>Bocoran akhir cerita</b> (klik kalau tidak keberatan)</summary>

<br>

Kaito menang, tetapi **tidak membunuh**. Ia menyarungkan pedangnya dan berkata, *"Aku datang untuk membawamu pulang."*

Guru Genzo membuka tas rajutnya. Di dalamnya ada puluhan surat pencarian yang ia tulis setiap tahun selama sepuluh tahun. Oboro akhirnya mengerti bahwa ia tidak pernah ditinggalkan. Pedangnya jatuh ke batu.

Dua keping kayu disatukan kembali, dan mereka bertiga pulang saat matahari terbit.

> *"Sumpah yang patah masih bisa disatukan."*

</details>

## 📸 Tampilan

| | |
|:-:|:-:|
| <img src="docs/judul.jpg" alt="Layar judul dengan Oboro berdiri di samping kuil"><br>🏮 Layar judul | <img src="docs/tebas-silang.jpg" alt="Oboro mengangkat kedua pedangnya"><br>⚔️ Kedua bilah terangkat: bersiaplah menangkis |
| <img src="docs/serangan-maut.jpg" alt="Oboro berkilau merah sebelum serangan maut"><br>🔴 Kilau merah: jangan ditangkis, menghindarlah | <img src="docs/tangkis-sempurna.jpg" alt="Percikan api saat pedang beradu"><br>✨ Percikan saat bilah beradu |

## 🎮 Cara bermain

| | Gerakan | Sentuhan |
|:-:|---|---|
| 🕹️ | **Bergerak** | Geser jempol di sisi kiri layar. Kamera otomatis mengunci Oboro. |
| 🗡️ | **Tebasan ringan** | Ketuk sisi kanan. Ketuk berturut-turut untuk rangkaian tiga. |
| 💥 | **Tebasan berat** | Geser sisi kanan. Arah tebasan mengikuti arah jarimu. |
| 🛡️ | **Tangkis** | Tahan tombol TANGKIS. |
| ✨ | **Tangkis sempurna** | Tekan TANGKIS tepat sebelum pedang mengenaimu. |
| 💨 | **Menghindar** | Tombol HINDAR sambil mengarahkan jempol kiri. |

### 👁️ Baca gerakan Oboro

| Tanda | Serangan | Jawabanmu |
|---|---|---|
| ⚔️ Kedua bilah terangkat | Tebas silang | 🛡️ Tangkis |
| 😤 Tarikan napas kasar | Rangkaian tiga | 🛡️ Tangkis tiga kali, ikuti iramanya |
| ⚪ Kilau putih, pedang ditarik ke pinggang | Tusukan | 💨 Hindar ke samping |
| 🔴 Kilau merah dan baja melengking | **Serangan maut** | 💨 **Hanya bisa dihindari** |

### 💡 Kiat

- 🟡 Tiap tangkis sempurna mengisi garis keemasan di bawah HP Oboro. Saat penuh, ia **goyah 3 detik** dan menerima kerusakan 1,5 kali.
- 🔋 Menyerang, menghindar, dan menangkis memakan stamina. Asal pencet hampir pasti kalah.
- ⏳ Setelah setiap serangan Oboro selalu ada celah. Balas di situ.

### 🩸 Isi dan setelan

Game ini berisi kekerasan pedang dan sedikit darah, disarankan untuk **16 tahun ke atas**. Darah bisa dikurangi atau **dimatikan sepenuhnya** di Setelan, begitu juga guncangan kamera, kilatan layar, dan getar.

## 📥 Pasang di HP

1. Buka [halaman rilis](https://github.com/endyardhie/Sumpah-Dua-Bilah/releases/tag/v0.1.0) dan unduh `SumpahDuaBilah-v0.1.0.apk` (32 MB).
2. Buka filenya, lalu izinkan **Instal dari sumber ini** kalau diminta.
3. Mainkan. Pakai headphone kalau ada. 🎧

| | |
|---|---|
| 📱 Perangkat | HP Android 64-bit (arm64), sebaiknya mendukung Vulkan |
| 🌐 Internet | Tidak perlu |
| 🔒 Izin | Tidak ada. Tanpa iklan, tanpa login, tanpa pelacak. |

> [!WARNING]
> Versi ini sudah lolos tes di komputer, tetapi **belum pernah diuji di HP asli**. Kalau ada yang tersendat atau tidak jalan, [laporkan di sini](https://github.com/endyardhie/Sumpah-Dua-Bilah/issues) beserta tipe HP-mu.

## 🗺️ Rencana

- [x] **Fase 1: Duel terasa enak.** Gerakan pemain, empat serangan Oboro, rasa pukulan, APK uji.
- [ ] **Fase 2: Bos lengkap.** Tiga babak, ilusi, bom asap, skill ninja, labu obat, tingkat kesulitan.
- [ ] **Fase 3: Tampilan realistis.** Model tokoh, animasi katana, arena foto-scan.
- [ ] **Fase 4: Sinematik.** Pembuka dan penutup, dirender langsung di dalam game.
- [ ] **Fase 5: Suara.** Dialog rekaman manusia dan suara alam. Tanpa musik.
- [ ] **Fase 6: Poles dan rilis.**

Rancangan lengkapnya ada di [RANCANGAN.md](RANCANGAN.md), kemajuan terakhir di [PROGRESS.md](PROGRESS.md), dan aset yang masih dicari di [ASSETS-KURANG.md](ASSETS-KURANG.md).

## 🛠️ Untuk pengembang

Butuh [Godot 4.7.2](https://godotengine.org/download/archive/). Buka folder ini di Godot, lalu tekan F5. Klik dan geser mouse menggantikan jari.

```bash
# Tes otomatis: aturan duel, keadilan bos, sentuhan, dan satu duel penuh
godot --headless --path . --import
godot --headless --fixed-fps 60 --path . res://tests/run_tests.tscn

# Bangun APK (perlu Android SDK dan template ekspor Godot)
tools/build_apk.sh
```

```
📂 data/       Semua angka pertarungan dan dialog (JSON). Ubah rasa duel dari sini.
📂 scripts/    Pemain, Oboro, pertarungan, arena, suara, tampilan
📂 shaders/    Kain sobek, topeng retak, bilah, kabut, langit
📂 tools/      Pembuat tekstur, efek suara, poster, ikon, dan APK
📂 tests/      Tes otomatis dan pengukur keseimbangan
📂 art/        Poster dan ikon ukuran penuh
```

🧩 Semua bentuk 3D, tekstur, dan efek suara di versi ini **dibuat lewat kode**, tanpa aset unduhan.

### 🤝 Ikut membantu

Laporan bug, ide, dan pull request diterima. Mohon jaga aturan utamanya: tidak ada wajah, tidak ada musik, tidak ada suara TTS, darah secukupnya, dan semuanya buatan sendiri. Lengkapnya di [AGENTS.md](AGENTS.md).

## 📜 Lisensi

- Kode, gambar, dan suara game ini: [MIT](LICENSE). Bebas dipakai, diubah, dan dibagikan.
- Huruf Noto: [SIL Open Font License 1.1](assets/fonts/LISENSI-NOTO.txt).
- Dibuat dengan [Godot Engine](https://godotengine.org/license/), © Juan Linietsky, Ariel Manzur, dan kontributor Godot (MIT).

<div align="center">
<br>

*"Dulu, kami dua anak dengan satu sumpah."*

🪵 ⚔️ 🪵

</div>
