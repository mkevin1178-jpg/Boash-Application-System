-- +migrate Up
-- Source: db_bas.sql (table fin_mhs_payment)
-- Additive migration. No DROP TABLE.

CREATE TABLE IF NOT EXISTS `fin_mhs_payment` (
  `nid` int NOT NULL AUTO_INCREMENT,
  `npm` varchar(11) DEFAULT NULL,
  `thn_akademik` varchar(9) DEFAULT NULL,
  `semester` varchar(6) DEFAULT NULL,
  `dpayment` date DEFAULT NULL,
  `npayment` double DEFAULT NULL,
  `cketerangan` varchar(100) DEFAULT NULL,
  `cuser_entry` varchar(12) DEFAULT NULL,
  `dentry` datetime DEFAULT NULL,
  `cuser_update` varchar(12) DEFAULT NULL,
  `dupdate` datetime DEFAULT NULL,
  `bdeleted` char(1) DEFAULT '0' COMMENT '1=Deleted',
  `cuser_delete` varchar(12) DEFAULT NULL,
  `ddelete` datetime DEFAULT NULL,
  `reg_id` varchar(10) DEFAULT NULL,
  `ntype` tinyint NOT NULL DEFAULT '0' COMMENT '1=Pendaftaran; 2=DPPS',
  PRIMARY KEY (`nid`)
) ENGINE=MyISAM AUTO_INCREMENT=65827 DEFAULT CHARSET=latin1;
