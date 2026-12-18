package models

import "database/sql"

type FinMhsPayment struct {
	Nid         int             `db:"nid" json:"nid"`
	Npm         sql.NullString  `db:"npm" json:"npm"`
	ThnAkademik sql.NullString  `db:"thn_akademik" json:"thn_akademik"`
	Semester    sql.NullString  `db:"semester" json:"semester"`
	Dpayment    sql.NullString  `db:"dpayment" json:"dpayment"`
	Npayment    sql.NullFloat64 `db:"npayment" json:"npayment"`
	Cketerangan sql.NullString  `db:"cketerangan" json:"cketerangan"`
	CuserEntry  sql.NullString  `db:"cuser_entry" json:"cuser_entry"`
	Dentry      sql.NullString  `db:"dentry" json:"dentry"`
	CuserUpdate sql.NullString  `db:"cuser_update" json:"cuser_update"`
	Dupdate     sql.NullString  `db:"dupdate" json:"dupdate"`
	Bdeleted    sql.NullString  `db:"bdeleted" json:"bdeleted"`
	CuserDelete sql.NullString  `db:"cuser_delete" json:"cuser_delete"`
	Ddelete     sql.NullString  `db:"ddelete" json:"ddelete"`
	RegID       sql.NullString  `db:"reg_id" json:"reg_id"`
	Ntype       int16           `db:"ntype" json:"ntype"`
}
