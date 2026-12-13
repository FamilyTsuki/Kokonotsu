#!/bin/sh
set -e

psql --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
  --command "CREATE DATABASE \"$KOKONOTSU_TEST_DB_NAME\";"
