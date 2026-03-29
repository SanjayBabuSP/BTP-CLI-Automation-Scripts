ifneq (,$(wildcard .env))
  include .env
  export
endif

ENV     ?= dev
PYTHON  := venv/bin/python
PYTEST  := venv/bin/pytest

.PHONY: dry-run subaccounts setup install test env-check

install:
	$(PYTHON) -m pip install -r requirements.txt

test:
	$(PYTEST) tests/ -v

env-check:
	@echo "ENV:                $(ENV)"
	@echo "BTP_GLOBAL_ACCOUNT: $(BTP_GLOBAL_ACCOUNT)"
	@for cmd in jq curl btp; do \
		command -v $$cmd && echo "✅ $$cmd" || echo "❌ $$cmd missing"; \
	done

dry-run:
	DRY_RUN=true $(PYTHON) scripts/main.py --dry-run \
	  --env $(ENV) \
	  --global-account $(BTP_GLOBAL_ACCOUNT)

subaccounts:
	$(PYTHON) scripts/main.py --step subaccounts \
	  --env $(ENV) \
	  --global-account $(BTP_GLOBAL_ACCOUNT)

setup:
	$(PYTHON) scripts/main.py \
	  --env $(ENV) \
	  --global-account $(BTP_GLOBAL_ACCOUNT)

subaccounts-all:
	$(PYTHON) scripts/main.py --step subaccounts --env dev --global-account $(BTP_GLOBAL_ACCOUNT)
	$(PYTHON) scripts/main.py --step subaccounts --env qa  --global-account $(BTP_GLOBAL_ACCOUNT)
	$(PYTHON) scripts/main.py --step subaccounts --env prod --global-account $(BTP_GLOBAL_ACCOUNT)

dry-run-all:
	DRY_RUN=true $(PYTHON) scripts/main.py --dry-run --env dev --global-account $(BTP_GLOBAL_ACCOUNT)
	DRY_RUN=true $(PYTHON) scripts/main.py --dry-run --env qa  --global-account $(BTP_GLOBAL_ACCOUNT)
	DRY_RUN=true $(PYTHON) scripts/main.py --dry-run --env prod --global-account $(BTP_GLOBAL_ACCOUNT)

setup-all:
	$(PYTHON) scripts/main.py --env dev  --global-account $(BTP_GLOBAL_ACCOUNT)
	$(PYTHON) scripts/main.py --env qa   --global-account $(BTP_GLOBAL_ACCOUNT)
	$(PYTHON) scripts/main.py --env prod --global-account $(BTP_GLOBAL_ACCOUNT)