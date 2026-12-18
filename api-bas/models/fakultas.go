package models

type Fakultas struct {
	KdFakultas    string `db:"kd_fakultas" json:"kd_fakultas"`
	NamaFakultas  string `db:"nama_fakultas" json:"nama_fakultas"`
	NameFakultas  string `db:"name_fakultas" json:"name_fakultas"`
	NamaSingkat   string `db:"nama_singkat" json:"nama_singkat"`
}
