NAME		= inception
COMPOSE		= docker compose -f srcs/docker-compose.yml
DATA_DIR	= /home/$(USER)/data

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

logs:
	$(COMPOSE) logs -f

ps:
	$(COMPOSE) ps

clean:
	$(COMPOSE) down -v --rmi all

fclean: clean
	@sudo rm -rf $(DATA_DIR)/mariadb $(DATA_DIR)/wordpress
	@docker system prune -af --volumes

re: fclean all

.PHONY: all up down stop start logs ps clean fclean re