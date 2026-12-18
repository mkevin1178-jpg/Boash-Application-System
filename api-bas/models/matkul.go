package models

import "database/sql"

type Matkul struct {
	KdMatkul      string         `db:"kd_matkul" json:"kd_matkul"`
	NmMatkul      sql.NullString `db:"nm_matkul" json:"nm_matkul"`
	NmMatkulIna   sql.NullString `db:"nm_matkul_ina" json:"nm_matkul_ina"`
	NmMatkulShort sql.NullString `db:"nm_matkul_short" json:"nm_matkul_short"`
	Sks           sql.NullInt16  `db:"sks" json:"sks"`
	Deskripsi     sql.NullString `db:"deskripsi" json:"deskripsi"`
	KdKategoriMk  sql.NullString `db:"kd_kategori_mk" json:"kd_kategori_mk"`
	Ctujuan       string         `db:"ctujuan" json:"ctujuan"`
	CuserEntry    sql.NullString `db:"cuser_entry" json:"cuser_entry"`
	Dentry        sql.NullString `db:"dentry" json:"dentry"`
	CuserUpdate   sql.NullString `db:"cuser_update" json:"cuser_update"`
	Dupdate       sql.NullString `db:"dupdate" json:"dupdate"`
	IDMatkulFeeder sql.NullString `db:"id_matkul_feeder" json:"id_matkul_feeder"`
}
