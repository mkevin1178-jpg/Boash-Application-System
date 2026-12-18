# BAS DB Migrations

Sumber struktur: `../../db_bas.sql` (17 tabel). Migrasi ini **additive** (`CREATE TABLE IF NOT EXISTS`) dan **tidak berisi DROP TABLE**.

## Tabel yang dicakup
1. fakultas
2. program_studi
3. kelas
4. matkul
5. dosen
6. staff
7. user
8. setting
9. mahasiswa
10. matkul_paket
11. jadwal_mk
12. kontrak_mk
13. nilai
14. fin_mhs_payment
15. kehadiran
16. tbl_kehadiran
17. bimbingan_data

## Catatan penting
- Jangan jalankan `db_bas.sql` mentah ke DB aktif (mengandung `DROP TABLE IF EXISTS` dan `CREATE DATABASE master`).
- Down migration sengaja no-op untuk mencegah penghapusan data. Rollback harus manual dan direview DBA.
- `tbl_kehadiran` dipertahankan terpisah dari `kehadiran` karena struktur/sumbernya berbeda; jangan digabung tanpa keputusan bisnis.
- Tabel `user` menyimpan kredensial/hash; model Go menandai field sensitif dengan `json:"-"`.
- Normalisasi engine/charset/FK fisik ditunda sampai audit data staging (sumber campur MyISAM/InnoDB dan latin1/utf8mb4).

## Menjalankan (golang-migrate CLI)
Contoh (PowerShell), sesuaikan DSN:

```powershell
$migrate = "migrate" # atau path binary golang-migrate
$dsn = "mysql://root:@tcp(localhost:3306)/bas?charset=utf8mb4&parseTime=True&loc=Local"
& $migrate -path ./api-bas/migrations -database $dsn up
```

Cek versi:
```powershell
& $migrate -path ./api-bas/migrations -database $dsn version
```

## Verifikasi cepat (MySQL)
```sql
SHOW TABLES;
SHOW CREATE TABLE mahasiswa;
SHOW CREATE TABLE kontrak_mk;
```
