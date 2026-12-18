-- +migrate Up
-- Source: db_bas.sql (table user)
-- Additive migration. No DROP TABLE.

CREATE TABLE IF NOT EXISTS `user` (
  `userid` varchar(12) NOT NULL DEFAULT '',
  `nama` varchar(75) DEFAULT NULL,
  `pass` varchar(50) DEFAULT NULL,
  `roleid` tinyint DEFAULT NULL,
  `status` char(1) NOT NULL DEFAULT '',
  `aktif` char(1) NOT NULL DEFAULT '',
  `login_name` varchar(50) DEFAULT NULL,
  `babsen` tinyint DEFAULT NULL,
  `bperwalian` tinyint DEFAULT NULL,
  `bujian` tinyint NOT NULL DEFAULT '0',
  `pass_sha1` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`userid`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1;
