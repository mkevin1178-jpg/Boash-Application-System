-- +migrate Up
-- Source: db_bas.sql (table program_studi)
-- Additive migration. No DROP TABLE.

CREATE TABLE IF NOT EXISTS `program_studi` (
  `kd_progstudi` char(1) NOT NULL DEFAULT '',
  `nama_progstudi` varchar(25) NOT NULL DEFAULT '',
  `name_progstudi` varchar(100) NOT NULL,
  `nama_singkat` varchar(2) DEFAULT NULL,
  `kd_fakultas` char(1) DEFAULT NULL,
  `kd_prodi_npm` char(1) DEFAULT NULL COMMENT 'Kode awalan npm',
  `kode_S1` varchar(5) CHARACTER SET latin1 COLLATE latin1_swedish_ci DEFAULT NULL COMMENT 'Kode di ijazah',
  `kode_D3` varchar(5) DEFAULT NULL,
  `id_prodi_feeder` varchar(100) CHARACTER SET latin1 COLLATE latin1_swedish_ci DEFAULT NULL,
  PRIMARY KEY (`kd_progstudi`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1;
