package models

import "database/sql"

type Kehadiran struct {
	ID            int64          `db:"id" json:"id"`
	Userid        sql.NullString `db:"userid" json:"userid"`
	JamLogin      sql.NullString `db:"jam_login" json:"jam_login"`
	KdMatkul      string         `db:"kd_matkul" json:"kd_matkul"`
	KdKelas       sql.NullString `db:"kd_kelas" json:"kd_kelas"`
	Tanggal       string         `db:"tanggal" json:"tanggal"`
	Keterangan    string         `db:"keterangan" json:"keterangan"`
	Session       string         `db:"session" json:"session"`
	Tahun         string         `db:"tahun" json:"tahun"`
	TriSemester   string         `db:"tri_semester" json:"tri_semester"`
	ThnAkademik   string         `db:"thn_akademik" json:"thn_akademik"`
	Semester      string         `db:"semester" json:"semester"`
	GroupIDNonreg sql.NullInt64  `db:"group_id_nonreg" json:"group_id_nonreg"`
	CuserUpdate   sql.NullString `db:"cuser_update" json:"cuser_update"`
	Dupdate       sql.NullString `db:"dupdate" json:"dupdate"`
	BhadirCheck   string         `db:"bhadir_check" json:"bhadir_check"`
	BgantiCheck   string         `db:"bganti_check" json:"bganti_check"`
	CuserPic      sql.NullString `db:"cuser_pic" json:"cuser_pic"`
	DpicCheck     sql.NullString `db:"dpic_check" json:"dpic_check"`
}
