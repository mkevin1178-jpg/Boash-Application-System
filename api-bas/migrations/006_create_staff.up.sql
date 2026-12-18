-- +migrate Up
-- Source: db_bas.sql (table staff)
-- Additive migration. No DROP TABLE.

CREATE TABLE IF NOT EXISTS `staff` (
  `nip` varchar(12) NOT NULL DEFAULT '',
  `nama` varchar(50) NOT NULL DEFAULT '',
  `tempat_lahir` varchar(30) DEFAULT NULL,
  `tgl_lahir` date DEFAULT '0000-00-00',
  `agama` varchar(15) DEFAULT NULL,
  `kelamin` char(1) DEFAULT NULL,
  `perkawinan` char(1) DEFAULT NULL,
  `warga_negara` varchar(30) DEFAULT NULL,
  `alamat` varchar(50) DEFAULT NULL,
  `kodepos` varchar(8) DEFAULT NULL,
  `tlp_rumah` varchar(15) DEFAULT NULL,
  `handphone` varchar(15) DEFAULT NULL,
  `email` varchar(50) DEFAULT NULL,
  `nm_istri_suami` varchar(50) DEFAULT NULL,
  `tgl_lahir_istri_suami` date DEFAULT NULL,
  `pekerjaan_istri_suami` varchar(30) DEFAULT NULL,
  `jumlah_anak` tinyint DEFAULT NULL,
  `foto` varchar(20) DEFAULT NULL,
  `status` char(1) DEFAULT NULL,
  `fungsi_jabatan` char(1) DEFAULT NULL,
  `tahun_masuk` varchar(4) DEFAULT NULL,
  `kode_jabatan` int NOT NULL,
  `cuser_entry` varchar(12) DEFAULT NULL,
  `dentry` datetime DEFAULT NULL,
  `cuser_update` varchar(12) DEFAULT NULL,
  `dupdate` datetime DEFAULT NULL,
  PRIMARY KEY (`nip`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1;
