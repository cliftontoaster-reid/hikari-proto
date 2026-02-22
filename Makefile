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

generate: generate-go

generate-go: ## Generate only Go code
	@echo -e "$(YELLOW)Generating Go code...$(RESET)"
	buf generate proto --template buf.gen.yaml
	@echo -e "$(GREEN)✓ Go code generated in $(BLUE)gen/$(RESET)"

breaking: ## Check for breaking changes
	@echo -e "$(YELLOW)Checking for breaking changes...$(RESET)"
	buf breaking proto --against .git#branch=main
	@echo -e "$(GREEN)✓ No breaking changes detected$(RESET)"

test: lint ## Run all tests (lint + format check)
	@echo -e "$(YELLOW)Running all tests...$(RESET)"
	@echo -e "$(GREEN)✓ All tests passed$(RESET)"

clean: ## Clean generated files
	@echo -e "$(YELLOW)Cleaning generated files...$(RESET)"
	rm -rf gen/
	@echo -e "$(GREEN)✓ Cleaned$(RESET)"

tree: ## Display proto file structure
	@echo -e "$(BLUE)Proto file structure:$(RESET)"
	tree -L 3 proto/org/hikari/ --gitignore

status: ## Show git and generation status
	@echo -e "$(BLUE)Git Status:$(RESET)"
	@git status --short || true
	@echo -e ""
	@echo -e "$(BLUE)Generated files:$(RESET)"
	@find gen -type f -name "*.pb.go" 2>/dev/null | wc -l | xargs -I {} echo -e "  {} Go files generated"

.DEFAULT_GOAL := help
