package models

import "database/sql"

type JadwalMk struct {
	ID            int            `db:"id" json:"id"`
	KdProgstudi   string         `db:"kd_progstudi" json:"kd_progstudi"`
	KdJenjang     string         `db:"kd_jenjang" json:"kd_jenjang"`
	KdKelas       string         `db:"kd_kelas" json:"kd_kelas"`
	KdRuang       string         `db:"kd_ruang" json:"kd_ruang"`
	KdMatkul      string         `db:"kd_matkul" json:"kd_matkul"`
	Nip           sql.NullString `db:"nip" json:"nip"`
	NipPengampu   sql.NullString `db:"nip_pengampu" json:"nip_pengampu"`
	Hari          string         `db:"hari" json:"hari"`
	JamMulai      sql.NullString `db:"jam_mulai" json:"jam_mulai"`
	JamSelesai    sql.NullString `db:"jam_selesai" json:"jam_selesai"`
	Tahun         sql.NullString `db:"tahun" json:"tahun"`
	TriSemester   string         `db:"tri_semester" json:"tri_semester"`
	ThnAkademik   string         `db:"thn_akademik" json:"thn_akademik"`
	Semester      string         `db:"semester" json:"semester"`
	Tanggal       sql.NullString `db:"tanggal" json:"tanggal"`
	GroupIDNonreg sql.NullInt64  `db:"group_id_nonreg" json:"group_id_nonreg"`
	Session       int            `db:"session" json:"session"`
	Nsession      string         `db:"nsession" json:"nsession"`
	Ctype         string         `db:"ctype" json:"ctype"`
	CuserEntry    sql.NullString `db:"cuser_entry" json:"cuser_entry"`
	Dentry        sql.NullString `db:"dentry" json:"dentry"`
	CuserUpdate   sql.NullString `db:"cuser_update" json:"cuser_update"`
	Dupdate       sql.NullString `db:"dupdate" json:"dupdate"`
}
