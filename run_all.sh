#!/bin/sh

TIMEOUT=1200 # 20 minutes

# IMDB on PostgreSQL
echo "Running IMDB benchmark on PostgreSQL..."
python3 sweep-queries.py -o imdb_psql.json --timeout $TIMEOUT postgres imdb ./benchmarks/job/*.sql
python3 plot-queries.py -o imdb_psql.png imdb_psql.json

# IMDB on MySQL
echo "Running IMDB benchmark on MySQL..."
python3 sweep-queries.py -o imdb_mysql.json --timeout $TIMEOUT mysql imdb ./benchmarks/job/*.sql
python3 plot-queries.py -o imdb_mysql.png imdb_mysql.json

# IMDB on SQLite
echo "Running IMDB benchmark on SQLite..."
python3 sweep-queries.py -o imdb_sqlite.json --timeout $TIMEOUT sqlite imdb ./benchmarks/job/*.sql
python3 plot-queries.py -o imdb_sqlite.png imdb_sqlite.json

# TPC-H on PostgreSQL
echo "Running TPC-H benchmark on PostgreSQL..."
python3 sweep-queries.py -o tpch_psql.json --timeout $TIMEOUT postgres tpch ./benchmarks/tpch/queries/*.sql
python3 plot-queries.py -o tpch_psql.png tpch_psql.json

# TPC-H on MySQL
echo "Running TPC-H benchmark on MySQL..."
python3 sweep-queries.py -o tpch_mysql.json --timeout $TIMEOUT mysql tpch ./benchmarks/tpch/queries/*.sql
python3 plot-queries.py -o tpch_mysql.png tpch_mysql.json

# TPC-H on SQLite
echo "Running TPC-H benchmark on SQLite..."
python3 sweep-queries.py -o tpch_sqlite.json --timeout $TIMEOUT sqlite tpch ./benchmarks/tpch/queries/*.sql
python3 plot-queries.py -o tpch_sqlite.png tpch_sqlite.json
