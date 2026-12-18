-- +migrate Up
-- Source: db_bas.sql (table bimbingan_data)
-- Additive migration. No DROP TABLE.

CREATE TABLE IF NOT EXISTS `bimbingan_data` (
  `kd_bimbingan` int NOT NULL AUTO_INCREMENT,
  `thn_akademik` varchar(9) NOT NULL,
  `npm` varchar(12) NOT NULL,
  `tgl_mulai` date NOT NULL,
  `tgl_selesai` date NOT NULL,
  `judul` text NOT NULL,
  `topik` varchar(255) NOT NULL,
  `permasalahan` text NOT NULL,
  `nip` varchar(12) NOT NULL,
  `proposal` int NOT NULL,
  `sk_proposal` varchar(100) NOT NULL,
  `status_proposal` int NOT NULL,
  `tugas_akhir` int NOT NULL,
  `sk_tugas_akhir` varchar(100) NOT NULL,
  `status_tugas_akhir` int NOT NULL,
  PRIMARY KEY (`kd_bimbingan`),
  KEY `thn_akademik` (`thn_akademik`)
) ENGINE=InnoDB AUTO_INCREMENT=505 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
