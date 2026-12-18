-- +migrate Up
-- Source: db_bas.sql (table matkul)
-- Additive migration. No DROP TABLE.

CREATE TABLE IF NOT EXISTS `matkul` (
  `kd_matkul` varchar(10) NOT NULL DEFAULT '',
  `nm_matkul` varchar(100) DEFAULT NULL,
  `nm_matkul_ina` varchar(100) DEFAULT NULL,
  `nm_matkul_short` varchar(50) DEFAULT NULL,
  `sks` tinyint(1) DEFAULT NULL,
  `deskripsi` text,
  `kd_kategori_mk` char(1) DEFAULT NULL,
  `ctujuan` text NOT NULL,
  `cuser_entry` varchar(12) DEFAULT NULL,
  `dentry` datetime DEFAULT NULL,
  `cuser_update` varchar(12) DEFAULT NULL,
  `dupdate` datetime DEFAULT NULL,
  `id_matkul_feeder` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`kd_matkul`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1;
