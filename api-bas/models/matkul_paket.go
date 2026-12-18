package models

import "database/sql"

type MatkulPaket struct {
	ID            int            `db:"id" json:"id"`
	KdProgstudi   string         `db:"kd_progstudi" json:"kd_progstudi"`
	KdJenjang     string         `db:"kd_jenjang" json:"kd_jenjang"`
	KdKelas       string         `db:"kd_kelas" json:"kd_kelas"`
	KdMatkul      string         `db:"kd_matkul" json:"kd_matkul"`
	Tahun         sql.NullString `db:"tahun" json:"tahun"`
	TriSemester   sql.NullString `db:"tri_semester" json:"tri_semester"`
	ThnAkademik   sql.NullString `db:"thn_akademik" json:"thn_akademik"`
	Semester      string         `db:"semester" json:"semester"`
	GroupIDNonreg sql.NullInt16  `db:"group_id_nonreg" json:"group_id_nonreg"`
	CuserEntry    sql.NullString `db:"cuser_entry" json:"cuser_entry"`
	Dentry        sql.NullString `db:"dentry" json:"dentry"`
	CuserUpdate   sql.NullString `db:"cuser_update" json:"cuser_update"`
	Dupdate       sql.NullString `db:"dupdate" json:"dupdate"`
}
