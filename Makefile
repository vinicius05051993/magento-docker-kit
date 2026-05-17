up:
	docker compose up

build:
	docker compose build

rebuild:
	docker compose down -v
	docker compose build --no-cache
	docker compose up

down:
	docker compose down

reset:
	docker compose down -v

logs:
	docker compose logs -f

php:
	docker exec -it magento-php bash

mysql:
	docker exec -it magento-db mysql -u root -p

redis:
	docker exec -it magento-redis redis-cli

ssl:
	mkdir -p docker/certs
	mkcert -install
	mkcert -cert-file docker/certs/localhost.pem -key-file docker/certs/localhost-key.pem localhost

permissions:
	docker exec -it magento-php chown -R www-data:www-data /var/www/html

install:
	make ssl
	docker compose up -d --build