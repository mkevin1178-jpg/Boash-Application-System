# Models (DB Baseline)

Model Go ini memetakan 17 tabel dari `db_bas.sql` untuk kebutuhan integrasi database `api-bas`.

- Nama field mengikuti kolom SQL (tag `db`/`json`).
- Kolom nullable memakai `sql.Null*` / pointer-equivalent.
- Field sensitif `user.pass` dan `user.pass_sha1` disembunyikan dari JSON (`json:"-"`).
- Model ini baseline skema; endpoint/query repository belum diekspos otomatis.

Tabel: bimbingan_data, dosen, fakultas, fin_mhs_payment, jadwal_mk, kehadiran, kelas, kontrak_mk, mahasiswa, matkul, matkul_paket, nilai, program_studi, setting, staff, tbl_kehadiran, user.
