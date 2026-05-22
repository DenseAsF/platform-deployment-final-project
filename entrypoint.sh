#!/bin/bash
set -e

echo "=== Starting Symfony Application ==="

echo "Waiting for database connection..."
max_retries=30
counter=0

until php bin/console dbal:run-sql "SELECT 1" --no-interaction > /dev/null 2>&1; do
    counter=$((counter + 1))
    if [ $counter -ge $max_retries ]; then
        echo "ERROR: Could not connect to database after $max_retries attempts"
        echo "Starting app without database..."
        break
    fi
    echo "Database not ready yet... retrying in 3s ($counter/$max_retries)"
    sleep 3
done

if [ $counter -lt $max_retries ]; then
    echo "Database connection established!"

    echo "Running database migrations..."
    php bin/console doctrine:migrations:migrate --no-interaction --allow-no-migration
fi

echo "Warming up cache..."
php bin/console cache:clear --env=prod --no-interaction
php bin/console cache:warmup --env=prod --no-interaction

chown -R www-data:www-data /var/www/html/var

echo "=== Application Ready ==="

exec "$@"
