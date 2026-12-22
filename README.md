# Sistem Pakar Gigi

Aplikasi Flutter untuk skrining awal penyakit gigi dan mulut. Pengguna memilih
gejala yang dialami, lalu aplikasi memberi peringkat kemungkinan penyakit beserta
derajat keyakinannya.

Basis pengetahuan diambil dari notebook
`Sistem_Pakar_Gigi_Menggunakan_Backward_Chaining_BWM_Fuzzy_Tsukamoto.ipynb`:
43 gejala, 21 penyakit, dan 21 aturan IF-THEN.

## Fitur

- Pencarian dan pemilihan gejala yang dikelompokkan per kategori.
- Model anatomi gigi interaktif: layar anatomi menampilkan embed resmi
  Sketchfab "Mouth" oleh TaddyModels lewat WebView (ketuk tombol putar pada
  pemutar untuk mulai berinteraksi; membutuhkan internet). Bila embed gagal
  dimuat, aplikasi menampilkan pesan beserta tombol "Coba lagi". Tidak ada
  model offline buatan sendiri pada layar anatomi.
- Visualisasi anatomi pada hasil diagnosis: untuk semua penyakit, aplikasi
  menanam embed resmi BioDigital "Inside the Tooth" (widget yang sama dengan
  MSD Manuals) lewat WebView, disertai label area yang terkena. Fitur ini
  membutuhkan internet dan WebView yang mutakhir; terdapat tombol Reset
  untuk memuat ulang embed, dan bila embed gagal dimuat aplikasi menampilkan
  pesan beserta tombol "Coba lagi". Tidak ada visualisasi offline pada
  halaman hasil.
- Hasil diagnosis berperingkat dengan status Terbukti, Kemungkinan, atau
  Kurang mungkin.
- Detail perhitungan lengkap: fuzzifikasi, aturan fuzzy aktif, defuzzifikasi,
  bobot BWM, dan uji konsistensi.
- Lembar penjelasan metode dan arti status.
- Tampilan responsif sampai layar sempit, dukungan keyboard, dan penutupan
  lembar metode dengan tombol Escape.
- Palet hijau teal dengan latar biru muda dan ikon gigi, dalam mode terang.

## Metode

1. **Backward Chaining**: setiap penyakit menjadi goal, lalu premis pada aturannya
   diperiksa terhadap gejala yang dipilih.
2. **BWM (Best-Worst Method)**: bobot gejala per penyakit berasal dari perhitungan
   pakar pada notebook. Seluruh penyakit konsisten dengan CR <= 0,1.
3. **Fuzzy Tsukamoto**: rasio gejala cocok (X) dan skor bobot BWM (W) diolah dengan
   9 aturan monotonik, lalu didefuzzifikasi menjadi keyakinan Z (0 sampai 100).

Status hasil:

- **Terbukti**: semua gejala pada aturan dipilih.
- **Kemungkinan**: Z minimal 50 persen.
- **Kurang mungkin**: Z di atas 0 dan di bawah 50 persen.

## Menjalankan

```bash
flutter pub get
flutter run
```

Build web:

```bash
flutter build web
```

## Build Android

APK release per arsitektur (paling ringan):

```bash
flutter build apk --release --split-per-abi
```

Hasil build ada di `build/app/outputs/flutter-apk/`:

- `app-arm64-v8a-release.apk` (sekitar 17,8 MB) untuk HP Android modern.
- `app-armeabi-v7a-release.apk` (sekitar 15,2 MB) untuk perangkat 32-bit.
- `app-x86_64-release.apk` (sekitar 19,3 MB) untuk emulator.

Pasang ke perangkat:

```bash
adb install -r build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

Build release memakai signing debug bawaan Flutter, cukup untuk pemakaian
pribadi. Untuk Play Store, gunakan `flutter build appbundle --release` dengan
keystore resmi.

## Pengujian

```bash
flutter analyze
flutter test
```

Unit test memverifikasi fungsi keanggotaan fuzzy, defuzzifikasi, bobot BWM, dan
hasil diagnosa. Widget test menjalankan alur pilih gejala, diagnosa, detail,
status terbukti, pencarian kosong, model anatomi, lembar metode, tombol Escape,
serta tata letak layar sempit.

## Struktur

- `lib/data/`: basis pengetahuan dan bobot BWM hasil ekstraksi notebook.
- `lib/logic/`: backward chaining dan inferensi fuzzy Tsukamoto.
- `lib/models/`: model penyakit, aturan, kelompok gejala, dan bobot BWM.
- `lib/screens/`: layar konsultasi, anatomi, hasil, dan detail perhitungan.
- `lib/theme/`: warna, tipografi, dan tema aplikasi.
- `lib/utils/`: format angka desimal koma.
- `lib/widgets/`: komponen tampilan dan grafik fungsi keanggotaan.
- `test/`: unit test dan widget test.

## Catatan

Hasil aplikasi hanya untuk pembelajaran dan skrining awal, bukan pengganti
pemeriksaan dokter gigi.
