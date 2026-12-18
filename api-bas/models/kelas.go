package models

import "database/sql"

type Kelas struct {
	KdKelas   string         `db:"kd_kelas" json:"kd_kelas"`
	NamaKelas sql.NullString `db:"nama_kelas" json:"nama_kelas"`
	Balumni   string         `db:"balumni" json:"balumni"`
}
