-- +migrate Up
-- Source: db_bas.sql (table kontrak_mk)
-- Additive migration. No DROP TABLE.

CREATE TABLE IF NOT EXISTS `kontrak_mk` (
  `id` int NOT NULL AUTO_INCREMENT,
  `npm` varchar(11) DEFAULT NULL,
  `kd_matkul` varchar(10) NOT NULL DEFAULT '',
  `kd_kelas` char(1) NOT NULL DEFAULT '',
  `tahun` char(1) DEFAULT NULL,
  `tri_semester` char(1) NOT NULL DEFAULT '',
  `thn_akademik` varchar(9) NOT NULL DEFAULT '',
  `semester` char(1) NOT NULL,
  `thn_akademik_now` varchar(9) NOT NULL,
  `semester_now` varchar(6) NOT NULL,
  `group_id_nonreg` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `npm` (`npm`)
) ENGINE=MyISAM AUTO_INCREMENT=138708 DEFAULT CHARSET=latin1;
