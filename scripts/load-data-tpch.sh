#!/bin/sh

# Check for database argument
if [ $# -eq 0 ]; then
        echo "Usage: $0 <database>"
        echo "  database: mysql, postgres, or sqlite"
        exit 1
fi

DB_TYPE=$1

tables="customer lineitem nation orders part partsupp region supplier"
tpch_files_directory="/datasets/tpch/tpch"
data_directory="/var/lib" # mount location within Docker

# Create the tables based on database type
case $DB_TYPE in
mysql)
        echo "Creating MySQL tables..."
        mysql -u root -prootpass <"/scripts/create-tpch-schema-mysql.sql"

        echo "Disabling strict mode for data loading..."
        mysql -u root -prootpass -e "SET GLOBAL sql_mode = 'NO_ENGINE_SUBSTITUTION';"

        echo "Loading data into MySQL tables..."
        for table in $tables; do
                echo "Loading $table..."
                mysql -u root -prootpass tpch -e "
                LOAD DATA INFILE '$tpch_files_directory/$table.tbl'
                INTO TABLE $table 
                FIELDS TERMINATED BY '|'
                OPTIONALLY ENCLOSED BY '\"' 
                LINES TERMINATED BY '\n';
            "
        done
        echo "MySQL data load complete!"
        ;;
postgres | postgresql)
        echo "Creating PostgreSQL tables..."
        psql -U dbuser -d benchmark -f /scripts/create-tpch-schema-postgresql.sql

        echo "Loading data into PostgreSQL tables..."
        for table in $tables; do
                echo "Loading $table..."
                psql -U dbuser -d tpch -c "\COPY $table FROM '$tpch_files_directory/$table.tbl' WITH (FORMAT csv, DELIMITER '|');"
        done
        echo "PostgreSQL data load complete!"
        ;;
sqlite)
        sqlite_data_dir="/var/lib/sqlite"
        echo "Creating SQLite database and tables..."
        sqlite3 $data_directory/sqlite/tpch.db </scripts/create-tpch-schema-sqlite.sql

        echo "Loading data into SQLite tables..."
        for table in $tables; do
                echo "Loading $table..."
                sqlite3 $data_directory/sqlite/tpch.db <<EOF

.mode csv
.separator "|"
.import $tpch_files_directory/$table.tbl $table
EOF
        done
        echo "SQLite data load complete!"
        ;;
*)
        echo "Unknown database type: $DB_TYPE"
        echo "Supported types: mysql, postgres, sqlite"
        exit 1
        ;;
esac
