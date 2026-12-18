-- +migrate Up
-- Source: db_bas.sql (table kelas)
-- Additive migration. No DROP TABLE.

CREATE TABLE IF NOT EXISTS `kelas` (
  `kd_kelas` char(1) NOT NULL DEFAULT '',
  `nama_kelas` varchar(15) DEFAULT NULL,
  `balumni` char(1) NOT NULL COMMENT 'Field ini untuk mementukan kelas ini menerima alumni atau tidak',
  PRIMARY KEY (`kd_kelas`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1;
