RESET = \033[0m
WHITE = \033[1;37m
GREEN = \033[0;92m
YELLOW = \033[0;93m
CYAN = \033[0;96m
UNDERLINE = \033[4m
BOLD = \033[1m

up:
	@mkdir -p /home/afaugero/
	@mkdir -p /home/afaugero/data/wordpress
	@mkdir -p /home/afaugero/data/mariadb
	@cd ./srcs && docker compose up -d
	@echo "${GREEN}${BOLD} ✓ Containers started successfully.${RESET}"

up_build:
	@mkdir -p /home/afaugero/
	@mkdir -p /home/afaugero/data/wordpress
	@mkdir -p /home/afaugero/data/mariadb
	@cd ./srcs && docker compose up --build -d
	@echo "${GREEN}${BOLD} ✓ Containers started successfully.${RESET}"

nuke:
	@cd ./srcs && docker compose down --volumes --remove-orphans
	@docker volume rm mariadb_data wordpress_data 2>/dev/null || true
	@docker rmi ${shell docker images -q} --force || true
	@echo "${GREEN}${BOLD} ✓ Containers and volumes removed successfully.${RESET}"

down:
	@cd ./srcs && docker compose down

delete:
	@sudo -v
	@sudo rm -rf /home/afaugero/data/wordpress
	@sudo rm -rf /home/afaugero/data/mariadb
	@echo "$(GREEN)$(BOLD) ✓ Data directories deleted successfully$(RESET)"

re:
	@make nuke && make up_build
	@echo "${GREEN}${BOLD} ✓ Containers restarted successfully.${RESET}"

.PHONY: up down re
