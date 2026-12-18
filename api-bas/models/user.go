package models

import "database/sql"

type User struct {
	UserID    string         `db:"userid" json:"userid"`
	Nama      sql.NullString `db:"nama" json:"nama,omitempty"`
	Pass      sql.NullString `db:"pass" json:"-"`
	RoleID    sql.NullInt16  `db:"roleid" json:"roleid,omitempty"`
	Status    string         `db:"status" json:"status"`
	Aktif     string         `db:"aktif" json:"aktif"`
	LoginName sql.NullString `db:"login_name" json:"login_name,omitempty"`
	Babsen    sql.NullInt16  `db:"babsen" json:"babsen,omitempty"`
	Bperwalian sql.NullInt16 `db:"bperwalian" json:"bperwalian,omitempty"`
	Bujian    int16          `db:"bujian" json:"bujian"`
	PassSHA1  sql.NullString `db:"pass_sha1" json:"-"`
}
