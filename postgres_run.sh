#!/bin/bash

# 1. Variables
CONTAINER_NAME="fastapi_postgres"
DB_NAME="blog"
DB_USER="bloguser"
DB_PASS="blogpass"
PG_ROOT_PASS="secret"

# 2. Run Docker Container
echo "Starting Postgres container..."
docker run -d \
  --name $CONTAINER_NAME \
  -p 5432:5432 \
  -e POSTGRES_PASSWORD=$PG_ROOT_PASS \
  postgres

# 3. Wait for Postgres to be ready
echo "Waiting for Postgres to start..."
sleep 5

# 4. Create User, Database, and Grant Permissions
echo "Setting up database and permissions..."
docker exec -it $CONTAINER_NAME psql -U postgres -c "CREATE USER $DB_USER WITH PASSWORD '$DB_PASS';"
docker exec -it $CONTAINER_NAME psql -U postgres -c "CREATE DATABASE $DB_NAME OWNER $DB_USER;"
docker exec -it $CONTAINER_NAME psql -U postgres -d $DB_NAME -c "GRANT ALL ON SCHEMA public TO $DB_USER;"

# 5. Run Alembic Migrations
echo "Generating and applying migrations..."
# Generate the migration file
alembic revision --autogenerate -m "initial schema"
# Apply the migration to the database
alembic upgrade head

echo "🚀 Setup complete! Connection URL: postgresql+psycopg://$DB_USER:$DB_PASS@localhost:5432/$DB_NAME"
