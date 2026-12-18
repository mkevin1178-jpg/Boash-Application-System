package models

import "database/sql"

type Setting struct {
	ID                   int            `db:"id" json:"id"`
	SebelumMk            sql.NullInt16  `db:"sebelum_mk" json:"sebelum_mk"`
	SetelahMk            sql.NullInt16  `db:"setelah_mk" json:"setelah_mk"`
	AkhirAbsen           sql.NullInt16  `db:"akhir_absen" json:"akhir_absen"`
	WaktuSks             sql.NullInt16  `db:"waktu_sks" json:"waktu_sks"`
	TriSemester          sql.NullString `db:"tri_semester" json:"tri_semester"`
	Status               sql.NullString `db:"status" json:"status"`
	ThnAkademik          sql.NullString `db:"thn_akademik" json:"thn_akademik"`
	Semester             string         `db:"semester" json:"semester"`
	Dprint               sql.NullString `db:"dprint" json:"dprint"`
	PmbThnAkademik       string         `db:"pmb_thn_akademik" json:"pmb_thn_akademik"`
	ThnAkademikNilaiBaru sql.NullString `db:"thn_akademik_nilai_baru" json:"thn_akademik_nilai_baru"`
	SemesterNilaiBaru    sql.NullString `db:"semester_nilai_baru" json:"semester_nilai_baru"`
	TanggalMulaiEfektif  sql.NullString `db:"tanggal_mulai_efektif" json:"tanggal_mulai_efektif"`
	TanggalAkhirEfektif  sql.NullString `db:"tanggal_akhir_efektif" json:"tanggal_akhir_efektif"`
	TanggalTutupDaftar   sql.NullString `db:"tanggal_tutup_daftar" json:"tanggal_tutup_daftar"`
}
