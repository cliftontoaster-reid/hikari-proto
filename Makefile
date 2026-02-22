.PHONY: help lint format generate generate-go test clean

# Colors for output
RESET := \033[0m
GREEN := \033[32m
BLUE := \033[34m
YELLOW := \033[33m

help: ## Display this help message
	@echo -e "$(BLUE)Hikari Proto - Available Commands$(RESET)"
	@echo -e ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(GREEN)%-20s$(RESET) %s\n", $$1, $$2}'
	@echo -e ""

lint: ## Lint all proto files
	@echo -e "$(YELLOW)Linting proto files...$(RESET)"
	buf lint proto
	@echo -e "$(GREEN)✓ Lint passed$(RESET)"

format: ## Format all proto files
	@echo -e "$(YELLOW)Formatting proto files...$(RESET)"
	buf format -w proto
	@echo -e "$(GREEN)✓ Formatted$(RESET)"

generate: ## Generate code for all languages (Go, Dart, Rust, TS)
	@echo -e "$(YELLOW)Generating code...$(RESET)"
	buf generate proto
	@echo -e "$(GREEN)✓ Code generated in $(BLUE)gen/$(RESET)"

status: ## Show git and generation status
	@echo -e "$(BLUE)Git Status:$(RESET)"
	@git status --short || true
	@echo -e ""
	@echo -e "$(BLUE)Generated files:$(RESET)"
	@echo -e "  $$(find gen/go -type f -name "*.pb.go" 2>/dev/null | wc -l) Go files"
	@echo -e "  $$(find gen/dart -type f -name "*.dart" 2>/dev/null | wc -l) Dart files"
	@echo -e "  $$(find gen/rust -type f -name "*.rs" 2>/dev/null | wc -l) Rust files"
	@echo -e "  $$(find gen/ts -type f -name "*.ts" 2>/dev/null | wc -l) TypeScript files"


.DEFAULT_GOAL := help
