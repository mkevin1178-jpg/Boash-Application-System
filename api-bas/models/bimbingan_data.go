package models

type BimbinganData struct {
	KdBimbingan      int    `db:"kd_bimbingan" json:"kd_bimbingan"`
	ThnAkademik      string `db:"thn_akademik" json:"thn_akademik"`
	Npm              string `db:"npm" json:"npm"`
	TglMulai         string `db:"tgl_mulai" json:"tgl_mulai"`
	TglSelesai       string `db:"tgl_selesai" json:"tgl_selesai"`
	Judul            string `db:"judul" json:"judul"`
	Topik            string `db:"topik" json:"topik"`
	Permasalahan     string `db:"permasalahan" json:"permasalahan"`
	Nip              string `db:"nip" json:"nip"`
	Proposal         int    `db:"proposal" json:"proposal"`
	SkProposal       string `db:"sk_proposal" json:"sk_proposal"`
	StatusProposal   int    `db:"status_proposal" json:"status_proposal"`
	TugasAkhir       int    `db:"tugas_akhir" json:"tugas_akhir"`
	SkTugasAkhir     string `db:"sk_tugas_akhir" json:"sk_tugas_akhir"`
	StatusTugasAkhir int    `db:"status_tugas_akhir" json:"status_tugas_akhir"`
}
