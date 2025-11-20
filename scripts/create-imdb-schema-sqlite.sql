-- SQLite schema for IMDB database

DROP TABLE IF EXISTS aka_name;
CREATE TABLE aka_name (
    id INTEGER NOT NULL PRIMARY KEY,
    person_id INTEGER NOT NULL,
    name TEXT NOT NULL,
    imdb_index VARCHAR(12),
    name_pcode_cf VARCHAR(5),
    name_pcode_nf VARCHAR(5),
    surname_pcode VARCHAR(5),
    md5sum VARCHAR(32)
);

DROP TABLE IF EXISTS aka_title;
CREATE TABLE aka_title (
    id INTEGER NOT NULL PRIMARY KEY,
    movie_id INTEGER NOT NULL,
    title TEXT NOT NULL,
    imdb_index VARCHAR(12),
    kind_id INTEGER NOT NULL,
    production_year INTEGER,
    phonetic_code VARCHAR(5),
    episode_of_id INTEGER,
    season_nr INTEGER,
    episode_nr INTEGER,
    note TEXT,
    md5sum VARCHAR(32)
);

DROP TABLE IF EXISTS cast_info;
CREATE TABLE cast_info (
    id INTEGER NOT NULL PRIMARY KEY,
    person_id INTEGER NOT NULL,
    movie_id INTEGER NOT NULL,
    person_role_id INTEGER,
    note TEXT,
    nr_order INTEGER,
    role_id INTEGER NOT NULL
);

DROP TABLE IF EXISTS char_name;
CREATE TABLE char_name (
    id INTEGER NOT NULL PRIMARY KEY,
    name TEXT NOT NULL,
    imdb_index VARCHAR(12),
    imdb_id INTEGER,
    name_pcode_nf VARCHAR(5),
    surname_pcode VARCHAR(5),
    md5sum VARCHAR(32)
);

DROP TABLE IF EXISTS comp_cast_type;
CREATE TABLE comp_cast_type (
    id INTEGER NOT NULL PRIMARY KEY,
    kind VARCHAR(32) NOT NULL
);

DROP TABLE IF EXISTS company_name;
CREATE TABLE company_name (
    id INTEGER NOT NULL PRIMARY KEY,
    name TEXT NOT NULL,
    country_code VARCHAR(255),
    imdb_id INTEGER,
    name_pcode_nf VARCHAR(5),
    name_pcode_sf VARCHAR(5),
    md5sum VARCHAR(32)
);

DROP TABLE IF EXISTS company_type;
CREATE TABLE company_type (
    id INTEGER NOT NULL PRIMARY KEY,
    kind VARCHAR(32) NOT NULL
);

DROP TABLE IF EXISTS complete_cast;
CREATE TABLE complete_cast (
    id INTEGER NOT NULL PRIMARY KEY,
    movie_id INTEGER,
    subject_id INTEGER NOT NULL,
    status_id INTEGER NOT NULL
);

DROP TABLE IF EXISTS info_type;
CREATE TABLE info_type (
    id INTEGER NOT NULL PRIMARY KEY,
    info VARCHAR(32) NOT NULL
);

DROP TABLE IF EXISTS keyword;
CREATE TABLE keyword (
    id INTEGER NOT NULL PRIMARY KEY,
    keyword TEXT NOT NULL,
    phonetic_code VARCHAR(5)
);

DROP TABLE IF EXISTS kind_type;
CREATE TABLE kind_type (
    id INTEGER NOT NULL PRIMARY KEY,
    kind VARCHAR(15) NOT NULL
);

DROP TABLE IF EXISTS link_type;
CREATE TABLE link_type (
    id INTEGER NOT NULL PRIMARY KEY,
    link VARCHAR(32) NOT NULL
);

DROP TABLE IF EXISTS movie_companies;
CREATE TABLE movie_companies (
    id INTEGER NOT NULL PRIMARY KEY,
    movie_id INTEGER NOT NULL,
    company_id INTEGER NOT NULL,
    company_type_id INTEGER NOT NULL,
    note TEXT
);

DROP TABLE IF EXISTS movie_info;
CREATE TABLE movie_info (
    id INTEGER NOT NULL PRIMARY KEY,
    movie_id INTEGER NOT NULL,
    info_type_id INTEGER NOT NULL,
    info TEXT NOT NULL,
    note TEXT
);

DROP TABLE IF EXISTS movie_info_idx;
CREATE TABLE movie_info_idx (
    id INTEGER NOT NULL PRIMARY KEY,
    movie_id INTEGER NOT NULL,
    info_type_id INTEGER NOT NULL,
    info TEXT NOT NULL,
    note TEXT
);

DROP TABLE IF EXISTS movie_keyword;
CREATE TABLE movie_keyword (
    id INTEGER NOT NULL PRIMARY KEY,
    movie_id INTEGER NOT NULL,
    keyword_id INTEGER NOT NULL
);

DROP TABLE IF EXISTS movie_link;
CREATE TABLE movie_link (
    id INTEGER NOT NULL PRIMARY KEY,
    movie_id INTEGER NOT NULL,
    linked_movie_id INTEGER NOT NULL,
    link_type_id INTEGER NOT NULL
);

DROP TABLE IF EXISTS name;
CREATE TABLE name (
    id INTEGER NOT NULL PRIMARY KEY,
    name TEXT NOT NULL,
    imdb_index VARCHAR(12),
    imdb_id INTEGER,
    gender VARCHAR(1),
    name_pcode_cf VARCHAR(5),
    name_pcode_nf VARCHAR(5),
    surname_pcode VARCHAR(5),
    md5sum VARCHAR(32)
);

DROP TABLE IF EXISTS person_info;
CREATE TABLE person_info (
    id INTEGER NOT NULL PRIMARY KEY,
    person_id INTEGER NOT NULL,
    info_type_id INTEGER NOT NULL,
    info TEXT NOT NULL,
    note TEXT
);

DROP TABLE IF EXISTS role_type;
CREATE TABLE role_type (
    id INTEGER NOT NULL PRIMARY KEY,
    role VARCHAR(32) NOT NULL
);

DROP TABLE IF EXISTS title;
CREATE TABLE title (
    id INTEGER NOT NULL PRIMARY KEY,
    title TEXT NOT NULL,
    imdb_index VARCHAR(12),
    kind_id INTEGER NOT NULL,
    production_year INTEGER,
    imdb_id INTEGER,
    phonetic_code VARCHAR(5),
    episode_of_id INTEGER,
    season_nr INTEGER,
    episode_nr INTEGER,
    series_years VARCHAR(49),
    md5sum VARCHAR(32)
);
