DBBench: Benchmarking Relational Database Systems

_DBBench_ is a set of tools and scripts that enable users to easily benchmark database systems with
    across a variety of workloads and datasets.
Currently,
    it comes pre-installed with [PostgreSQL](https://www.postgresql.org) and
    [MySQL](https://www.postgresql.org);
    support for additional RDMS are in progress.

## Requirements

- [Docker (>= 28.4.0)](https://docs.docker.com/get-started/get-docker/)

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
    - `docker-compose exec mysql mysql -u dbuser -p benchmark`

- Connecting to SQLite
    - First, run: `docker exec -it db-bench-sqlite /bin/sh`
    - Next (inside the container): `cd bin/`
    - Finally, run: `sqlite3`

Credentials (and passwords) are exposed in [`docker-compose.yml`](./docker-compose.yml).