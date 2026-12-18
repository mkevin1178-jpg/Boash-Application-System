package models

import "database/sql"

type KontrakMk struct {
	ID            int            `db:"id" json:"id"`
	Npm           sql.NullString `db:"npm" json:"npm"`
	KdMatkul      string         `db:"kd_matkul" json:"kd_matkul"`
	KdKelas       string         `db:"kd_kelas" json:"kd_kelas"`
	Tahun         sql.NullString `db:"tahun" json:"tahun"`
	TriSemester   string         `db:"tri_semester" json:"tri_semester"`
	ThnAkademik   string         `db:"thn_akademik" json:"thn_akademik"`
	Semester      string         `db:"semester" json:"semester"`
	ThnAkademikNow string        `db:"thn_akademik_now" json:"thn_akademik_now"`
	SemesterNow   string         `db:"semester_now" json:"semester_now"`
	GroupIDNonreg int            `db:"group_id_nonreg" json:"group_id_nonreg"`
}
