# SUMPAH DUA BILAH - Rancangan Lengkap

Angka di dokumen ini adalah **nilai awal** dan disetel ulang setelah dicoba di HP.

## Isi
1. Ringkasan
2. Cerita dan tokoh
3. Alur game
4. Sinematik pembuka
5. Pertarungan: pemain
6. Pertarungan: bos
7. Rasa pukulan dan darah
8. Kalah dan menang
9. Sinematik penutup
10. Dialog dan suara tokoh
11. Suara alam dan efek
12. Tampilan
13. Aset yang dibutuhkan
14. Struktur teknis dan performa
15. Fase kerja dan prompt
16. Play Store

---

## 1. Ringkasan

| | |
|---|---|
| Genre | Duel pedang orang pertama |
| Isi | 1 sinematik pembuka, 1 pertarungan bos, 1 sinematik penutup |
| Durasi | Sekitar 6 menit jika langsung menang |
| Pertarungan | 3-4 menit |
| Kamera | Orang pertama saat bertarung, kamera film saat sinematik |
| Target usia | 16 tahun ke atas, karena ada darah |

**Prinsip:** satu arena, dua petarung, dan kualitas setinggi mungkin. Jangan menambah level, musuh, atau senjata.

## 2. Cerita dan tokoh

Di Gunung Kuro berdiri Padepokan Dua Bilah. Guru Genzo membesarkan dua murid: **Kaito**, yang belajar jalan pedang samurai, dan **Oboro**, yang belajar jalan bayangan ninja. Sang guru membelah satu keping kayu menjadi dua, dan keduanya bersumpah akan selalu saling menjaga.

Sepuluh tahun lalu padepokan terbakar. Oboro hilang dan dianggap tewas. Sebenarnya ia selamat, tetapi yakin telah ditinggalkan. Malam ini ia kembali, menculik Guru Genzo, dan mengirim separuh keping kayunya kepada Kaito sebagai tantangan.

**Akhirnya:** Kaito menang tetapi tidak membunuh. Guru Genzo menunjukkan tas rajut berisi surat pencarian yang ia tulis setiap tahun selama sepuluh tahun. Oboro mengerti, menjatuhkan pedangnya, dan mereka bertiga pulang saat matahari terbit.

| Tokoh | Penampilan | Suara |
|---|---|---|
| **Kaito** (pemain) | Zirah samurai ringan di atas pakaian ninja hitam, topeng baja abu-abu polos tanpa lubang mata | Berat, tenang, lelah |
| **Oboro** (bos) | Jubah hitam compang-camping, tudung, topeng arang polos yang retak, dua bilah pedang | Sangat berat, serak, menahan marah |
| **Guru Genzo** | Jubah abu-abu, caping lebar, kain menutup seluruh wajah | Tua, serak, lembut |
| **Warga desa** | Caping, hanya terlihat dari belakang atau dari jauh | Tidak berbicara |

Emosi disampaikan lewat **bahasa tubuh:** tangan gemetar, bahu turun, napas berat, dan genggaman pedang.

## 3. Alur game

```
Logo -> Judul -> Sinematik pembuka -> Pertarungan
                                        |-- kalah -> Coba Lagi -> Pertarungan (tanpa mengulang sinematik)
                                        |-- menang -> Sinematik penutup -> Kredit -> Judul
```

- Sinematik bisa dilewati dengan menahan layar 1 detik.
- Layar judul: **Mulai**, **Setelan**, dan **Tonton Ulang** (terbuka setelah menang).
- Tingkat kesulitan: Murid, Pendekar (normal), Guru.

## 4. Sinematik pembuka (65 detik)

Dirender langsung di dalam game, bukan file video, supaya tampilannya menyatu dengan pertarungan. Rasio layar lebar dengan pita hitam atas-bawah.

| # | Detik | Gambar | Suara |
|---|---|---|---|
| 1 | 0-7 | Kamera terbang pelan di atas lembah berkabut sebelum fajar. Judul muncul. | Angin gunung, burung malam |
| 2 | 7-15 | Kilas balik: dua anak dari belakang, masing-masing memegang separuh keping kayu. Cahaya hangat. | Jangkrik, D01 |
| 3 | 15-22 | Padepokan terbakar. Kaito kecil menjulurkan tangan. Balok jatuh, layar gelap. | Api, kayu runtuh, D02 |
| 4 | 22-31 | Masa kini. Tangan Kaito menerima separuh keping kayu yang gosong. Tangannya mengepal. | Hujan di atap, D03 |
| 5 | 31-40 | Kaito menaiki tangga batu di antara bambu. Kamera rendah mengikuti kakinya. | Langkah basah, bambu berderit |
| 6 | 40-48 | Halaman kuil. Guru Genzo terikat di tiang. Oboro duduk membelakangi kamera. | Angin berhenti, D04 |
| 7 | 48-58 | Oboro berdiri dan berbalik. Topeng retaknya terkena cahaya. Ia menarik dua bilah. | Baja keluar sarung, D05, D06 |
| 8 | 58-65 | Kamera masuk ke posisi mata Kaito. Tangan mencabut pedang. Kendali diberikan tanpa jeda loading. | D07, satu dentang lonceng kuil |

## 5. Pertarungan: pemain

**HP 100. Stamina 100** (pulih 22 per detik setelah 0,6 detik tidak dipakai).

### Kontrol
| Gerakan | Sentuhan |
|---|---|
| Bergerak | Joystick kiri; kamera otomatis mengunci bos |
| Tebasan ringan | Ketuk sisi kanan |
| Tebasan berat | Geser sisi kanan; arah tebasan mengikuti arah geser |
| Tangkis | Tahan tombol Tangkis |
| Menghindar | Tombol Hindar + arah joystick |
| Skill | 3 tombol kecil, ditambah 1 tombol pamungkas saat siap |
| Minum obat | Tombol labu |

### Serangan dan pertahanan
| Aksi | Kerusakan | Keseimbangan bos | Stamina | Catatan |
|---|---|---|---|---|
| Tebasan ringan | 10 | +4 | 10 | Rangkaian 3 pukulan |
| Tebasan berat | 25 | +12 | 25 | Persiapan 0,45 detik |
| Tangkis biasa | - | - | 15 per serangan | Tetap menerima 20% kerusakan |
| Tangkis sempurna | - | +20 | 0 | Jendela 180 ms, 260 ms di Murid, 130 ms di Guru |
| Hindar | - | - | 20 | Kebal 0,25 detik |

### Skill ninja
| Skill | Efek | Jeda |
|---|---|---|
| **Kilat Bayang** | Melesat menembus bos sambil menebas, 45 kerusakan | 12 d |
| **Shuriken** | 3 lemparan, 8 kerusakan per kena, membatalkan bom asap bos | 6 d |
| **Tabir Asap** | Bos kehilangan jejak 3 detik, tebasan berikutnya 2x | 25 d |
| **Sumpah Dua Bilah** (pamungkas) | Rangkaian 4 tebasan, total 90 | Perlu 5 tangkis sempurna |

**Labu obat:** 2 kali pakai, memulihkan 35 HP. Butuh 1,2 detik dan batal kalau terkena serangan.

## 6. Pertarungan: bos

**HP 600. Keseimbangan 100.** Keseimbangan pulih 5 per detik setelah 2 detik tidak ditekan. Kalau penuh, Oboro goyah 3 detik dan menerima kerusakan 1,5x.

| Serangan | Tanda | Persiapan | Kerusakan | Cara melawan |
|---|---|---|---|---|
| Tebas silang | Kedua bilah terangkat | 0,60 d | 14 | Tangkis |
| Rangkaian tiga | Tarikan napas kasar | 0,50 d, lalu 0,35 d antar serangan | 9 x 3 | Tangkis berirama |
| Tusukan | Bilah ditarik ke pinggang, kilau putih | 0,70 d | 22 | Hindar ke samping |
| Sapuan kaki | Tubuh merendah | 0,55 d | 12 + jatuh | Hindar ke belakang |
| Shuriken | Tangan ke belakang jubah | 0,50 d | 7 x 3 | Tangkis atau hindar |
| Hilang asap | Bom dilempar ke tanah | 0,80 d | 18 dari belakang | Dengarkan arah langkah |
| Serangan maut | Kilau merah + bunyi baja melengking | 1,00 d | 38 | **Hanya** hindar |

| Fase | HP bos | Perubahan |
|---|---|---|
| **1. Ujian** | 100-60% | Kabut tenang. Serangan jelas dan berjarak. Mengajari pemain. |
| **2. Bayangan** | 60-25% | Hujan turun. Muncul 2 ilusi. Yang asli meninggalkan percikan air dan suara langkah. Ilusi pecah dengan satu tebasan. |
| **3. Amarah** | 25-0% | Badai dan petir. Persiapan serangan 15% lebih cepat, tetapi keseimbangannya lebih mudah pecah (+25%). |

**Aturan keadilan:**
- Bos tidak membaca tombol pemain. Ia bereaksi terhadap gerakan yang terlihat, dengan jeda minimal 0,25 detik.
- Tidak ada serangan mematikan dalam satu kali kena dari HP penuh.
- Serangan maut tidak muncul dua kali berturut-turut.
- Setelah rangkaian selesai, selalu ada celah minimal 0,8 detik.

**Akhir duel:** saat HP bos habis, kedua pedang beradu dan waktu melambat. Pemain mengetuk cepat 3 detik. Tidak bisa gagal, hanya menentukan kekuatan adegannya. Pedang Oboro terpental dan topengnya retak lebih lebar, tetapi di baliknya hanya bayangan gelap.

## 7. Rasa pukulan dan darah

Bagian ini lebih menentukan kesan nyata daripada tekstur.

- **Jeda kena:** ringan 50 ms, berat 90 ms, tangkis sempurna 110 ms.
- **Kamera:** guncangan kecil searah serangan. Jangan memutar kamera secara tiba-tiba.
- **Reaksi bos** berbeda untuk kepala, badan, lengan, dan kaki. Animasi rekaman dicampur dorongan fisik.
- **Tangkis:** percikan api tepat di titik temu bilah, ditambah getar HP pendek.
- **Tangan pemain:** ikut bernapas, dan makin gemetar saat HP rendah.
- **Darah:** percikan searah tebasan, noda pada bilah dan batu, lalu terbilas hujan di fase 2. Maksimal 24 noda aktif.
- **Luka bertahap:** jubah Oboro robek dan zirah tangan Kaito tergores di HP 60% dan 25%.
- **HP rendah:** tepi layar menggelap, suara teredam, napas dan detak jantung terdengar.

Setelan: darah (Penuh/Sedikit/Mati), guncangan kamera, kilatan, getar.

## 8. Kalah dan menang

**Kalah:** Kaito jatuh berlutut dan pandangan miring ke tanah basah. Terdengar D13, lalu layar gelap perlahan.
- Tampil **COBA LAGI** dan **KELUAR**, beserta sisa HP bos dan satu petunjuk sesuai penyebab kalah.
- Pertarungan dimulai lagi dalam waktu kurang dari 2 detik, tanpa sinematik.
- Setelah kalah 3 kali, tawarkan tingkat Murid satu kali saja.

**Menang:** langsung menyambung ke sinematik penutup tanpa layar skor. Waktu duel dan jumlah tangkis sempurna ditampilkan setelah kredit.

## 9. Sinematik penutup (55 detik)

| # | Detik | Gambar | Suara |
|---|---|---|---|
| 1 | 0-8 | Oboro berlutut, hujan mereda. Ujung pedang Kaito berhenti di dekat lehernya. | Tetes air, napas berat, D08 |
| 2 | 8-14 | Kaito menurunkan pedang dan memasukkannya ke sarung. | Klik sarung pedang, D09 |
| 3 | 14-25 | Tali Guru Genzo dipotong. Ia membuka tas rajut. Puluhan surat tua terlihat. | Kertas, angin lembut, D10 |
| 4 | 25-34 | Tangan Oboro gemetar memegang surat. Bilahnya jatuh ke batu. | Baja jatuh, D11 |
| 5 | 34-43 | Dua keping kayu disatukan oleh dua tangan. Matahari terbit di belakangnya. | Burung mulai berkicau, D12 |
| 6 | 43-55 | Tiga sosok menuruni tangga menuju desa. Warga menyambut dari jauh. Kamera naik ke langit pagi. | Kicau burung, sungai, tawa jauh |

Teks penutup: *"Sumpah yang patah masih bisa disatukan."*

## 10. Dialog dan suara tokoh

| ID | Tokoh | Kalimat | Arahan |
|---|---|---|---|
| D01 | Kaito | "Dulu, kami dua anak dengan satu sumpah." | Pelan, mengenang |
| D02 | Kaito | "Lalu api mengambil semuanya." | Tertahan |
| D03 | Kaito | "Oboro... kau masih hidup." | Berbisik, tidak percaya |
| D04 | Oboro | "Sepuluh tahun. Akhirnya kau datang." | Dingin, sangat berat |
| D05 | Kaito | "Lepaskan Guru. Ini urusan kita." | Tegas, rendah |
| D06 | Oboro | "Kalian meninggalkanku di dalam api!" | Meledak, suara pecah |
| D07 | Oboro | "Cabut pedangmu." | Menggeram pelan |
| D08 | Oboro | "Selesaikan... Bunuh aku." | Terengah, putus asa |
| D09 | Kaito | "Aku datang untuk membawamu pulang." | Lembut tetapi mantap |
| D10 | Genzo | "Setiap tahun aku mencarimu, Nak. Setiap tahun." | Tua, bergetar |
| D11 | Oboro | "Aku... tidak pernah tahu." | Runtuh, hampir berbisik |
| D12 | Kaito | "Ayo pulang, Saudaraku." | Hangat |
| D13 | Oboro | "Kau masih ragu, Kaito." | Mengejek, saat pemain kalah |
| D14 | Oboro | "Bagus. Sekarang lawan bayanganku." | Masuk fase 2 |
| D15 | Oboro | "Cukup! Kita akhiri di sini!" | Berteriak, masuk fase 3 |

**Suara tanpa kata:** masing-masing 6 variasi untuk teriakan menyerang, erangan kena, napas berat, dan geraman. Direkam untuk Kaito dan Oboro.

### Cara membuat suara manusia yang nyata
Agent coding tidak bisa menghasilkan akting suara sendiri. Pemilik menyiapkan rekamannya dengan salah satu cara:

1. **Rekam orang sungguhan (paling disarankan).** HP di ruangan tenang dengan selimut atau kasur di sekitar, jarak 15-20 cm. Ambil 3 kali per kalimat. Aktingnya lebih penting daripada mikrofonnya.
2. **Rekam sendiri, lalu ubah dengan voice changer AI.** Emosi tetap dari Anda, warna suaranya menjadi berat dan kasar. Pakai paket yang memberi izin komersial.
3. **Suara AI dari teks.** Pakai model ekspresif dan arahan emosi di tabel. Buat beberapa versi dan pilih yang terbaik. Izin komersial tetap wajib.

Jangan meniru suara aktor atau orang lain tanpa izin.

**Format:** `voice/raw/D01.wav` dan seterusnya, mono, 44,1 atau 48 kHz. Suara tanpa kata: `oboro_serang_1.wav`, `kaito_kena_1.wav`, dan seterusnya.

**Pengolahan otomatis (`tools/process_voice`, memakai ffmpeg):**
- Bersihkan hening dan dengung.
- Oboro: turunkan nada 3 semitone tanpa mengubah durasi, tambah serak ringan, dan sedikit efek teredam topeng.
- Kaito: turunkan nada 1-2 semitone.
- Genzo: nada tetap, sedikit serak.
- Samakan kenyaringan, tambah gema halaman terbuka yang tipis, simpan sebagai OGG.
- Simpan aslinya. Jangan menumpuk efek sampai terdengar seperti robot.

## 11. Suara alam dan efek

**Tanpa musik.** Ketegangan dibangun dari perubahan alam:

| Momen | Suara |
|---|---|
| Fase 1 | Angin di bambu, daun, tetes embun, burung malam sesekali |
| Fase 2 | Hujan di batu, air mengalir, angin menguat |
| Fase 3 | Badai, petir, bambu berderak |
| Serangan maut | Semua suara alam hilang 0,4 detik sebelum serangan |
| Penutup | Hujan reda, lalu kicau burung satu per satu |

**Efek:** bilah membelah udara, baja beradu (minimal 8 variasi), tebasan pada kain/zirah, langkah di batu kering dan basah, kain bergerak, sarung pedang, dan bom asap. Posisi suara bos harus terdengar jelas di kiri/kanan headphone, karena dipakai saat fase asap.

## 12. Tampilan

- **Arena:** halaman kuil batu berdiameter 18 m di puncak gunung. Ada bambu, kolam kecil, lentera batu, pohon maple merah, dan jurang berkabut.
- **Waktu:** menjelang fajar yang biru dingin, badai kelabu, lalu matahari terbit keemasan.
- **Acuan gaya:** foto pegunungan berkabut, bukan anime. Warna pakaian kusam, dan merah hanya untuk maple, darah, dan bahaya.
- **Material:** foto-scan PBR untuk batu, kayu, dan tanah. Batu berubah basah secara bertahap saat hujan.
- **Cahaya:** satu matahari/bulan, lightmap untuk arena, dan lentera sebagai cahaya hangat kecil.
- **Kain:** jubah dan tudung bergerak dengan tulang sekunder, bukan simulasi kain penuh.
- **Kamera film:** fokus latar kabur hanya saat sinematik. Grain halus. Tanpa blur berlebihan.
- **HUD minimal:** HP dan stamina di kiri bawah, HP dan keseimbangan bos di atas. Memudar saat tidak dipakai.

### Branding Noken.id
- Logo pembuka maksimal 1,5 detik, dan logo di kredit.
- **Tas rajut** berisi surat adalah benda paling penting di cerita. Bentuknya terinspirasi noken, dengan label anyaman kecil berlogo.
- Tidak ada papan iklan di dunia game, karena akan merusak suasana.

## 13. Aset yang dibutuhkan

**Agent coding tidak bisa membuat manusia realistis dari nol.** Kualitas akhir sangat bergantung pada model dan animasi yang disiapkan di sini.

| Aset | Sumber yang disarankan | Siapa |
|---|---|---|
| Batu, kayu, tanah, langit | Poly Haven, ambientCG (CC0) | Agent |
| Bambu, maple, lentera, kuil | Sketchfab/marketplace dengan lisensi komersial | Pemilik memilih, agent memasang |
| Model Kaito, Oboro, Genzo | Beli di marketplace, atau model humanoid gratis yang dimodifikasi di Blender | Pemilik memilih |
| Tangan orang pertama + sarung tangan | Dari model Kaito atau beli terpisah | Pemilik memilih |
| Animasi pedang | Mixamo, atau paket animasi katana | Pemilik mengunduh |
| Efek suara | Freesound (saring CC0) atau paket berbayar | Agent mendaftar, pemilik mengunduh |
| Suara tokoh | Rekaman, lihat bagian 10 | Pemilik |

**Kalau hanya mau membeli satu hal, beli model Oboro dan paket animasi katananya.** Pemain melihatnya hampir sepanjang waktu.

**Kata kunci animasi:** `sword slash`, `sword combo`, `sword block`, `parry`, `stab`, `dodge`, `roll`, `throw`, `stagger`, `hit reaction`, `kneeling`, `standing up`, `draw sword`, `sheath sword`, `walk`, `sit idle`.

**Syarat model:** satu kerangka humanoid yang sama, 20.000-35.000 segitiga, tekstur maksimal 2K, format GLB atau FBX. Wajah wajib tertutup atau diganti topeng polos.

## 14. Struktur teknis dan performa

```
sumpah-dua-bilah/
  AGENTS.md  RANCANGAN.md  PROGRESS.md  ASSETS.md  ASSETS-KURANG.md
  project.godot  .godot-version  export_presets.cfg
  data/        combat.json  boss.json  dialogue.json  brand.json
  scripts/     core/  player/  boss/  combat/  cinematic/  audio/  ui/
  scenes/      title  arena  intro  ending
  shaders/     wet_stone  fog  blood  cloth
  voice/       raw/  processed/
  tools/       process_voice  capture_shots
  tests/
```

- Pemain dan bos memakai state machine yang jelas. Setiap serangan punya tahap persiapan, aktif, dan pemulihan, dibaca dari JSON.
- Kena atau tidak ditentukan dari jalur bilah antar frame, bukan hanya posisi saat itu, supaya serangan cepat tidak tembus.
- Sinematik memakai `AnimationPlayer` dan beberapa kamera di arena yang sama, sehingga peralihan ke pertarungan tidak perlu loading.
- `tools/capture_shots` menyimpan screenshot tiap adegan untuk diperiksa.

| Preset | Resolusi 3D | Target |
|---|---|---|
| Rendah | 60% | 30 fps |
| Sedang | 80% | 45-60 fps |
| Tinggi | 100% | 60 fps |

Batas: 250.000 segitiga terlihat, maksimal 120 draw call, unduhan di bawah 150 MB, dan tetap stabil setelah 15 menit bermain.

**Tes otomatis:** kerusakan, jendela tangkis, perpindahan fase, aturan keadilan bos, Coba Lagi mengembalikan semua keadaan, dan setiap dialog punya subtitle.

## 15. Fase kerja dan prompt

Tempel satu prompt per sesi.

### Fase 1 - Duel terasa enak
```
Baca AGENTS.md dan RANCANGAN.md seluruhnya. Kerjakan Fase 1 saja.
Siapkan proyek Godot untuk Android, data JSON, dan tes. Buat arena sederhana, tangan
dan pedang pemain, serta bos humanoid sementara. Kerjakan semua gerakan pemain di bagian 5
kecuali skill, dan bos fase 1 dengan 4 serangan: tebas silang, rangkaian tiga, tusukan,
serangan maut. Terapkan bagian 7: jeda kena, percikan, getar, dan reaksi. Tambah layar
kalah dengan Coba Lagi. Buat APK uji dan pandu saya memasangnya di HP.
Jelaskan juga daftar aset yang harus saya siapkan, urut dari yang paling penting.
```
**Selesai jika:** menangkis dan menebas sudah memuaskan walau tampilannya masih sederhana. Kalau belum, setel ulang di sini.

### Fase 2 - Bos lengkap
```
Kerjakan Fase 2: 3 fase bos, semua serangan, ilusi, asap, skill ninja, pamungkas, labu obat,
tingkat kesulitan, dan akhir duel. Pastikan aturan keadilan di bagian 6 dijaga oleh tes.
Laporkan nilai yang Anda ubah di data JSON beserta alasannya.
```
**Selesai jika:** duel bisa dimenangkan dengan adil dan biasanya selesai dalam 3-4 menit.

### Fase 3 - Tampilan realistis
```
Kerjakan Fase 3. Aset saya ada di folder assets/incoming. Periksa lisensi, skala, kerangka,
dan teksturnya dulu, lalu laporkan masalahnya. Bangun arena sesuai bagian 12. Tunjukkan
screenshot satu sudut arena bersama Oboro dan tunggu persetujuan saya sebelum melanjutkan.
Periksa dari dekat bahwa tidak ada wajah yang terlihat dari sudut mana pun.
```
**Selesai jika:** Anda menyetujui tampilannya dan performa tetap sesuai target.

### Fase 4 - Sinematik
```
Kerjakan Fase 4: sinematik bagian 4 dan 9, adegan demi adegan sesuai tabel. Setelah setiap
adegan, ambil screenshot awal, tengah, dan akhir, lalu periksa: kaki tidak meluncur, tangan
tidak menembus benda, pedang menempel di genggaman, dan wajah tidak terlihat.
Peralihan pembuka ke pertarungan dan pertarungan ke penutup harus tanpa loading.
```
**Selesai jika:** orang yang belum tahu ceritanya bisa menceritakannya kembali setelah menonton.

### Fase 5 - Suara
```
Kerjakan Fase 5: bagian 10 dan 11. Rekaman saya ada di voice/raw. Buat tools/process_voice,
proses semuanya, lalu buat 3 versi untuk satu kalimat Oboro supaya saya pilih dulu.
Pasang subtitle dan suara posisi. Jangan memakai TTS perangkat dan jangan menambah musik.
Laporkan rekaman yang belum ada atau kualitasnya kurang.
```
**Selesai jika:** dengan mata tertutup, Anda bisa tahu bos ada di sebelah mana.

### Fase 6 - Poles dan rilis
```
Kerjakan Fase 6: layar judul, setelan, kredit, preset grafis otomatis, logo, dan branding.
Uji telepon masuk, tombol kembali, layar terkunci, berbagai rasio layar, dan panas HP.
Cek persyaratan Google Play terbaru di situs resminya, buat AAB, dan siapkan bahan bagian 16.
Jangan mengirim atau merilis apa pun tanpa persetujuan saya.
```
**Selesai jika:** 5 orang bisa memainkannya dari awal sampai akhir tanpa bantuan dan tanpa crash.

### Prompt kalau hasilnya kurang real
```
Bandingkan screenshot terakhir dengan bagian 12. Sebutkan 5 hal yang paling membuatnya
terlihat palsu, urut dari yang paling berpengaruh. Perbaiki tiga teratas, lalu tunjukkan
sebelum dan sesudahnya dari sudut kamera yang sama.
```

## 16. Play Store

- AAB, target API 36 atau lebih baru, tanpa izin internet.
- Kuesioner rating: jawab jujur bahwa ada kekerasan dan darah terhadap manusia.
- Target usia 16+ saat diminta memilih kelompok usia yang tersedia. Jangan menyasar anak-anak.
- Ikon dan screenshot utama jangan menampilkan darah.
- Uji tertutup: akun pribadi baru butuh 12 penguji selama 14 hari berturut-turut.

**Nama:** Sumpah Dua Bilah

**Deskripsi singkat:** Satu duel. Satu sumpah. Hadapi ninja yang pernah jadi saudaramu.
