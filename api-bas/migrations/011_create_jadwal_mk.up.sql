-- +migrate Up
-- Source: db_bas.sql (table jadwal_mk)
-- Additive migration. No DROP TABLE.

CREATE TABLE IF NOT EXISTS `jadwal_mk` (
  `id` int NOT NULL AUTO_INCREMENT,
  `kd_progstudi` char(1) NOT NULL DEFAULT '',
  `kd_jenjang` char(1) NOT NULL DEFAULT '',
  `kd_kelas` char(1) NOT NULL DEFAULT '',
  `kd_ruang` varchar(4) NOT NULL DEFAULT '',
  `kd_matkul` varchar(10) NOT NULL DEFAULT '',
  `nip` varchar(12) DEFAULT NULL,
  `nip_pengampu` varchar(12) DEFAULT NULL,
  `hari` varchar(6) NOT NULL DEFAULT '',
  `jam_mulai` varchar(8) DEFAULT '00:00:00',
  `jam_selesai` varchar(8) DEFAULT '00:00:00',
  `tahun` char(1) DEFAULT NULL,
  `tri_semester` char(1) NOT NULL DEFAULT '',
  `thn_akademik` varchar(9) NOT NULL DEFAULT '',
  `semester` char(1) NOT NULL,
  `tanggal` date DEFAULT NULL,
  `group_id_nonreg` int DEFAULT NULL,
  `session` int NOT NULL,
  `nsession` char(1) NOT NULL DEFAULT '1',
  `ctype` char(1) NOT NULL DEFAULT '1' COMMENT '1=Pertemuan;2=Quis;3=UTS;4=UAS',
  `cuser_entry` varchar(12) DEFAULT NULL,
  `dentry` datetime DEFAULT NULL,
  `cuser_update` varchar(12) DEFAULT NULL,
  `dupdate` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `kd_progstudi` (`kd_progstudi`),
  KEY `kd_jenjang` (`kd_jenjang`),
  KEY `kd_kelas` (`kd_kelas`),
  KEY `kd_matkul` (`kd_matkul`)
) ENGINE=MyISAM AUTO_INCREMENT=117680 DEFAULT CHARSET=latin1;
