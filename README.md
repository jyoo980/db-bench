DBBench: Benchmarking Relational Database Systems

_DBBench_ is a set of tools and scripts that enable users to easily benchmark database systems with
    across a variety of workloads and datasets.
Currently,
    it comes pre-installed with [PostgreSQL](https://www.postgresql.org) and
    [MySQL](https://www.postgresql.org);
    support for additional RDMS are in progress.

## Requirements

- [Docker (>= 28.4.0)](https://docs.docker.com/get-started/get-docker/)
- [Python (>= 3.14)](https://www.python.org/downloads/release/python-3140/)

Ensure [Docker](https://docs.docker.com/get-started/get-docker/) is installed and running on your
    system; run the following command to check.

```sh
% docker --version
```

## Building DBBench

If you are running DBBench for the first time,
    or have made changes to any of the Docker-related files (e.g.,
    any `Dockerfile`, `docker-compose.yml`),
    run:

```sh
% docker-compose build
```
## Running DBBench

The database systems supported by DBBench are managed via a Docker Compose setup;
    which enables a separate container for each database instance.
You can start all databases by running:

```sh
% docker-compose up -d
```

Stop them via:

```sh
% docker-compose down
```

And view logs:

```sh
% docker-compose logs -f postgres
% docker-compose logs -f mysql
```

### Connecting to Database Instances

Ensure the database(s) you want to connect to are up and running.

- Connecting to PostgreSQL
    - `docker-compose exec postgres psql -U dbuser -d benchmark`

- Connecting to MySQL 
    - `docker-compose exec mysql mysql -u root -prootpass`

- Connecting to SQLite
    - First, run: `docker exec -it db-bench-sqlite /bin/sh`
    - Next (inside the container): `cd bin/`
    - Finally, run: `sqlite3`

Credentials (and passwords) are exposed in [`docker-compose.yml`](./docker-compose.yml).

## Loading Data

You can download the raw data (prior to ETL) via `get-datasets.py`, e.g.,

```sh
% ./get-datasets.py
```

Which will download the data under `datasets/`

### PostgreSQL

Run the following command to load the IMDB dataset into the `imdb` database in the `PostgreSQL` container:

```sh

% docker exec -it db-bench-postgres /scripts/load-data-imdb.sh postgres
```

This will create the `imdb` database for the `dbuser` user,
    which you can connect to with:

```sh
% docker-compose exec postgres psql -U dbuser -d imdb
```

Run the following command to load the TPC-H dataset into the `tpch` database in the `PostgreSQL` container:

```sh
% docker exec -it db-bench-postgres /scripts/load-data-tpch.sh postgres
```

This will create the `tpch` database for the `dbuser` user,
    which you can connect to with:

```sh
% docker-compose exec postgres psql -U dbuser -d tpch
```

### MySQL

Run the following command to load the IMDB dataset into the `imdb` database in the `MySQL` container:

```sh
% docker exec -it db-bench-mysql scripts/load-data-imdb.sh mysql
```

This will create the `imdb` database for the `root` user,
    which you can connect to with:

```sh
% docker-compose exec mysql mysql -u root -prootpass
mysql> use imdb;
```

Run the following command to load the TPC-H dataset into the `tpch` database in the `MySQL` container:

```sh
% docker exec -it db-bench-mysql scripts/load-data-tpch.sh mysql
```

This will create the `tpch` database for the `root` user,
    which you can connect to with:
```sh
% docker-compose exec mysql mysql -u root -prootpass
mysql> use tpch;
```

### SQLite

Run the following command to parse the IMDB dataset into the `imdb.db`
    database file required by SQLite:

```sh
% docker exec -it db-bench-sqlite scripts/load-data-imdb.sh sqlite
```

This creates the `imdb.db` file read by SQLite.
You can connect to the SQLite container and load it with the following commands:

- Connecting to SQLite
    - First, run: `docker exec -it db-bench-sqlite /bin/sh`
    - Run: `cd /var/lib/sqlite`
    - Finally: `sqlite3 imdb.db`


Run the following command to load the TPC-H dataset into the `tpch.db`
   database file required by SQLite:

```sh
% docker exec -it db-bench-sqlite scripts/load-data-tpch.sh sqlite
```

This creates the `tpch.db` file read by SQLite.
You can connect to the SQLite container and load it with the following commands:
- Connecting to SQLite
    - First, run: `docker exec -it db-bench-sqlite /bin/sh`
    - Run: `cd /var/lib/sqlite`
    - Finally: `sqlite3 tpch.db`

## Downloading Benchmarks

You can download the benchmarks used in `DBBench` (i.e., TPC-H and JOB) by running the following:

```sh
% ./get-benchmarks.py
```

Which will download the TPC-H and JOB queries under `benchmarks/tpch` and `benchmarks/job`
    respectively.

## Running Queries

First,
    ensure that the TPC-H and IMDB data have been loaded into each of the databases.
Below are example commands to run queries:

```sh
# Run query 1a from the JOB benchmark on MySQL, twice
% docker exec -it db-bench-mysql ./scripts/run-query.sh mysql imdb ./benchmarks/job/1a.sql 2
```

```sh
# Similarly on PostgreSQL
% docker exec -it db-bench-postgres ./scripts/run-query.sh postgres imdb ./benchmarks/job/1a.sql 2
```

```sh
# For SQLite
% docker exec -it db-bench-sqlite ./scripts/run-query.sh sqlite imdb ./benchmarks/job/1a.sql 2
```



```sh
# Run TPC-H query 6 on PostgreSQL, three times
% docker exec -it db-bench-postgres ./scripts/run-query.sh postgres tpch ./benchmarks/tpch/queries/q6.sql 3
```
