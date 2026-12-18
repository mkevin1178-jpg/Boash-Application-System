# Rencana Pengembangan BAS (Boash Application System)

Nov 27, 2026 · @pin

Repo: `mkevin1178-jpg/Boash-Application-System` (Flutter). Rencana ini berdasarkan pembacaan kode yang ada: `main.dart`, `app_controller.dart`, `app_session.dart`, `krs_screen.dart`, `academic_screen.dart`, `finance_repository.dart`, `menu_icon_tile.dart`.

## 1. Login sekali (sesi tersimpan)

**Permintaan:** setelah login dan masuk dashboard, kalau app ditutup lalu dibuka lagi, user langsung masuk tanpa login ulang. Kalau user logout, buka app berikutnya harus login lagi.

**Kondisi sekarang**

- Sesi cuma ada di memori (`AppController._session`). App ditutup, sesi hilang, user balik ke login.
- `pubspec.yaml` belum punya package penyimpanan lokal.
- `logout()` dipanggil dari 2 tempat (`profile_screen.dart` dan `settings_screen.dart`), keduanya lewat `controller.logout()`. Jadi cukup ubah di satu titik.

**Yang perlu ditambah**

| Apa | Di mana |
| --- | --- |
| Package `shared_preferences` | `pubspec.yaml` |
| `toJson()` dan `fromJson()` | `lib/state/app_session.dart` |
| Class kecil `SessionStorage` (simpan, baca, hapus) | file baru, misal `lib/state/session_storage.dart` |
| `restoreSession()` dan simpan sesi setelah login sukses | `app_controller.dart` |
| Hapus sesi saat `logout()` | `app_controller.dart` |
| Panggil `restoreSession()` di `_bootstrap()` sebelum splash selesai | `main.dart` |

**Alur**

1. App dibuka, splash tampil, lalu sesi dibaca dari storage.
2. Kalau ada sesi, langsung ke `MainShell` (dashboard). Kalau nggak ada, ke `LoginScreen`.
3. Logout menghapus sesi dari storage, jadi buka app berikutnya harus login lagi.

**Catatan**

- Yang disimpan cuma data profil (NPM, nama, dll). Password nggak disimpan, dan memang nggak pernah dikirim ke server.
- `REVISI (2).md` bilang jangan tambah dependency baru. Tapi di Flutter nggak ada cara lain yang masuk akal buat simpan sesi, jadi ini pengecualian dan perlu disetujui.

## 2. KRS terintegrasi dengan keuangan

**Kondisi sekarang**

- Aturannya ada di `FinanceRepositoryImpl.checkKrsAccess()`. Dia mencari field di data `fin_mhs_payment` yang namanya mengandung "krs" plus kata izin/akses/setuju.
- Kalau field itu nggak ada, hasilnya `unverifiable`, dan KRS tetap terkunci.
- Model finance sendiri menyebut API nggak punya field status pembayaran. Jadi besar kemungkinan KRS sekarang selalu terkunci.
- Izin dicek dua kali: di `AcademicScreen._openKrs` dan lagi di `KrsScreen.initState`. Itu redundan.

**Yang perlu ditambah**

- Pilih aturan "boleh KRS" yang jelas dan bisa dijalankan dengan data API yang ada.
- Cek izin satu kali, hasilnya dipakai bareng oleh menu dan layar KRS.
- Pesan ke user diseragamkan (lihat bagian 3).

## 3. UI: badge merah dan dialog

**Kondisi sekarang**

- `MenuIconTile` nggak punya badge.
- KRS yang terkunci cuma kasih snackbar, atau layar "Akses KRS terkunci" kalau sudah masuk.
- Tombol "AJUKAN KRS" nonaktif (`onPressed: null`), jadi nggak bisa diklik.

**Yang perlu ditambah**

| Apa | Di mana |
| --- | --- |
| Parameter `badge` di `MenuIconTile`: lingkaran merah kecil di kanan atas ikon, isinya "!" | `lib/widgets/menu_icon_tile.dart` |
| Widget dialog bersama: judul, pesan "Hubungi administrasi kampus", tombol OK | file baru di `lib/widgets/` |
| Cek status izin KRS saat halaman Akademik dibuka, supaya badge muncul tanpa harus klik dulu | `academic_screen.dart` |
| KRS terkunci: badge merah tampil, klik muncul dialog, bukan snackbar | `academic_screen.dart` |
| Tombol "AJUKAN KRS" dibuat bisa diklik, kalau terkunci muncul dialog yang sama | `krs_screen.dart` |

Badge memakai warna `AppColors.danger` yang sudah ada, dan layout tile lain nggak diubah, sesuai aturan "jangan redesign" di `REVISI (2).md`.

## 4. Pendukung

- Tambah test: simpan dan baca sesi, logout menghapus sesi, badge dan dialog KRS. Saat ini sudah ada 43 test dan semuanya harus tetap lulus.
- `flutter analyze` harus bersih.
- Update `README.md` / `REVISI.md` untuk fitur sesi tersimpan.
- Kerja di branch baru, bukan di `main`. Dry-run push lolos, tapi bukti pastinya baru kelihatan saat push sungguhan.

## 5. Keputusan yang masih terbuka

1. **Aturan "KRS terintegrasi keuangan":** KRS dibuka kalau (a) ada data pembayaran untuk semester berjalan di `fin_mhs_payment`, atau (b) menunggu field izin khusus dari backend. Kalau (b), KRS akan terus terkunci karena field-nya belum ada.
2. **Badge merah:** cuma di KRS, atau juga di menu lain (misal Finance kalau ada tagihan)?
3. **"Semua pakai dialog":** hanya pesan blokir KRS yang diganti dialog (snackbar dan layar terkunci dibuang), atau semua snackbar di app?

**Default kalau nggak dijawab:** 1(a), badge hanya di KRS, dialog hanya untuk pesan KRS.
