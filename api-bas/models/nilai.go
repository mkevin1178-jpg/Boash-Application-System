package models

import "database/sql"

type Nilai struct {
	ID          int             `db:"id" json:"id"`
	KdMatkul    string          `db:"kd_matkul" json:"kd_matkul"`
	Npm         sql.NullString  `db:"npm" json:"npm"`
	Uas         float64         `db:"uas" json:"uas"`
	Uts         float64         `db:"uts" json:"uts"`
	Quis        float64         `db:"quis" json:"quis"`
	Tugas       float64         `db:"tugas" json:"tugas"`
	Hadir       float64         `db:"hadir" json:"hadir"`
	Seminar     float64         `db:"seminar" json:"seminar"`
	Bimbingan   float64         `db:"bimbingan" json:"bimbingan"`
	Makalah     float64         `db:"makalah" json:"makalah"`
	Lisan       float64         `db:"lisan" json:"lisan"`
	NaUas       float64         `db:"na_uas" json:"na_uas"`
	NaUts       float64         `db:"na_uts" json:"na_uts"`
	NaQuis      float64         `db:"na_quis" json:"na_quis"`
	NaTugas     float64         `db:"na_tugas" json:"na_tugas"`
	NaHadir     float64         `db:"na_hadir" json:"na_hadir"`
	NaSeminar   float64         `db:"na_seminar" json:"na_seminar"`
	NaMakalah   float64         `db:"na_makalah" json:"na_makalah"`
	NaBimbingan float64         `db:"na_bimbingan" json:"na_bimbingan"`
	NaLisan     float64         `db:"na_lisan" json:"na_lisan"`
	Hm          sql.NullString  `db:"hm" json:"hm"`
	Na          sql.NullFloat64 `db:"na" json:"na"`
	Am          float64         `db:"am" json:"am"`
	Mutu        float64         `db:"mutu" json:"mutu"`
	Nip         string          `db:"nip" json:"nip"`
	ThnAkademik string          `db:"thn_akademik" json:"thn_akademik"`
	Semester    string          `db:"semester" json:"semester"`
	Tahun       string          `db:"tahun" json:"tahun"`
	TriSemester string          `db:"tri_semester" json:"tri_semester"`
	Bmanual     sql.NullInt16   `db:"bmanual" json:"bmanual"`
	Cuserid     string          `db:"cuserid" json:"cuserid"`
	Dentry      sql.NullString  `db:"dentry" json:"dentry"`
}
