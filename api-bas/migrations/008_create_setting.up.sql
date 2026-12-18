-- +migrate Up
-- Source: db_bas.sql (table setting)
-- Additive migration. No DROP TABLE.

CREATE TABLE IF NOT EXISTS `setting` (
  `id` int NOT NULL AUTO_INCREMENT,
  `sebelum_mk` tinyint DEFAULT NULL,
  `setelah_mk` tinyint DEFAULT NULL,
  `akhir_absen` tinyint DEFAULT NULL,
  `waktu_sks` tinyint DEFAULT NULL,
  `tri_semester` char(1) DEFAULT NULL,
  `status` char(1) DEFAULT NULL,
  `thn_akademik` char(9) DEFAULT NULL,
  `semester` varchar(6) NOT NULL,
  `dprint` date DEFAULT NULL,
  `pmb_thn_akademik` char(9) NOT NULL,
  `thn_akademik_nilai_baru` varchar(255) DEFAULT NULL,
  `semester_nilai_baru` varchar(20) DEFAULT NULL,
  `tanggal_mulai_efektif` date DEFAULT NULL,
  `tanggal_akhir_efektif` date DEFAULT NULL,
  `tanggal_tutup_daftar` date DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=MyISAM AUTO_INCREMENT=2 DEFAULT CHARSET=latin1;
