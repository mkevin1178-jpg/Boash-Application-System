-- +migrate Up
-- Source: db_bas.sql (table matkul_paket)
-- Additive migration. No DROP TABLE.

CREATE TABLE IF NOT EXISTS `matkul_paket` (
  `id` int NOT NULL AUTO_INCREMENT,
  `kd_progstudi` char(1) NOT NULL DEFAULT '',
  `kd_jenjang` char(1) NOT NULL DEFAULT '',
  `kd_kelas` char(1) NOT NULL DEFAULT '',
  `kd_matkul` varchar(10) NOT NULL DEFAULT '',
  `tahun` char(1) DEFAULT NULL,
  `tri_semester` char(1) DEFAULT NULL,
  `thn_akademik` varchar(9) DEFAULT NULL,
  `semester` char(1) NOT NULL,
  `group_id_nonreg` tinyint DEFAULT NULL,
  `cuser_entry` varchar(12) DEFAULT NULL,
  `dentry` datetime DEFAULT NULL,
  `cuser_update` varchar(12) DEFAULT NULL,
  `dupdate` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=MyISAM AUTO_INCREMENT=5842 DEFAULT CHARSET=latin1;
