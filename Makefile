.DEFAULT_GOAL := help

.PHONY: help sync env copy-env django-version imagekit check startproject startapp apps migrate run

help:
	@echo Available commands:
	@echo   make sync            Install dependencies from uv.lock
	@echo   make copy-env        Copy .env.example to .env if .env is missing
	@echo   make django-version  Print the installed Django version
	@echo   make imagekit        Check that ImageKit and dotenv import
	@echo   make check           Run django-version and imagekit
	@echo   make startproject    Create the ytube project if it does not exist
	@echo   make startapp app=name  Create an app in ytube\name and register it
	@echo   make apps            Print INSTALLED_APPS
	@echo   make migrate         Apply database migrations
	@echo   make run             Start the Django development server

sync:
	uv sync

copy-env env:
	@if exist .env (echo .env already exists) else (copy .env.example .env && echo Created .env)

django-version:
	uv run django-admin --version

imagekit:
	uv run python -c "import imagekitio, dotenv; print(imagekitio.__version__)"

check: django-version imagekit

startproject:
	@if exist ytube\manage.py (echo ytube project already exists) else (uv run django-admin startproject ytube)

startapp:
	@if "$(app)"=="" (echo Usage: make startapp app=name & exit /b 1)
	@if exist ytube\$(app)\apps.py (echo App $(app) already exists) else (uv run python ytube/manage.py startapp $(app) ytube/$(app))
	@set APP_NAME=$(app)&& uv run python -c "import os; from pathlib import Path; name=os.environ['APP_NAME']; p=Path('ytube/ytube/settings.py'); t=p.read_text(encoding='utf-8'); row='    '+chr(39)+name+chr(39)+','; old='INSTALLED_APPS = ['+chr(10); new=old+row+chr(10); print('INSTALLED_APPS already has '+name) if row in t else (p.write_text(t.replace(old, new, 1), encoding='utf-8'), print('Added '+name+' to INSTALLED_APPS')) if old in t else print('Could not find INSTALLED_APPS')"

apps:
	uv run python ytube/manage.py shell -c "from django.conf import settings; print(chr(10).join(settings.INSTALLED_APPS))"

migrate:
	uv run python ytube/manage.py migrate

run:
	uv run python ytube/manage.py runserver
