#!/bin/bash

set -e

cd /var/www/html

echo "Waiting MySQL..."

until mysqladmin ping \
  --protocol=TCP \
  --ssl=0 \
  -h "$MYSQL_HOST" \
  -u "$MYSQL_USER" \
  -p"$MYSQL_PASSWORD" \
  --silent; do

  echo "MySQL not ready..."
  sleep 3

done

echo "MySQL OK"

echo "Waiting OpenSearch..."

until curl -s "http://$OPENSEARCH_HOST:$OPENSEARCH_PORT" > /dev/null; do

  echo "OpenSearch not ready..."
  sleep 3

done

echo "OpenSearch OK"

echo "Waiting Redis..."

until redis-cli -h "$REDIS_HOST" ping > /dev/null; do

  echo "Redis not ready..."
  sleep 3

done

echo "Redis OK"

if [ ! -f app/etc/env.php ]; then

    echo "Magento not installed"

    composer config --global http-basic.repo.magento.com \
      "$MAGENTO_PUBLIC_KEY" \
      "$MAGENTO_PRIVATE_KEY"

    if [ ! -f composer.json ]; then

        echo "Downloading Magento..."

        composer create-project \
        --repository-url=https://repo.magento.com/ \
        magento/project-community-edition="$MAGENTO_VERSION" .

    fi

    echo "Installing dependencies..."

    composer install

    echo "Running Magento setup..."

    php -d memory_limit=-1 bin/magento setup:install \
      --base-url="$MAGENTO_BASE_URL" \
      --db-host="$MYSQL_HOST" \
      --db-name="$MYSQL_DATABASE" \
      --db-user="$MYSQL_USER" \
      --db-password="$MYSQL_PASSWORD" \
      --admin-firstname="$MAGENTO_ADMIN_FIRSTNAME" \
      --admin-lastname="$MAGENTO_ADMIN_LASTNAME" \
      --admin-email="$MAGENTO_ADMIN_EMAIL" \
      --admin-user="$MAGENTO_ADMIN_USER" \
      --admin-password="$MAGENTO_ADMIN_PASSWORD" \
      --language="$MAGENTO_LANGUAGE" \
      --currency="$MAGENTO_CURRENCY" \
      --timezone="$MAGENTO_TIMEZONE" \
      --use-rewrites=1 \
      --backend-frontname="$MAGENTO_BACKEND_FRONTNAME" \
      --search-engine=opensearch \
      --opensearch-host="$OPENSEARCH_HOST" \
      --opensearch-port="$OPENSEARCH_PORT" \
      --cache-backend=redis \
      --cache-backend-redis-server="$REDIS_HOST" \
      --cache-backend-redis-db=0 \
      --page-cache=redis \
      --page-cache-redis-server="$REDIS_HOST" \
      --page-cache-redis-db=1 \
      --session-save=redis \
      --session-save-redis-host="$REDIS_HOST" \
      --session-save-redis-db=2

    echo "Configuring Redis..."

    yes | php bin/magento setup:config:set \
      --cache-backend=redis \
      --cache-backend-redis-server="$REDIS_HOST" \
      --cache-backend-redis-db=1

    yes | php bin/magento setup:config:set \
      --page-cache=redis \
      --page-cache-redis-server="$REDIS_HOST" \
      --page-cache-redis-db=2

    yes | php bin/magento setup:config:set \
      --session-save=redis \
      --session-save-redis-host="$REDIS_HOST" \
      --session-save-redis-log-level=4 \
      --session-save-redis-db=3

    echo "Disabling unused modules..."

    php bin/magento module:disable Magento_Marketplace
    php bin/magento module:disable Magento_Ups
    php bin/magento module:disable Magento_Usps
    php bin/magento module:disable Magento_AdminAdobeImsTwoFactorAuth
    php bin/magento module:disable Magento_TwoFactorAuth

    echo "Cleaning generated files..."

    rm -rf generated/*
    rm -rf var/view_preprocessed/*
    rm -rf var/cache/*
    rm -rf var/page_cache/*

    echo "Running setup upgrade..."

    php bin/magento setup:upgrade

    echo "Setting developer mode..."

    php bin/magento deploy:mode:set developer

    echo "Applying Magento configs..."

    php bin/magento config:set web/cookie/cookie_lifetime 2592000
    php bin/magento config:set web/seo/use_rewrites 1

    php bin/magento config:set catalog/seo/product_url_suffix /
    php bin/magento config:set catalog/seo/category_url_suffix /
    php bin/magento config:set catalog/custom_options/time_format 24h
    php bin/magento config:set catalog/custom_options/date_fields_order d,m,y

    php bin/magento config:set customer/address/street_lines 4
    php bin/magento config:set customer/address/company_show 0

    php bin/magento config:set persistent/options/enabled 1

    php bin/magento config:set admin/usage/enabled 0

    php bin/magento config:set system/adobe_stock_integration/enabled 0

    php bin/magento config:set dev/js/merge_files 0
    php bin/magento config:set dev/js/enable_js_bundling 0
    php bin/magento config:set dev/js/minify_files 0
    php bin/magento config:set dev/css/merge_css_files 0
    php bin/magento config:set dev/css/minify_files 0
    php bin/magento config:set dev/static/sign 0

    php bin/magento config:set admin/security/session_lifetime 31536000
    php bin/magento config:set admin/security/password_lifetime ''
    php bin/magento config:set admin/security/password_is_forced 0

    echo "Flushing cache..."

    php bin/magento cache:flush

    echo "Waiting Magento stabilize..."

    sleep 20

    echo "Deploying static content..."

    php -d memory_limit=-1 \
        bin/magento setup:static-content:deploy -f pt_BR en_US

    echo "Running DI compile..."

    php -d memory_limit=-1 bin/magento setup:di:compile

    echo "Reindexing..."

    php bin/magento indexer:reindex

    echo "Enabling cache..."

    php bin/magento cache:enable

    php bin/magento cache:clean

    php bin/magento cache:flush

    echo "Fixing permissions..."

    find var generated vendor pub/static pub/media app/etc \
      -type f -exec chmod g+w {} +

    find var generated vendor pub/static pub/media app/etc \
      -type d -exec chmod g+ws {} +

    chmod u+x bin/magento

fi

echo "Starting PHP-FPM..."

exec php-fpm