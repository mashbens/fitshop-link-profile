# FitShop linktree — perintah singkat.  Ketik `make` untuk melihat daftar.
IMAGE ?= fitshop-linktree
NAME  ?= fitshop-linktree
PORT  ?= 8091

# Server VM (sama dengan undangan-nikah-arif)
VM_HOST ?= root@103.147.32.28
VM_PORT ?= 20262

.DEFAULT_GOAL := help
.PHONY: help dev build run fmt docker-build up down restart logs deploy nginx clean

help: ## Tampilkan daftar perintah
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  \033[36mmake %-13s\033[0m %s\n", $$1, $$2}'

dev: ## Jalankan lokal di http://localhost:8080 (go run)
	go run .

build: ## Build binary ke bin/fitshop
	CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o bin/fitshop .

run: build ## Build lalu jalankan binary
	./bin/fitshop

fmt: ## gofmt + go vet
	gofmt -w . && go vet ./...

docker-build: ## Build image Docker
	docker build -t $(IMAGE) .

up: docker-build ## Jalankan container di http://localhost:8091 (ganti: PORT=3000)
	-@docker rm -f $(NAME) >/dev/null 2>&1
	docker run -d --name $(NAME) -p $(PORT):8080 --restart unless-stopped $(IMAGE)
	@echo "✓ Buka http://localhost:$(PORT)"

down: ## Hentikan dan hapus container
	-docker rm -f $(NAME)

restart: down up ## Build ulang dan jalankan lagi

logs: ## Lihat log container lokal
	docker logs -f $(NAME)

deploy: ## Update VM (clone/git pull + docker compose) — push dulu ke GitHub
	VM_HOST=$(VM_HOST) VM_PORT=$(VM_PORT) ./deploy/deploy.sh

nginx: ## Pasang/refresh config nginx di VM (sekali saja, atau saat conf berubah)
	VM_HOST=$(VM_HOST) VM_PORT=$(VM_PORT) ./deploy/nginx.sh

clean: ## Hapus bin/ dan image Docker
	rm -rf bin
	-docker rmi $(IMAGE)
