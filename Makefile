MAKEFLAGS = --warn-undefined-variables
SHELL = bash

MODULES := $(shell find modules -type f -name "main.tf" -exec dirname {} \; | sort -u)

##@ Docs:

.PHONY: docs
docs: docs-submodules docs-root ## Generate all docs (submodules + root README)

.PHONY: docs-submodules
docs-submodules: ## Generate README.md for each submodule
	@for dir in $(MODULES); do \
		echo "Generating docs for $$dir..."; \
		terraform-docs markdown table --output-file README.md --output-mode inject "$$dir"; \
	done

.PHONY: docs-root
docs-root: ## Update modules table on root README.md
	@echo "Updating modules table on root README.md..."
	@awk '/## Modules/{exit} {print}' README.md > README.tmp
	@echo "## Modules" >> README.tmp
	@echo "" >> README.tmp
	@echo "| Module | Path |" >> README.tmp
	@echo "|--------|------|" >> README.tmp
	@for dir in $(MODULES); do \
		module_name=$$(basename "$$dir"); \
		echo "| $$module_name | [./$$dir](./$$dir) |" >> README.tmp; \
	done
	@mv README.tmp README.md

##@ Cleanup:

.PHONY: clean-tf
clean-tf: ## cleanup .terraform and .terraform.lock.hcl
	@echo Cleanup terraform init files…
	@find . -type d -name '.terraform' -exec rm -rf {} +

