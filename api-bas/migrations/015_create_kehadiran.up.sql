-- +migrate Up
-- Source: db_bas.sql (table kehadiran)
-- Additive migration. No DROP TABLE.

CREATE TABLE IF NOT EXISTS `kehadiran` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `userid` varchar(12) DEFAULT NULL,
  `jam_login` varchar(8) DEFAULT '00:00:00',
  `kd_matkul` varchar(10) NOT NULL DEFAULT '',
  `kd_kelas` char(1) DEFAULT NULL,
  `tanggal` date NOT NULL DEFAULT '0000-00-00',
  `keterangan` char(1) NOT NULL DEFAULT '',
  `session` char(2) NOT NULL DEFAULT '',
  `tahun` char(1) NOT NULL DEFAULT '',
  `tri_semester` char(1) NOT NULL DEFAULT '',
  `thn_akademik` varchar(9) NOT NULL DEFAULT '',
  `semester` char(1) NOT NULL,
  `group_id_nonreg` int DEFAULT NULL,
  `cuser_update` varchar(12) DEFAULT NULL,
  `dupdate` datetime DEFAULT NULL,
  `bhadir_check` char(1) NOT NULL DEFAULT '0',
  `bganti_check` char(1) NOT NULL DEFAULT '0',
  `cuser_pic` varchar(12) DEFAULT NULL,
  `dpic_check` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx` (`kd_matkul`,`kd_kelas`,`tanggal`),
  KEY `userid` (`userid`),
  KEY `kd_matkul` (`kd_matkul`)
) ENGINE=MyISAM AUTO_INCREMENT=1863367 DEFAULT CHARSET=latin1;
