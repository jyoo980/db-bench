#!/bin/sh

# Check for database and query arguments
if [ $# -lt 3 ]; then
        echo "Usage: $0 <database_type> <database_name> <query_file>"
        echo "  database_type: mysql, postgres, or sqlite"
        echo "  database_name: name of the database to query"
        echo "  query_file: path to SQL query file"
        exit 1
fi

DB_TYPE=$1
DB_NAME=$2
QUERY_FILE=$3

# Check if query file exists
if [ ! -f "$QUERY_FILE" ]; then
        echo "Error: Query file '$QUERY_FILE' not found"
        exit 1
fi

case $DB_TYPE in
mysql)
        echo "Running query on MySQL database '$DB_NAME'..."
        mysql -u root -prootpass "$DB_NAME" <"$QUERY_FILE"
        ;;
postgres | postgresql)
        echo "Running query on PostgreSQL database '$DB_NAME'..."
        psql -U dbuser -d "$DB_NAME" -f "$QUERY_FILE"
        ;;
sqlite)
        echo "Running query on SQLite database '$DB_NAME'..."
        sqlite3 "/var/lib/sqlite/$DB_NAME.db" < "$QUERY_FILE"
        ;;
*)
        echo "Unknown database type: $DB_TYPE"
        echo "Supported types: mysql, postgres, sqlite"
        exit 1
        ;;
esac