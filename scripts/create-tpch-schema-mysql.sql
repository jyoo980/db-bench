-- MySQL schema for TPC-H database

DROP DATABASE IF EXISTS tpch;
CREATE DATABASE IF NOT EXISTS tpch;
use tpch;

-- nation
DROP TABLE IF EXISTS nation;
CREATE TABLE nation (
  nationkey  INT,
  name       CHAR(25),
  regionkey  INT,
  comment    VARCHAR(152),
  dummy      VARCHAR(10),
  PRIMARY KEY (nationkey));

-- region
DROP TABLE IF EXISTS region;
CREATE TABLE region (
  regionkey  INT,
  name       CHAR(25),
  comment    VARCHAR(152),
  dummy      VARCHAR(10),
  PRIMARY KEY (regionkey));

-- supplier
DROP TABLE IF EXISTS supplier;
CREATE TABLE supplier (
  suppkey     INT,
  name        CHAR(25),
  address     VARCHAR(40),
  nationkey   INT,
  phone       CHAR(15),
  acctbal     DECIMAL(15,2),
  comment     VARCHAR(101),
  dummy       VARCHAR(10),
  PRIMARY KEY (suppkey));

-- customer
DROP TABLE IF EXISTS customer;
CREATE TABLE customer (
  custkey     INT,
  name        VARCHAR(25),
  address     VARCHAR(40),
  nationkey   INT,
  phone       CHAR(15),
  acctbal     DECIMAL(15,2),
  mktsegment  CHAR(10),
  comment     VARCHAR(117),
  dummy       VARCHAR(10),
  PRIMARY KEY (custkey));

-- part
DROP TABLE IF EXISTS part;
CREATE TABLE part (
  partkey     INT,
  name        VARCHAR(55),
  mfgr        CHAR(25),
  brand       CHAR(10),
  type        VARCHAR(25),
  size        INT,
  container   CHAR(10),
  retailprice DECIMAL(15,2) ,
  comment     VARCHAR(23) ,
  dummy       VARCHAR(10),
  PRIMARY KEY (partkey));

-- partsupp
DROP TABLE IF EXISTS partsupp;
CREATE TABLE partsupp (
  partkey     INT,
  suppkey     INT,
  availqty    INT,
  supplycost  DECIMAL(15,2),
  comment     VARCHAR(199),
  dummy       VARCHAR(10));

-- orders
DROP TABLE IF EXISTS orders;
CREATE TABLE orders (
  orderkey       INT,
  custkey        INT,
  orderstatus    CHAR(1),
  totalprice     DECIMAL(15,2),
  orderdate      DATE,
  orderpriority  CHAR(15),
  clerk          CHAR(15),
  shippriority   INT,
  comment        VARCHAR(79),
  dummy          VARCHAR(10),
  PRIMARY KEY (orderkey));

-- lineitem
DROP TABLE IF EXISTS lineitem;
CREATE TABLE lineitem (
  orderkey    INT,
  partkey     INT,
  suppkey     INT,
  linenumber  INT,
  quantity    DECIMAL(15,2),
  extendedprice  DECIMAL(15,2),
  discount    DECIMAL(15,2),
  tax         DECIMAL(15,2),
  returnflag  CHAR(1),
  linestatus  CHAR(1),
  shipdate    DATE,
  commitdate  DATE,
  receiptdate DATE,
  shipinstruct CHAR(25),
  shipmode    CHAR(10),
  comment     VARCHAR(44),
  dummy       VARCHAR(10));
