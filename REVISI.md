# REVISI.md --- Daftar Penambahan Fitur, Optimasi, dan Perbaikan UI/UX

> **Status implementasi:** `[x]` = sudah selesai di aplikasi saat ini,
> `[ ]` = belum dikerjakan (P2 di luar ruang lingkup PBL tahap ini).
> Verifikasi kode: `dart format lib test`, `flutter analyze` bersih ·
> `flutter test --reporter compact` 123 uji lulus.
> Rincian dokumentasi ada di `README.md`, `design.md`, `WORKFLOW.md`,
> `docs/IMPLEMENTATION_PLAN.md`, dan laporan akhir di bagian 9.

## 1. Konteks proyek

Boash Student App merupakan aplikasi beta untuk proyek PBL sistem
kampus. Tujuannya adalah membangun prototipe pengalaman mahasiswa yang
rapi dan mudah digunakan. Profil, periode akademik, KRS, pengajuan KRS,
nilai, dan DHS berasal dari MockAPI BAS; data SIAKAD asli tidak dipakai.
Kata sandi login tetap berupa aturan demo lokal dan bukan autentikasi
kampus. Rekomendasi berikut memprioritaskan kualitas alur, konsistensi UI,
dan fitur yang realistis untuk prototipe.

## 2. Prioritas revisi

-   **P0 --- Wajib:** fondasi UX, navigasi utama, state
    loading/error/empty, dan alur demo yang dapat diuji.
-   **P1 --- Penting:** fitur akademik utama dan konsistensi komponen.
-   **P2 --- Pengembangan lanjutan:** polish visual, aksesibilitas, dan
    peningkatan kenyamanan.

## 3. Penambahan fitur

### P0 --- Fitur inti

-   [x] **Dashboard akademik:** sapaan pengguna, jadwal hari ini, tugas
    terdekat, dan pengumuman terbaru.
-   [x] **Jadwal kuliah:** tampilan harian/mingguan dengan jam, mata
    kuliah, ruang, dan dosen contoh.
-   [x] **Menu Akademik:** satu pintu untuk Materi, Tugas, Nilai,
    Presensi, dan KTM.
-   [x] **Pengumuman kampus:** daftar pengumuman dengan kategori dan
    tanggal.
-   [x] **Status UI:** loading, error, empty state, dan retry pada layar
    yang mengambil data.
-   [x] **Feedback aksi:** snackbar/toast untuk aksi berhasil atau
    gagal, bukan snackbar generik tanpa perubahan state.
-   [x] **Logout demo:** konfirmasi keluar dan penghapusan sesi lokal.
-   [x] **Sesi tersimpan:** profil login disimpan lokal, dipulihkan saat
    aplikasi dibuka tanpa request jaringan, dan dihapus saat logout.
-   [x] **Akses KRS terintegrasi Finance:** satu aturan izin berbasis field
    eksplisit atau pembayaran tidak dihapus pada term aktif; error API tidak
    pernah membuka KRS.
-   [x] **Badge dan dialog KRS:** tile KRS tertutup berbadge merah "!", klik
    menampilkan dialog "Hubungi administrasi kampus.", tombol AJUKAN KRS
    dapat diklik.
-   [x] **Konfigurasi endpoint terpusat:** seluruh URL berada di
    `lib/core/config/api_config.dart`; tidak ada URL hard-code di layar atau
    repository.
-   [x] **Periode akademik realtime:** `/setting` dipakai sebagai sumber
    tahun akademik, semester, dan jendela pendaftaran; `status == "1"`
    dengan `id` terbesar yang aktif; waktu dibaca dalam WIB.

### P1 --- Fitur akademik

-   [x] **Materi perkuliahan:** daftar materi berdasarkan mata kuliah
    dan aksi membuka/unduh simulasi.
-   [x] **Daftar tugas:** status Belum Dikerjakan, Dikerjakan, dan
    Dikumpulkan.
-   [x] **Detail tugas:** deskripsi, tenggat, lampiran contoh, dan
    tombol pengumpulan simulasi.
-   [x] **Nilai dan DHS:** daftar nilai dari `/nilai?npm=` digabung dengan
    KRS `/kontrak_mk?npm=`; tanpa fallback diam-diam ke nilai contoh.
-   [x] **Presensi:** ringkasan kehadiran demo per mata kuliah.
-   [x] **QR Attendance demo:** scan payload terstruktur, validasi jadwal dan
    kedaluwarsa, log per NPM di memori, riwayat, dan rekap gabungan.
-   [x] **KTM digital demo:** identitas contoh dan QR/barcode hanya
    sebagai ilustrasi, kecuali benar-benar ada mekanisme verifikasi.
-   [x] **KRS dan pengajuan:** `/kontrak_mk` menampilkan KRS; `/matkul_paket`
    menjadi form pengajuan pada term aktif dan POST ke `/kontrak_mk`.
-   [x] **Label data demo:** tugas, detail tugas, presensi, KTM, dan
    pengaturan diberi penanda demo/simulasi; audit otomatis menolak identitas
    hard-code dan fallback nilai tersembunyi.
-   [x] **Pencarian/filter:** pencarian materi, tugas, dan pengumuman
    bila jumlah konten sudah cukup banyak.

> Catatan: pencarian **Pengumuman** (teks + kategori), filter **Tugas**
> (status dengan jumlah), dan filter **Materi** (mata kuliah) sudah
> tersedia. Pencarian teks pada halaman Materi belum ada.

### P2 --- Peningkatan pengalaman

-   [ ] **Notifikasi lokal/demo:** pengingat tugas dan jadwal, bila
    cakupan PBL memungkinkan.
-   [ ] **Kalender akademik:** agenda, tenggat, dan jadwal dalam satu
    tampilan.
-   [ ] **Mode gelap:** jika tidak mengganggu ruang lingkup PBL.
-   [ ] **Preferensi profil:** pengaturan sederhana dan pilihan
    tampilan.
-   [ ] **Bookmark materi/pengumuman:** simpan item favorit secara
    lokal.

> Tahap ini ditandai **di luar ruang lingkup PBL saat ini**; seluruh item
> P0 dan P1 sudah selesai.

## 4. Optimasi aplikasi

### Struktur kode dan state

-   [x] Pisahkan UI, model, service/API, dan state management agar
    tanggung jawab tiap file jelas.
-   [x] Pindahkan data contoh dan mock response ke repository/service,
    bukan ditulis langsung di widget.
-   [x] Gunakan satu pola state yang konsisten, misalnya `loading`,
    `success`, `empty`, dan `error`.
-   [x] Jadikan komponen berulang reusable: tombol, input, kartu jadwal,
    badge status, item pengumuman, dan empty state.
-   [x] Hindari callback no-op; tombol yang belum tersedia harus
    dinonaktifkan atau diberi keterangan **Segera hadir/Demo**.
-   [x] Hindari request berulang yang tidak diperlukan; cache data demo
    sederhana jika bermanfaat.

### Performa

-   [x] Gunakan `const` pada widget statis jika memungkinkan.
-   [x] Gunakan `ListView.builder`/grid builder untuk daftar yang
    panjang.
-   [x] Optimalkan ukuran aset gambar dan sediakan fallback saat gambar
    gagal dimuat.
-   [x] Hindari rebuild seluruh halaman ketika hanya satu bagian yang
    berubah.
-   [x] Tampilkan indikator loading yang ringan dan cegah tombol submit
    dipencet berkali-kali selama request.

> Catatan: daftar pada aplikasi ini berisi data demo berbatas kecil
> (maks. ±8 item) dan memakai `ListView` biasa; `ListView.separated`
> dipakai pada jadwal mingguan. Builder akan lebih penting bila data
> dinormalkan dari server.

### Sesi dan simulasi login

-   [x] Login demo lokal memvalidasi format NPM dan kata sandi; bukan
    autentikasi resmi kampus.
-   [x] Sesi dipulihkan dari penyimpanan lokal secara paralel dengan splash;
    data korup dibersihkan dan tidak menampilkan kedipan layar login.
-   [x] Kata sandi tidak disimpan di storage, tidak ditulis ke log, dan tidak
    dikirim ke server.
-   [x] Pemanggilan API nilai dipisahkan ke kelas service dan memfilter
    hasil per NPM.
-   [x] Jangan menaruh kredensial sensitif di source code atau
    menampilkan password di UI.
-   [x] Validasi input di sisi aplikasi untuk pengalaman pengguna;
    jangan menganggap validasi UI sebagai keamanan produksi.
-   [x] Jangan mengirim data pribadi nyata ke API eksternal.

### Kualitas dan pengujian

-   [x] Jalankan `flutter analyze` dan perbaiki warning/error yang
    relevan.
-   [x] Uji login berhasil/gagal, API offline, data kosong, dan logout.
-   [x] Uji layout pada beberapa ukuran layar dan orientasi yang
    didukung.
-   [x] Pastikan tombol, back navigation, dan bottom navigation bekerja
    sesuai label.
-   [x] Buat data demo yang konsisten antarlayar agar nama mata kuliah,
    jadwal, dan tugas tidak saling bertentangan.

> Catatan: pengujian otomatis (`test/`) memakai ukuran layar standar
> widget test; pemeriksaan beberapa ukuran layar dilakukan manual
> (overflow pada pemilih hari di Jadwal sudah diperbaiki).

## 5. Perbaikan UI/UX

### Visual design system

-   [x] Pertahankan identitas biru sebagai warna utama; gunakan warna
    sekunder hanya untuk membedakan kategori/status.
-   [x] Gunakan latar belakang netral terang dan surface putih untuk
    membedakan kartu dari halaman.
-   [x] Tetapkan skala spacing konsisten, misalnya kelipatan 4 atau 8.
-   [x] Samakan radius kartu, tombol, field, dan modal.
-   [x] Gunakan hierarki tipografi yang jelas: judul halaman, judul
    bagian, teks utama, metadata.
-   [x] Gunakan satu gaya ikon yang konsisten dan hindari ikon dekoratif
    yang tidak membantu pemahaman.
-   [x] Gunakan gradient seperlunya untuk area hero atau highlight,
    bukan pada semua kartu.
-   [x] Pastikan kontras teks dan ukuran tap target memadai.

### Navigasi dan hierarki informasi

-   [x] Gunakan lima tab utama: **Beranda, Jadwal, Akademik, Pengumuman,
    Profil**.
-   [x] Hindari menu yang tumpang tindih seperti Info dan News tanpa
    pembeda fungsi yang jelas.
-   [x] Letakkan jadwal, tugas mendekati tenggat, dan pengumuman penting
    di area atas dashboard.
-   [x] Jangan menampilkan terlalu banyak kartu atau banner sebelum
    informasi utama.
-   [x] Gunakan judul, label, tanggal, status, dan aksi yang konsisten
    di setiap halaman.

### Perbaikan per layar

  -----------------------------------------------------------------------
  Layar                               Revisi yang disarankan
  ----------------------------------- -----------------------------------
  Splash                              Logo dan nama aplikasi jelas,
                                      durasi singkat, transisi sederhana

  Login                               Label input jelas, tombol
                                      tampil/sembunyikan password,
                                      validasi inline, loading, error,
                                      petunjuk login demo

  Dashboard                           Ganti fokus katalog kursus generik
                                      menjadi ringkasan aktivitas kampus

  Jadwal                              Penanda hari aktif, kartu jadwal
                                      yang mudah dipindai, status
                                      kehadiran opsional

  Akademik                            Kartu menu seragam, ikon dan
                                      deskripsi singkat, kelompokkan
                                      fitur terkait

  Detail tugas                        Deadline, status, file pendukung,
                                      dan tombol aksi terlihat jelas

  Pengumuman                          Kategori, tanggal, indikator baru,
                                      dan halaman detail

  KTM                                 Data contoh konsisten, tombol
                                      simpan/bagikan berfungsi atau
                                      diberi label demo; barcode
                                      dekoratif tidak diklaim sebagai
                                      verifikasi

  Profil                              Avatar fallback, informasi demo,
                                      pengaturan, bantuan, dan logout
                                      yang jelas
  -----------------------------------------------------------------------

### Micro-interaction dan aksesibilitas

-   [x] Tambahkan feedback visual saat tombol ditekan dan saat aksi
    selesai.
-   [x] Gunakan badge status yang tidak hanya mengandalkan warna;
    sertakan teks status.
-   [x] Pastikan ukuran teks tetap terbaca dan layout tidak overflow.
-   [x] Sediakan label semantik yang jelas pada tombol dan ikon
    interaktif.
-   [ ] Gunakan animasi pendek dan fungsional, bukan animasi yang
    memperlambat tugas utama.

> Catatan: item animasi sengaja ditunda agar prototipe tetap ringan dan
> tidak mengganggu alur demo.

## 6. Rekomendasi urutan pengerjaan

1.  **Rapikan fondasi:** selesaikan konflik pada README, jalankan
    analisis Flutter, dan pastikan struktur project dapat dibangun.
2.  **Kunci design system:** warna, tipografi, spacing, radius, tombol,
    field, kartu, dan navigasi.
3.  **Redesign dashboard dan bottom navigation:** utamakan informasi
    akademik.
4.  **Selesaikan alur utama:** login demo → dashboard →
    jadwal/akademik/pengumuman → profil → logout.
5.  **Bangun state UI:** loading, error, empty, success untuk tiap alur
    data.
6.  **Tambahkan fitur P1:** materi, tugas, nilai, presensi, KTM demo.
7.  **QA dan polish:** responsif, aksesibilitas, analisis kode, dan
    pengujian skenario.

## 7. Kriteria selesai (Definition of Done)

-   [x] Tidak ada error analisis/build yang menghalangi aplikasi
    dijalankan.
-   [x] Semua tab utama membuka halaman yang benar.
-   [x] Tidak ada tombol penting yang diam tanpa feedback.
-   [x] Setiap layar data punya loading, error, dan empty state yang
    relevan.
-   [x] Data demo konsisten dan tidak disalahartikan sebagai data
    mahasiswa asli.
-   [x] UI terbaca pada beberapa ukuran layar.
-   [x] Login dan logout demo dapat diuji dari awal sampai akhir.
-   [x] README tidak mengandung merge-conflict markers.

## 8. Catatan ruang lingkup

Daftar ini adalah rekomendasi untuk **aplikasi beta PBL**, bukan
tuntutan membangun sistem akademik produksi penuh. Kata sandi login tetap
lokal dan berlabel demo; NPM serta data akademik diambil dari MockAPI BAS.
Integrasi SIAKAD, autentikasi kampus, penyimpanan nilai resmi, presensi
resmi, dan verifikasi KTM tidak termasuk kewajiban kecuali secara khusus
ditambahkan ke ruang lingkup proyek.

## 9. Laporan akhir sinkronisasi API

### 9.1 Ringkasan per tahap

| Tahap | Commit | Hasil |
| --- | --- | --- |
| 1 | `8e9ebb4` | Menambah `ApiConfig` untuk `/setting`, `/kontrak_mk`, `/matkul_paket`, dan `postUri` |
| 2 | `184f714` | Periode akademik realtime dari `/setting` + banner + refresh saat aplikasi kembali aktif |
| 3 | `582925e` | KRS memakai `/kontrak_mk`; term aktif diurutkan ke atas; `thn_akademik_now` tidak dijadikan sumber utama |
| 4 | `a73b2fd` | Form pengajuan KRS dari `/matkul_paket` + submit per matkul + guard double-tap |
| 5 | `c8dbb5a` | Audit demo, label simulasi, dan penghapusan identitas/fallback nilai tersembunyi |
| 6 | Dokumen ini | README/REVISI diselaraskan; format, analyze, dan seluruh test dijalankan ulang |

### 9.2 File yang ditambahkan dan diubah

- **Ditambahkan:** `lib/core/config/api_config.dart`,
  `lib/core/network/http_client.dart`, `lib/core/network/api_fetcher.dart`,
  `lib/core/json_parser.dart`, `lib/core/load_state.dart`,
  `lib/features/setting/` (model, repository, `AcademicPeriod`, controller),
  `lib/widgets/academic_period_banner.dart`,
  `lib/features/nilai/`, `lib/features/mahasiswa/`, `lib/features/dhs/`,
  `lib/features/krs/data/datasources/krs_remote_ds.dart`,
  `lib/features/krs/data/models/krs_model.dart`,
  `lib/features/krs/data/repositories/krs_repository.dart`,
  `lib/features/krs/data/datasources/matkul_paket_remote_ds.dart`,
  `lib/features/krs/data/models/matkul_paket_model.dart`,
  `lib/features/krs/data/repositories/matkul_paket_repository.dart`,
  `lib/features/krs/presentation/krs_submission_controller.dart`,
  `lib/features/academic/krs_submission_screen.dart`,
  `lib/widgets/demo_note.dart`,
  `test/setting_period_test.dart`, `test/krs_repository_test.dart`,
  `test/krs_submission_test.dart`, `test/demo_data_audit_test.dart`,
  `test/bas_api_*.dart`, `test/mahasiswa_model_test.dart`,
  `test/nilai_model_test.dart`, `test/ips_calculator_test.dart`,
  `test/dhs_merge_test.dart`.
- **Diubah:** `lib/main.dart`, `lib/state/app_controller.dart`,
  `lib/state/app_session.dart`, `lib/features/auth/login_screen.dart`,
  `lib/features/profile/profile_screen.dart`, `lib/features/profile/settings_screen.dart`,
  `lib/features/academic/academic_screen.dart`,
  `lib/features/academic/krs_screen.dart`,
  `lib/features/academic/dhs_screen.dart`,
  `lib/features/academic/assignments_screen.dart`,
  `lib/features/academic/assignment_detail_screen.dart`,
  `lib/features/academic/attendance_screen.dart`,
  `lib/features/academic/ktm_screen.dart`,
  `lib/features/finance/data/repositories/finance_repository.dart`,
  `lib/shared/matkul_reference.dart`, `assets/data/matkul.json`,
  `test/support/test_harness.dart`, `test/session_krs_ui_test.dart`,
  `README.md`, dan `REVISI.md`.
- **Dihapus:** tidak ada file baru yang dihapus pada tahap 1–6; service lama
  `nilai_api.dart` sudah tidak dipakai dan tidak dihadirkan kembali.

### 9.3 Keputusan dan batasan

- `/setting` aktif = record `status == "1"` dengan `id` terbesar. Field
  `tri_semester`, `dprint`, `pmb_thn_akademik`, dan `*_nilai_baru` diabaikan.
  Tanggal efektif dibaca dalam `Asia/Jakarta`; `tanggal_tutup_daftar`
  bernilai `"0000-00-00"` tidak dijadikan tenggat.
- Term aktif `2024/2025` + `genap` dicocokkan dengan `semester: "4"`;
  normalisasi `1/3 → ganjil` dan `2/4 → genap`.
- `status` pada `/kontrak_mk` disimpan sebagai `statusRaw` dan ditampilkan
  netral; arti resmi nilai `0/1/2` belum diberikan backend.
- Nama dan SKS tidak tersedia di API. Kode yang belum ada di tabel referensi
  ditampilkan apa adanya dengan keterangan "SKS belum tersedia" dan tidak
  dihitung dalam total SKS/IPS.
- Kode yang masih menunggu data resmi: FK018, FK019, FK218, FK304, FK307,
  FK321, FK322, FK323, GC213, GC227, GC311, GC319, GC328, GC329, IE310,
  IE312, IE315, IE326, IE327, IE329, IE331, IE404, IE428, serta
  IF501–IF507 bila muncul di API nilai.
- Submit KRS mengirim satu POST per mata kuliah. Kegagalan sebagian tidak
  diulang otomatis; yang berhasil ditandai dan KRS di-refresh saat kembali.
- Aturan izin KRS lama dipertahankan: field eksplisit menang; pembayaran
  tidak dihapus pada term aktif → `granted`; tanpa record → `notGranted`;
  error → `unverifiable`. Dialog "Hubungi administrasi kampus." tetap.
- Kata sandi tidak pernah disimpan, dicetak, atau dikirim ke server.

### 9.4 Verifikasi

```bash
dart format lib test
flutter analyze
flutter test --reporter compact
```

Hasil: `No issues found!` dan **123 test lulus**. Tidak ada dependency baru.
Seluruh perubahan berada di branch `feat/api-setting-kontrak`; tidak ada
commit ke `main`. `PlanningPengembangan-BAS.md` sengaja tetap untracked.
