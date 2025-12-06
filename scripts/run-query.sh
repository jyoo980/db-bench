#!/bin/sh

# Check for database and query arguments
if [ $# -lt 4 ]; then
        echo "Usage: $0 <database_type> <database_name> <query_file> <iterations>"
        echo "  database_type: mysql, postgres, or sqlite"
        echo "  database_name: name of the database to query"
        echo "  query_file: path to SQL query file"
        echo "  iterations: number of times to run the query"
        echo ""
        echo "Optional environment variables:"
        echo "  EXPLAIN: if not 0, prepends EXPLAIN ANALYZE to the query (default: 0)"
        echo "  TIMEOUT: timeout in seconds for each query execution (default: none)"
        exit 1
fi

# required arguments
DB_TYPE=$1
DB_NAME=$2
QUERY_FILE=$3
NUM_ITERATIONS=$4

# optional environment variables with defaults
EXPLAIN_MODE=${EXPLAIN:-0}
TIMEOUT_SECONDS=${TIMEOUT:-}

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
                if [ -n "$TIMEOUT_SECONDS" ]; then
                        echo "$QUERY" | timeout -k 10s "${TIMEOUT_SECONDS}s" mysql -u root -prootpass "$DB_NAME"
                        if [ "$?" -eq 124 ]; then
                                echo "!!!Terminated!!! after ${TIMEOUT_SECONDS} seconds."
                        fi
                else
                        echo "$QUERY" | mysql -u root -prootpass "$DB_NAME"
                fi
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
                if [ -n "$TIMEOUT_SECONDS" ]; then
                        echo "$QUERY" | timeout -s SIGKILL "${TIMEOUT_SECONDS}s" psql -U dbuser -d "$DB_NAME"
                        if [ "$?" -eq 124 ]; then
                                echo "!!!Terminated!!! after ${TIMEOUT_SECONDS} seconds."
                        fi
                else
                        echo "$QUERY" | psql -U dbuser -d "$DB_NAME"
                fi
                i=$((i + 1))
        done
        ;;
sqlite)
        # sqlite does not support EXPLAIN ANALYZE
        # Prepare query with optional EXPLAIN ANALYZE
        if [ "$EXPLAIN_MODE" != "0" ]; then
                QUERY=".timer on
EXPLAIN QUERY PLAN
$(cat "$QUERY_FILE")"
        else
                QUERY=$(cat "$QUERY_FILE")
        fi

        i=1
        while [ $i -le $NUM_ITERATIONS ]; do
                echo "Running query on SQLite database '$DB_NAME'..."
                if [ -n "$TIMEOUT_SECONDS" ]; then
                        echo "$QUERY" | timeout -s SIGKILL "${TIMEOUT_SECONDS}s" sqlite3 "/var/lib/sqlite/$DB_NAME.db"
                        if [ "$?" -eq 124 ]; then
                                echo "!!!Terminated!!! after ${TIMEOUT_SECONDS} seconds."
                        fi
                else
                        echo "$QUERY" | sqlite3 "/var/lib/sqlite/$DB_NAME.db"
                fi
                i=$((i + 1))
        done
        ;;
*)
        echo "Unknown database type: $DB_TYPE"
        echo "Supported types: mysql, postgres, sqlite"
        exit 1
        ;;
esac
