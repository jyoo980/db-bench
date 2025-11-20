#!/bin/sh

# Check for database argument
if [ $# -eq 0 ]; then
        echo "Usage: $0 <database>"
        echo "  database: mysql, postgres, or sqlite"
        exit 1
fi

DB_TYPE=$1

tables="aka_name aka_title cast_info char_name comp_cast_type company_name company_type complete_cast info_type keyword kind_type link_type movie_companies movie_info movie_info_idx movie_keyword movie_link name person_info role_type title"
imdb_files_directory="/datasets/imdb/IMDB"
data_directory="/var/lib" # mount location within Docker

# Create the tables based on database type
case $DB_TYPE in
mysql)
        echo "Creating MySQL tables..."
        mysql -u root -prootpass <"/scripts/create-imdb-schema-mysql.sql"

        echo "Disabling strict mode for data loading..."
        mysql -u root -prootpass -e "SET GLOBAL sql_mode = 'NO_ENGINE_SUBSTITUTION';"

        echo "Loading data into MySQL tables..."
        for table in $tables; do
                echo "Loading $table..."
                mysql -u root -prootpass imdb -e "
                LOAD DATA INFILE '$imdb_files_directory/$table.csv' 
                INTO TABLE $table 
                FIELDS TERMINATED BY ',' 
                OPTIONALLY ENCLOSED BY '\"' 
                LINES TERMINATED BY '\n';
            "
        done
        echo "MySQL data load complete!"
        ;;
postgres | postgresql)
        echo "Creating PostgreSQL tables..."
        psql -U dbuser -d benchmark -f /scripts/create-imdb-schema-postgresql.sql

        echo "Loading data into PostgreSQL tables..."
        for table in $tables; do
                echo "Loading $table..."
                psql -U dbuser -d imdb -c "\COPY $table FROM '$imdb_files_directory/$table.csv' WITH (FORMAT csv, DELIMITER ',');"
        done
        echo "PostgreSQL data load complete!"
        ;;
sqlite)
        echo "Creating SQLite database and tables..."
        sqlite3 $data_directory/sqlite/imdb.db </scripts/create-imdb-schema-sqlite.sql

        echo "Loading data into SQLite tables..."
        for table in $tables; do
                echo "Loading $table..."
                sqlite3 $data_directory/sqlite/imdb.db <<EOF
.mode csv
.import $imdb_files_directory/$table.csv $table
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
