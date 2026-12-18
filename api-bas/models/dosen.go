package models

import "database/sql"

type Dosen struct {
	Nip                  string         `db:"nip" json:"nip"`
	Nid                  string         `db:"nid" json:"nid"`
	Nidn                 string         `db:"nidn" json:"nidn"`
	Nama                 string         `db:"nama" json:"nama"`
	TempatLahir          sql.NullString `db:"tempat_lahir" json:"tempat_lahir"`
	TglLahir             sql.NullString `db:"tgl_lahir" json:"tgl_lahir"`
	Agama                sql.NullString `db:"agama" json:"agama"`
	Kelamin              sql.NullString `db:"kelamin" json:"kelamin"`
	Perkawinan           sql.NullString `db:"perkawinan" json:"perkawinan"`
	WargaNegara          sql.NullString `db:"warga_negara" json:"warga_negara"`
	Alamat               sql.NullString `db:"alamat" json:"alamat"`
	Kodepos              sql.NullString `db:"kodepos" json:"kodepos"`
	TlpRumah             sql.NullString `db:"tlp_rumah" json:"tlp_rumah"`
	Handphone            sql.NullString `db:"handphone" json:"handphone"`
	Email                sql.NullString `db:"email" json:"email"`
	NmIstriSuami         sql.NullString `db:"nm_istri_suami" json:"nm_istri_suami"`
	TglLahirIstriSuami   sql.NullString `db:"tgl_lahir_istri_suami" json:"tgl_lahir_istri_suami"`
	PekerjaanIstriSuami  sql.NullString `db:"pekerjaan_istri_suami" json:"pekerjaan_istri_suami"`
	JumlahAnak           sql.NullInt16  `db:"jumlah_anak" json:"jumlah_anak"`
	NamaPerusahaan       sql.NullString `db:"nama_perusahaan" json:"nama_perusahaan"`
	AlmtPerusahaan       sql.NullString `db:"almt_perusahaan" json:"almt_perusahaan"`
	JabatanPerusahaan    sql.NullString `db:"jabatan_perusahaan" json:"jabatan_perusahaan"`
	TelpPerusahaan       sql.NullString `db:"telp_perusahaan" json:"telp_perusahaan"`
	JabatanFungsional    sql.NullString `db:"jabatan_fungsional" json:"jabatan_fungsional"`
	SkFungsional         sql.NullString `db:"sk_fungsional" json:"sk_fungsional"`
	Foto                 sql.NullString `db:"foto" json:"foto"`
	Status               sql.NullString `db:"status" json:"status"`
	Fungsi               string         `db:"fungsi" json:"fungsi"`
	TahunMasuk           sql.NullString `db:"tahun_masuk" json:"tahun_masuk"`
	BWebShow             string         `db:"bWebShow" json:"bWebShow"`
	CuserEntry           sql.NullString `db:"cuser_entry" json:"cuser_entry"`
	Dentry               sql.NullString `db:"dentry" json:"dentry"`
	CuserUpdate          sql.NullString `db:"cuser_update" json:"cuser_update"`
	Dupdate              sql.NullString `db:"dupdate" json:"dupdate"`
}
