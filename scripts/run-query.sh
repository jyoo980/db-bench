#!/bin/sh

# Check for database and query arguments
if [ $# -lt 4 ]; then
        echo "Usage: $0 <database_type> <database_name> <query_file> <iterations> [explain]"
        echo "  database_type: mysql, postgres, or sqlite"
        echo "  database_name: name of the database to query"
        echo "  query_file: path to SQL query file"
        echo "  iterations: number of times to run the query"
        echo "  explain: optional, if not 0, prepends EXPLAIN ANALYZE to the query"
        exit 1
fi

# required arguments
DB_TYPE=$1
DB_NAME=$2
QUERY_FILE=$3
NUM_ITERATIONS=$4
EXPLAIN_MODE=${5:-0}

# Check if query file exists
if [ ! -f "$QUERY_FILE" ]; then
        echo "Error: Query file '$QUERY_FILE' not found"
        exit 1
fi

case $DB_TYPE in
mysql)
        # Prepare query with optional EXPLAIN ANALYZE
        if [ "$EXPLAIN_MODE" != "0" ]; then
                QUERY="EXPLAIN ANALYZE $(cat "$QUERY_FILE")"
        else
                QUERY=$(cat "$QUERY_FILE")
        fi

        i=1
        while [ $i -le $NUM_ITERATIONS ]; do
                echo "Running query on MySQL database '$DB_NAME'..."
                echo "$QUERY" | mysql -u root -prootpass "$DB_NAME"
                i=$((i + 1))
        done
        ;;
postgres | postgresql)
        # Prepare query with optional EXPLAIN ANALYZE
        if [ "$EXPLAIN_MODE" != "0" ]; then
                QUERY="EXPLAIN ANALYZE $(cat "$QUERY_FILE")"
        else
                QUERY=$(cat "$QUERY_FILE")
        fi

        i=1
        while [ $i -le $NUM_ITERATIONS ]; do
                echo "Running query on PostgreSQL database '$DB_NAME'..."
                echo "$QUERY" | psql -U dbuser -d "$DB_NAME"
                i=$((i + 1))
        done
        ;;
sqlite)
        # sqlite does not support EXPLAIN ANALYZE
        # Prepare query with optional EXPLAIN ANALYZE
        if [ "$EXPLAIN_MODE" != "0" ]; then
                QUERY=".timer on
$(cat "$QUERY_FILE")"
        else
                QUERY=$(cat "$QUERY_FILE")
        fi

        i=1
        while [ $i -le $NUM_ITERATIONS ]; do
                echo "Running query on SQLite database '$DB_NAME'..."
                echo "$QUERY" | sqlite3 "/var/lib/sqlite/$DB_NAME.db"
                i=$((i + 1))
        done
        ;;
*)
        echo "Unknown database type: $DB_TYPE"
        echo "Supported types: mysql, postgres, sqlite"
        exit 1
        ;;
esac
