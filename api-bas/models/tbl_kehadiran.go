package models

// TblKehadiran merepresentasikan tabel legacy tbl_kehadiran (tanpa primary key di SQL sumber).
// Dipertahankan sebagai model terpisah karena strukturnya berbeda dari tabel kehadiran.
type TblKehadiran struct {
	KdKehadiran int    `db:"kd_kehadiran" json:"kd_kehadiran"`
	Npm         string `db:"npm" json:"npm"`
	Waktu       string `db:"waktu" json:"waktu"`
	Jenis       string `db:"jenis" json:"jenis"`
}
