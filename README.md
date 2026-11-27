# Boash Student App

Aplikasi mobile **beta** sistem informasi kampus untuk tugas
*Project-Based Learning* (PBL). Boash Student App adalah prototipe
pengalaman mahasiswa: melihat jadwal kuliah, materi, tugas, nilai,
presensi, pengumuman kampus, KRS, DHS, dan profil dalam satu aplikasi.

Profil, periode akademik, KRS, pengajuan KRS, nilai, dan DHS diambil dari
MockAPI BAS. Jadwal, materi, tugas, presensi, pengumuman, KTM, dan statistik
profil tetap berupa **data simulasi** dan diberi penanda di aplikasi.

> **Penting:** aplikasi ini **tidak** terhubung ke SIAKAD resmi. Login
> memeriksa NPM ke API contoh, tetapi kata sandi hanya divalidasi lokal dan
> **bukan autentikasi kampus**.

---

## Daftar fitur

| Menu | Isi |
| --- | --- |
| **Beranda** | Sapaan mahasiswa, foto profil dari API (fallback avatar), jadwal kuliah hari ini, tugas terdekat beserta tenggat, pengumuman kampus terbaru, akses cepat ke fitur akademik |
| **Jadwal** | Jadwal harian dan mingguan, penanda hari aktif, detail kelas (jam, mata kuliah, ruang, dosen contoh) |
| **Akademik** | Hub Materi, Tugas, Nilai, Presensi (termasuk Scan QR demo), KTM, KRS, pengajuan KRS, dan DHS |
| **Pengumuman** | Daftar pengumuman kampus (kategori + tanggal), penanda belum dibaca, halaman detail pengumuman |
| **Profil** | Profil dari API, statistik contoh berlabel, menu KTM / Pengaturan / Tentang, konfirmasi logout, pembersihan sesi |

State tiap halaman dipertahankan saat berpindah menu bottom navigation.

---

## Instalasi & menjalankan aplikasi

Prasyarat: **Flutter SDK** (versi `3.47.x` / Dart `3.13.x` sudah dipakai
proyek ini).

```bash
# 1. Ambil dependensi
flutter pub get

# 2. Jalankan di perangkat / emulator / web
flutter run -d chrome     # web
flutter run              # perangkat yang terhubung (Android/iOS)

# 3. Periksa kualitas kode
flutter analyze

# 4. Jalankan pengujian
flutter test
```

Folder `android/`, `ios/`, `web/`, `windows/`, `macos/`, dan `linux/`
sudah tersedia sebagai hasil `flutter create`.

---

## Login demo

Aplikasi memeriksa NPM ke endpoint `/mahasiswa`, tetapi kata sandi tetap
berupa aturan demo lokal. Alurnya:

```text
Splash → Login → Validasi format → GET /mahasiswa?npm → Sesi → Dashboard
```

1. Masukkan NPM (minimal 5 digit) dan kata sandi (minimal 4 karakter).
2. Tekan **MASUK**. NPM yang tidak terdaftar ditolak dengan pesan
   "NPM tidak terdaftar."; kegagalan jaringan tidak membuat login diam-diam
   berhasil.

Karakter login:

- **Bukan** autentikasi resmi kampus. Data profil berasal dari MockAPI BAS,
  bukan SIAKAD; kata sandi tidak pernah dikirim ke server.
- Field yang tidak disediakan API (fakultas, semester, masa berlaku KTM)
  memakai nilai berlabel "(demo)".
- Tombol login dinonaktifkan selama proses berlangsung agar tidak terjadi
  permintaan ganda.
- Sesi disimpan secara lokal (`shared_preferences`, kunci `bas.session.v1`)
  sebagai JSON profil. **Password tidak pernah disimpan, dicetak, atau
  dikirim ke server.**
- Saat aplikasi dibuka kembali, sesi dipulihkan tanpa request jaringan:
  splash tetap tampil sekitar 900 ms, lalu langsung ke dashboard bila sesi
  masih ada. Bila tidak ada atau data sesi korup, layar login yang tampil.
- **Logout** menghapus sesi tersimpan, sehingga pembukaan aplikasi
  berikutnya memerlukan login lagi. Data sesi rusak dibersihkan otomatis
  dan tidak membuat aplikasi crash.

---

## Sumber data API

Seluruh URL hanya didefinisikan di `lib/core/config/api_config.dart`.

| Data | Endpoint | Perlakuan di aplikasi |
| --- | --- | --- |
| Profil mahasiswa | `GET /mahasiswa?npm=` | Filter ulang per NPM setelah trim; nama dibersihkan dari spasi akhir |
| Periode akademik | `GET /setting` | Record `status == "1"` dengan `id` terbesar; tanggal efektif dalam WIB |
| KRS mahasiswa | `GET /kontrak_mk?npm=` | Dedupe `(kd_matkul, thn_akademik, semester)`; `status` disimpan mentah sebagai `statusRaw` |
| Paket pengajuan KRS | `GET /matkul_paket?npm=` | Difilter sesuai tahun akademik + `semester_now` aktif |
| Pengajuan KRS | `POST /kontrak_mk` | Satu permintaan per mata kuliah; sukses hanya bila respons 2xx |
| Nilai dan DHS | `GET /nilai?npm=` + data KRS | Satu jalur data; tidak ada fallback diam-diam ke nilai demo |

Periode aktif dari `/setting` dipakai pada banner akademik, filter paket KRS,
dan penentuan jendela pendaftaran. Kode mata kuliah yang belum ada di
`lib/shared/matkul_reference.dart` tetap ditampilkan apa adanya dengan
keterangan "SKS belum tersedia" dan tidak dihitung ke total SKS.

---

## Aturan akses KRS

Status izin KRS ditentukan di satu tempat,
`FinanceRepositoryImpl.checkKrsAccess()`, dengan urutan prioritas:

1. **Field izin eksplisit** pada record `fin_mhs_payment` terbaru milik NPM
   (bila backend menyediakannya) tetap menjadi sumber keputusan.
2. **Tanpa field izin:** KRS dibuka bila ada minimal satu pembayaran yang
   tidak dihapus (`bdeleted` kosong/`0`/`false`) untuk term aktif. Term aktif
   diambil dari `thn_akademik` + `semester` pada record finance terbaru NPM
   tersebut. Contoh data nyata NPM `12523030`: `2026/2027` + `ganjil`,
   `bdeleted: "0"`, tanpa field izin.
3. **Tanpa record pembayaran** milik NPM → akses ditolak (`notGranted`).
4. **Term tidak terbaca atau terjadi error API** → `unverifiable`; KRS tetap
   tertutup dan tidak pernah dibuka hanya karena gagal verifikasi.

Pemeriksaan dilakukan sekali saat halaman Akademik dibuka, lalu hasilnya
dipakai bersama oleh tile KRS dan layar KRS. Status tertutup ditandai badge
merah "!" pada tile KRS; mengetuk tile atau tombol **AJUKAN KRS** menampilkan
dialog "Hubungi administrasi kampus.". Status masih bisa dimuat ulang lewat
tombol **Coba lagi** / pull-to-refresh pada layar KRS.

> **Catatan:** aturan izin ini tetap memakai data finance. Bila field izin
> eksplisit tidak ada, term aktif diambil dari record finance terbaru.
> Sementara itu, periode akademik aktif untuk banner dan form pengajuan
> berasal dari `/setting`. Field `status` pada `/kontrak_mk` belum memiliki
> arti resmi, jadi ditampilkan netral sebagai `Status: 0/1/2`.

---

## Fitur yang masih berupa simulasi

Semua data berikut adalah data contoh dan diberi penanda visual
(`Demo` / `Simulasi`) di dalam aplikasi:

| Fitur | Catatan |
| --- | --- |
| Login | Kata sandi lokal; NPM diperiksa ke API contoh, bukan SIAKAD |
| Foto profil | Avatar fallback bila `foto` dari API tidak dapat dimuat |
| Jadwal, materi, tugas, presensi, pengumuman | Hard-coded di `lib/data/demo_data.dart` |
| Statistik profil | Angka contoh dari `DemoData`, bukan hasil API |
| Tombol kumpulkan tugas | Simulasi — tidak mengirim berkas ke mana pun |
| Tombol simpan / bagikan KTM | Simulasi — tidak menyimpan berkas |
| Barcode pada KTM | **Dekoratif**, bukan barcode yang dapat discan untuk verifikasi |
| Scan QR Presensi | Validasi jadwal dan kedaluwarsa; log per NPM hanya di memori aplikasi |

Profil, periode, KRS, pengajuan KRS, nilai, dan DHS berasal dari API contoh
BAS, bukan dari `DemoData`. Tidak ada integrasi SIAKAD dan tidak ada
kredensial sensitif di dalam source code.

---

## Struktur proyek

```text
lib/
├── main.dart               # entry point + AppRoot + bootstrap sesi/periode
├── app/app_theme.dart      # ThemeData terpusat
├── core/
│   ├── config/             # ApiConfig: satu-satunya URL endpoint
│   ├── network/            # AppHttpClient + ApiFetcher
│   ├── load_state.dart     # LoadIdle/LoadLoading/LoadSuccess/LoadError
│   └── json_parser.dart    # parser aman untuk int/string/double
├── data/                   # DemoData + DemoRepository (berlabel)
├── features/
│   ├── setting/            # model/repository/controller periode dari /setting
│   ├── krs/                # KRS + paket + pengajuan dari API
│   ├── nilai/, dhs/        # nilai dan DHS dari API + KRS
│   ├── academic/           # dashboard akademik, KRS, KTM, tugas, presensi
│   └── auth/, profile/     # login, profil, pengaturan
├── models/                 # model data demo
├── services/               # validasi QR presensi demo
├── shared/                 # referensi kode→nama/SKS, DemoNote
├── state/                  # AppSession + SessionStorage + AppController
├── theme/                  # token warna, spacing, radius, tipografi
└── widgets/                # komponen reusable + period banner
```

---

## Pengujian

`flutter test` menjalankan pengujian widget dan unit yang tidak bergantung
kamera atau jaringan:

| Berkas | Cakupan uji |
| --- | --- |
| `test/login_flow_test.dart` | Login demo berhasil / ditolak, input kosong, kegagalan API, isi otomatis |
| `test/navigation_test.dart` | Navigasi kelima tab dan signup halaman detail |
| `test/academic_flow_test.dart` | Alur Akademik: tugas, materi, nilai, presensi, KTM, pengumuman |
| `test/error_and_empty_state_test.dart` | State pemuatan, error, dan data kosong |
| `test/date_format_test.dart` | Format tanggal Indonesia dan tenggat relatif |
| `test/qr_attendance_service_test.dart` | Validasi payload, jadwal, kedaluwarsa, dan duplikasi |
| `test/qr_attendance_flow_test.dart` | Scan palsu, kegagalan simpan, riwayat kosong, tile Akademik |
| `test/bas_api_repositories_test.dart` | Aturan izin KRS: tanpa record, pembayaran valid, `bdeleted`, error API |
| `test/session_krs_ui_test.dart` | JSON sesi, restore/logout, badge "!", dialog dan tombol AJUKAN KRS |
| `test/mahasiswa_model_test.dart`, `test/bas_api_models_test.dart` | Parsing profil, nilai, dan KRS dari respons API |
| `test/bas_api_screens_test.dart`, `test/bas_api_repositories_test.dart` | Alur layar API dan aturan izin KRS |
| `test/setting_period_test.dart` | `/setting`: status aktif, id terbesar, dedupe, WIB, normalization semester |
| `test/krs_repository_test.dart`, `test/krs_submission_test.dart` | Grouping KRS, urutan term aktif, filter paket, submit, partial failure |
| `test/demo_data_audit_test.dart` | Audit identitas hard-code, fallback nilai, dan label data demo |
| `test/dhs_merge_test.dart`, `test/ips_calculator_test.dart`, `test/nilai_model_test.dart` | DHS gabungan, IPS/IPK, dan parsing nilai |

Status verifikasi terbaru: `dart format lib test`, `flutter analyze` →
**No issues found!**; `flutter test --reporter compact` → **All tests
passed!** (123 pengujian).

---

## Referensi dokumen

| Dokumen | Isi |
| --- | --- |
| [`WORKFLOW.md`](WORKFLOW.md) | Perjalanan pengguna dan alur aplikasi |
| [`REVISI.md`](REVISI.md) | Daftar fitur, optimasi, dan perbaikan UI/UX |
| [`docs/IMPLEMENTATION_PLAN.md`](docs/IMPLEMENTATION_PLAN.md) | Hasil audit, masalah, dan rencana implementasi |
| [`design.md`](design.md) | Design document v2 (identitas visual "E-Learning Blue", 5 tab, pola state) |
| [`docs/mockup-boash.png`](docs/mockup-boash.png) | Referensi visual UI mobile |

---

## Stack

- Flutter 3.47.x · Dart 3.13.x
- `google_fonts` — font Poppins
- `http` — pemanggilan API BAS (profil, periode, KRS, paket, nilai)
- `mobile_scanner` — pemindaian QR dari kamera
- Tanpa package state management; memakai `ChangeNotifier` bawaan Flutter
- Versi aplikasi: **2.0** (prototipe PBL; sebagian data API, sebagian simulasi)
