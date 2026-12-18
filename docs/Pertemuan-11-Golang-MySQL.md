# Pertemuan 11 — Implementasi Backend Golang + MySQL (BAS)

## 1. Pendahuluan

Dokumen ini mencatat hasil implementasi backend Golang serta integrasi koneksi database MySQL/MariaDB untuk proyek **Boash Application System (BAS)** pada tahap Pertemuan 11. Ruang lingkup implementasi berfokus pada penyiapan struktur dasar backend di direktori `api-bas/`, inisialisasi module Go, penyiapan database `bas` pada XAMPP MariaDB, pemasangan driver MySQL, implementasi fungsi koneksi database, pengujian positif dan negatif koneksi database, serta pengujian regresi frontend Flutter.

## 2. Tujuan Penggunaan Golang dalam BAS

Penggunaan Golang sebagai backend BAS bertujuan untuk:
- Menyediakan layanan backend yang ringan, terkompilasi, dan memiliki performa tinggi.
- Mengelola koneksi ke database relasional MySQL/MariaDB secara terpusat dan terstruktur.
- Menjadi fondasi arsitektur server untuk pengembangan endpoint API BAS pada pertemuan berikutnya, menggantikan ketergantungan pada MockAPI secara bertahap.

## 3. Perbedaan Frontend Flutter dan Backend Golang

| Aspek | Frontend (Flutter / Dart) | Backend (Golang) |
| --- | --- | --- |
| Lokasi Kode | `lib/`, `test/`, `pubspec.yaml` | `api-bas/` |
| Bahasa & Runtime | Dart `3.13.4` / Flutter `3.47.5` | Go `go1.27.5` (`windows/amd64`) |
| Tanggung Jawab | Antarmuka pengguna (UI), state aplikasi, konsumsi API | Logika server, routing, koneksi dan operasi database |
| Manajemen Paket | `pubspec.yaml` | `api-bas/go.mod` & `api-bas/go.sum` |
| Akses Database | Tidak mengakses MySQL langsung (melalui HTTP/API) | Mengakses MySQL/MariaDB langsung melalui `database/sql` + driver MySQL |

## 4. Struktur Direktori Backend

Backend ditempatkan pada direktori `api-bas/` sejajar dengan `lib/`, `test/`, dan `docs/`:

```text
api-bas/
├── controllers/
│   └── .gitkeep
├── models/
│   └── db.go
├── views/
│   └── .gitkeep
├── go.mod
├── go.sum
├── main.go
└── routes.go
```

## 5. Instalasi dan Verifikasi Golang

Verifikasi instalasi Golang dijalankan pada lingkungan Windows dengan perintah:

```powershell
go version
```

Output aktual:

```text
go version go1.27.5 windows/amd64
```

Pengujian program pertama (`api-bas/main.go`) sebelum integrasi database dijalankan dari direktori `api-bas/`:

```powershell
go run main.go
```

Output aktual:

```text
Halo, Golang!
```

## 6. Inisialisasi Module

Module Golang diinisialisasi di dalam direktori `api-bas/` (bukan pada root repository) dengan nama module `api-bas`:

```powershell
go mod init api-bas
```

Isi awal `api-bas/go.mod`:

```go
module api-bas

go 1.27.5
```

## 7. Pembuatan Database MySQL

Database dijalankan menggunakan **XAMPP MariaDB 10.4.32** pada port `3306`. Database `bas` dibuat dengan perintah SQL:

```sql
CREATE DATABASE IF NOT EXISTS bas
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;
```

Verifikasi dengan `SHOW DATABASES;` memastikan database `bas` tersedia di server MariaDB lokal.

## 8. Instalasi MySQL Driver

Driver MySQL dipasang dari direktori `api-bas/` menggunakan perintah:

```powershell
go get github.com/go-sql-driver/mysql
go mod tidy
```

Dependensi yang tercatat:
- `github.com/go-sql-driver/mysql v1.11.0`
- `filippo.io/edwards25519 v1.2.0`
- `github.com/klauspost/compress v1.19.2`

Seluruh dependensi tercatat pada `api-bas/go.mod` dan `api-bas/go.sum`.

## 9. Penjelasan `models/db.go`

File `api-bas/models/db.go` berada pada package `models` dan menyediakan:
- Fungsi helper `getEnv(key, fallback string) string` menggunakan `os.LookupEnv` agar environment variable yang di-set (termasuk string kosong atau nilai uji negatif) tetap terbaca, dan menggunakan nilai default laboratorium jika variabel belum di-set.
- Fungsi `ConnectDB() (*sql.DB, error)` yang:
  1. Membaca `DB_USER`, `DB_PASS`, `DB_HOST`, `DB_PORT`, dan `DB_NAME` beserta fallback default.
  2. Membentuk DSN MySQL dengan parameter `charset=utf8mb4&parseTime=True&loc=Local`.
  3. Membuka handle koneksi menggunakan `sql.Open("mysql", dsn)`.
  4. Memverifikasi koneksi aktif menggunakan `db.Ping()`.
  5. Menutup koneksi dan mengembalikan error terstruktur melalui `fmt.Errorf` apabila `sql.Open` atau `db.Ping` gagal (tanpa `log.Fatal()` di layer model).
  6. Menampilkan `Koneksi ke database bas berhasil` jika koneksi sukses.

## 10. Penjelasan `main.go`

File `api-bas/main.go` berada pada package `main` dan mengimpor `api-bas/models`:
1. Mencetak `Halo, Golang!`.
2. Memanggil `models.ConnectDB()`.
3. Jika terjadi error, mencetak pesan ke `os.Stderr` dan keluar dengan status `1` (`os.Exit(1)`).
4. Menutup koneksi database menggunakan `defer` saat `main()` selesai dijalankan.

Selain itu, `api-bas/routes.go` disiapkan sebagai placeholder (`RegisterRoutes()`) pada `package main` untuk pengembangan routing pada pertemuan selanjutnya.

## 11. Konfigurasi Environment Variables

| Variabel | Fungsi | Default Laboratorium |
| --- | --- | --- |
| `DB_USER` | Username MySQL | `root` |
| `DB_PASS` | Password MySQL | *(kosong)* |
| `DB_HOST` | Host server MySQL | `localhost` |
| `DB_PORT` | Port TCP MySQL | `3306` |
| `DB_NAME` | Nama database target | `bas` |

Tidak ada kredensial sensitif yang disimpan di dalam repository. Aturan `.env` dan artefak build Golang juga telah ditambahkan ke `.gitignore`.

## 12. Hasil Pengujian Koneksi (Positive Test)

Validasi kode dan pengujian koneksi dijalankan dari `api-bas/`:
- `go fmt ./...` -> exit code `0`
- `go vet ./...` -> exit code `0`
- `go build ./...` -> exit code `0`
- `go run main.go` (kondisi normal, MariaDB aktif di port `3306`, database `bas` tersedia):

```text
Halo, Golang!
Koneksi ke database bas berhasil
```

## 13. Hasil Pengujian Negatif (Negative Test)

Pengujian negatif dilakukan menggunakan override environment variable sementara pada sesi terminal tanpa mengubah konfigurasi permanen database:

1. **Password salah** (`DB_PASS=salah_password`):
   ```text
   Halo, Golang!
   Gagal terhubung ke database: gagal melakukan ping ke database bas: Error 1045 (28000): Access denied for user 'root'@'localhost' (using password: YES)
   exit status 1
   ```
2. **Database tidak tersedia** (`DB_NAME=bas_tidak_ada`):
   ```text
   Halo, Golang!
   Gagal terhubung ke database: gagal melakukan ping ke database bas_tidak_ada: Error 1049 (42000): Unknown database 'bas_tidak_ada'
   exit status 1
   ```
3. **MySQL tidak aktif / port tidak terjangkau** (`DB_PORT=3307`, simulasi koneksi ditolak karena proses `mysqld.exe` sudah berjalan aktif pada port `3306`):
   ```text
   Halo, Golang!
   Gagal terhubung ke database: gagal melakukan ping ke database bas: dial tcp 127.0.0.1:3307: connectex: No connection could be made because the target machine actively refused it.
   exit status 1
   ```

## 14. Hasil Pengujian Flutter

Pengujian regresi frontend dijalankan dari root repository setelah seluruh perubahan backend selesai:
- `flutter test` -> exit code `0`, `All tests passed!` (123 test case lulus, 0 gagal).
- `flutter analyze` -> exit code `0`, `No issues found! (ran in 23.2s)`.

Tidak ada file di `lib/**`, `test/**`, `pubspec.yaml`, maupun `analysis_options.yaml` yang diubah.

## 15. Kendala dan Penyelesaian

1. **Sebagian file `api-bas/` sudah dibuat sebelumnya**: Sebelumnya sudah terdapat `api-bas/go.mod`, `api-bas/main.go` (versi Halo, Golang!), `api-bas/controllers/.gitkeep`, dan `api-bas/views/.gitkeep`. Penyesuaian dilakukan secara inkremental tanpa menghapus struktur yang sudah benar.
2. **Proses MariaDB (`mysqld.exe`) sudah aktif di latar belakang**: Saat mencoba menjalankan `mysqld.exe` tambahan, muncul error lock file `ibdata1` pada `mysql_error.log` karena proses `mysqld.exe` (PID `14088`) sudah aktif mendengarkan port `3306`. Penyelesaian: menggunakan instance MariaDB yang sudah berjalan aktif tersebut dan mensimulasikan kondisi server tidak aktif pada pengujian negatif menggunakan port `3307`.
