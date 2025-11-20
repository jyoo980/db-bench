#!/bin/sh

# Check for database and query arguments
if [ $# -lt 4 ]; then
        echo "Usage: $0 <database_type> <database_name> <query_file> <iterations>"
        echo "  database_type: mysql, postgres, or sqlite"
        echo "  database_name: name of the database to query"
        echo "  query_file: path to SQL query file"
        echo "  iterations: number of times to run the query"
        exit 1
fi

DB_TYPE=$1
DB_NAME=$2
QUERY_FILE=$3
NUM_ITERATIONS=$4

# Check if query file exists
if [ ! -f "$QUERY_FILE" ]; then
        echo "Error: Query file '$QUERY_FILE' not found"
        exit 1
fi

case $DB_TYPE in
mysql)
        i=1
        while [ $i -le $NUM_ITERATIONS ]; do
                echo "Running query on MySQL database '$DB_NAME'..."
                mysql -u root -prootpass "$DB_NAME" <"$QUERY_FILE"
                i=$((i + 1))
        done
        ;;
postgres | postgresql)
        i=1
        while [ $i -le $NUM_ITERATIONS ]; do
                echo "Running query on PostgreSQL database '$DB_NAME'..."
                psql -U dbuser -d "$DB_NAME" -f "$QUERY_FILE"
                i=$((i + 1))
        done
        ;;
sqlite)
        i=1
        while [ $i -le $NUM_ITERATIONS ]; do
                echo "Running query on SQLite database '$DB_NAME'..."
                sqlite3 "/var/lib/sqlite/$DB_NAME.db" < "$QUERY_FILE"
                i=$((i + 1))
        done
        ;;
*)
        echo "Unknown database type: $DB_TYPE"
        echo "Supported types: mysql, postgres, sqlite"
        exit 1
        ;;
esac