COMPOSE = docker compose -f srcs/docker-compose.yml

all: volumes up

up:
	$(COMPOSE) up --build -d

start:
	$(COMPOSE) start

stop:
	$(COMPOSE) stop

logs:
	$(COMPOSE) logs

ps:
	$(COMPOSE) ps

volumes:
	mkdir -p /home/moaatik/data/mariadb
	mkdir -p /home/moaatik/data/wordpress

clean:
	$(COMPOSE) down

fclean:
	$(COMPOSE) down -v --rmi all
	sudo rm -rf /home/moaatik/data/mariadb/*
	sudo rm -rf /home/moaatik/data/wordpress/*

re: fclean all
