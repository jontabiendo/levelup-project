# One-command local setup for levelUp.
#   make dev    set up (first run only) and start the API and the React app
# Needs Python 3.9-3.11 and Node.js. To pick a Python: make dev PYTHON=python3.11

PYTHON ?= python3

.PHONY: dev setup

dev: setup  ## API on http://localhost:5000, app on http://localhost:3000
	@echo "Starting the API and the app. Press Ctrl+C to stop both."
	@trap 'kill 0' INT TERM EXIT; \
	.venv/bin/flask run -p 5000 & \
	(cd react-app && BROWSER=none NODE_OPTIONS=--openssl-legacy-provider npm start) & \
	wait

setup:
	@test -d .venv || $(PYTHON) -m venv .venv
	.venv/bin/pip install -q -r requirements.txt
	@test -f .env || cp .env.example .env
	@# The repo ships a seeded instance/dev.db; seed only a brand-new database
	@if [ -f instance/dev.db ]; then \
		.venv/bin/flask db upgrade; \
	else \
		.venv/bin/flask db upgrade && .venv/bin/flask seed all; \
	fi
	cd react-app && npm install
