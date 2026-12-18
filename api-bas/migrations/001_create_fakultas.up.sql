-- +migrate Up
-- Source: db_bas.sql (table fakultas)
-- Additive migration. No DROP TABLE.

CREATE TABLE IF NOT EXISTS `fakultas` (
  `kd_fakultas` char(1) NOT NULL,
  `nama_fakultas` varchar(50) NOT NULL,
  `name_fakultas` varchar(50) NOT NULL,
  `nama_singkat` varchar(10) NOT NULL,
  PRIMARY KEY (`kd_fakultas`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1;
