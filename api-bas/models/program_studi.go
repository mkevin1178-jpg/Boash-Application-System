package models

import "database/sql"

type ProgramStudi struct {
	KdProgstudi     string         `db:"kd_progstudi" json:"kd_progstudi"`
	NamaProgstudi   string         `db:"nama_progstudi" json:"nama_progstudi"`
	NameProgstudi   string         `db:"name_progstudi" json:"name_progstudi"`
	NamaSingkat     sql.NullString `db:"nama_singkat" json:"nama_singkat"`
	KdFakultas      sql.NullString `db:"kd_fakultas" json:"kd_fakultas"`
	KdProdiNpm      sql.NullString `db:"kd_prodi_npm" json:"kd_prodi_npm"`
	KodeS1          sql.NullString `db:"kode_S1" json:"kode_S1"`
	KodeD3          sql.NullString `db:"kode_D3" json:"kode_D3"`
	IDProdiFeeder   sql.NullString `db:"id_prodi_feeder" json:"id_prodi_feeder"`
}
