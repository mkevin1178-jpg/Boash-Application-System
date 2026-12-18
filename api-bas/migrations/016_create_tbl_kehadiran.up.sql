-- +migrate Up
-- Source: db_bas.sql (table tbl_kehadiran)
-- Additive migration. No DROP TABLE.

CREATE TABLE IF NOT EXISTS `tbl_kehadiran` (
  `kd_kehadiran` int NOT NULL,
  `npm` varchar(15) NOT NULL,
  `waktu` datetime NOT NULL,
  `jenis` varchar(10) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
