NAME = inception
COMPOSE = docker compose -f srcs/docker-compose.yml --env-file srcs/.env
DATA_DIR = $(HOME)/data

all: up

up:
	@mkdir -p $(DATA_DIR)/mariadb $(DATA_DIR)/wordpress
	$(COMPOSE) up -d --build

down:
	$(COMPOSE) down

stop:
	$(COMPOSE) stop

start:
	$(COMPOSE) start

build-maria-container:
	docker rm -f mariadb_teste
	docker build -t mariadb:teste srcs/requirements/mariadb
	docker image ls

run-maria-container:
	docker run -d --name mariadb_teste \
  	-e DB_ROOT_PASSWORD=rootpass \
  	-e DB_NAME=wordpress \
  	-e DB_USER=wpuser \
  	-e DB_PASSWORD=wppass \
  	mariadb:teste
	docker ps -a

cp-secrets:
	cp secrets/db_password.txt.example secrets/db_password.txt
	cp secrets/db_root_password.txt.example secrets/db_root_password.txt
	cp secrets/wp_admin_password.txt.example secrets/wp_admin_password.txt
	cp secrets/wp_user_password.txt.example secrets/wp_user_password.txt

clean-secrets:
	rm secrets/db_password.txt
	rm secrets/db_root_password.txt
	rm secrets/wp_admin_password.txt
	rm secrets/wp_user_password.txt


clean: down
	docker system prune -af


fclean:
	$(COMPOSE) down -v --rmi all
	sudo rm -rf $(DATA_DIR)/mariadb/* $(DATA_DIR)/wordpress/*

re: fclean all

.PHONY: all up down stop start clean fclean re
