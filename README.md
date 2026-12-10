# django-ytube-clone

A YouTube-style site built with Django 6.1.4 on Python 3.14. The Django project is named `ytube`. The site skeleton is in place: it can start, show Django's welcome page, and store data in a local SQLite file. Video pages, accounts, and uploads are not built yet. ImageKit is installed so images and video can be delivered through its API later.

## What Django is

Django is a Python web framework for sites that have pages, a database, and user accounts. A framework is a set of libraries and conventions that handle the common parts of a web app so you write the parts that are specific to your site.

Django includes those common parts:

- URL routing sends each address, such as `/admin/`, to a piece of Python code.
- An ORM (object-relational mapper) reads and writes database rows as Python objects.
- Migrations create and update database tables from your models.
- The admin site is a generated interface for viewing and editing those rows.
- Authentication covers users, passwords, and login.
- Templates render HTML.
- Settings hold configuration such as the database and secret key.

`django-admin startproject ytube` generated that skeleton. `make run` starts it with Django's development server.

## Commands

Run these from the repo root unless a comment says otherwise. That is the folder with `pyproject.toml` and `Makefile`.

```powershell
# Create the uv project and pin Python 3.14
uv init --python 3.14 .

# Install Django into .venv and write uv.lock
uv add django

# Print the installed Django version
uv run django-admin --version

# Install the ImageKit SDK and python-dotenv
uv add imagekitio python-dotenv

# Check that ImageKit and dotenv import. Prints the ImageKit version
uv run python -c "import imagekitio, dotenv; print(imagekitio.__version__)"

# Copy .env.example to .env so ImageKit keys stay out of git
Copy-Item .env.example .env

# Create the Django project folder named ytube
uv run django-admin startproject ytube

# Check the Django project for configuration errors
uv run python ytube/manage.py check

# Start the development server at http://127.0.0.1:8000/
uv run python ytube/manage.py runserver

# Move into the Django project folder
cd .\ytube\

# Start the same server after cd ytube. manage.py is in this folder
uv run python manage.py runserver

# Create the accounts app. This was run inside ytube
uv run django-admin startapp accounts

# Create the database tables in ytube/db.sqlite3
uv run python ytube/manage.py migrate

# List every Make target
make

# Install dependencies already locked in uv.lock
make sync

# Copy .env.example to .env only when .env is missing
make copy-env

# Print the installed Django version
make django-version

# Check that ImageKit and dotenv import
make imagekit

# Run the Django version check and the ImageKit import check
make check

# Create the ytube project when ytube\manage.py is missing
make startproject

# Create an app in ytube\<name> and add it to INSTALLED_APPS
make startapp app=accounts

# Start the development server
make run
```

## Django, Flask, and FastAPI

All three are Python tools for handling HTTP requests. They draw the line between "included" and "you assemble it" in different places.

| | Django | Flask | FastAPI |
| --- | --- | --- | --- |
| What you get | A full site stack: ORM, admin, auth, forms, templates, migrations | A small core: routing and requests. Database, auth, and admin are separate packages | An API framework: routing, async requests, and request validation from type hints |
| Typical use | Server-rendered sites and apps with users and a database | Small sites and APIs where you pick each library | JSON APIs, often with an OpenAPI schema generated from the code |
| Database | Built-in ORM and migrations. This project uses SQLite | Add one, often SQLAlchemy or Flask-SQLAlchemy | Add one, often SQLAlchemy |
| Admin UI | Included | Add one, or build it | Build it, or use another tool |
| Style | Conventions for project layout, settings, and apps | Few conventions; structure is up to you | Type-hinted functions and async code |

This repo uses Django because a YouTube-style site needs pages, users, and stored videos. Flask would require choosing and wiring those pieces. FastAPI fits a JSON API more than a site with templates and an admin.

## Files in `ytube`

`uv run django-admin startproject ytube` created this layout. `uv run python ytube/manage.py check` reported no issues.

```text
ytube/
    manage.py
    db.sqlite3
    ytube/
        __init__.py
        asgi.py
        settings.py
        urls.py
        wsgi.py
        __pycache__/
```

The outer `ytube` folder is the project directory. It holds `manage.py` and the database file. The inner `ytube` folder is the Python package Django imports as `ytube.settings` and `ytube.urls`.

| File | Role |
| --- | --- |
| `ytube/manage.py` | Command-line entry point. It sets `DJANGO_SETTINGS_MODULE` to `ytube.settings` and runs commands such as `runserver` and `migrate`. |
| `ytube/db.sqlite3` | Local SQLite database file. Created when the development server starts. Gitignored. |
| `ytube/ytube/__init__.py` | Empty file that marks the inner folder as a Python package so `import ytube.settings` works. |
| `ytube/ytube/settings.py` | Project configuration: installed apps, middleware, templates, secret key, debug mode, and the database path `BASE_DIR / 'db.sqlite3'`. `BASE_DIR` is the outer `ytube` folder. |
| `ytube/ytube/urls.py` | Root URL routes. The only route so far is `admin/`, which points at Django's admin site. |
| `ytube/ytube/wsgi.py` | Entry point for synchronous production servers. `make run` uses this style of server. It loads `ytube.settings` and exposes `application`. |
| `ytube/ytube/asgi.py` | Entry point for asynchronous servers. Same settings load, for servers that speak ASGI instead of WSGI. |
| `ytube/ytube/__pycache__/` | Bytecode Python writes when those modules are imported. Generated, safe to delete, already covered by `.gitignore`. |

## SQLite database

`settings.py` tells Django to use SQLite and to store it at `ytube/db.sqlite3`. SQLite is a database kept in one file. There is no separate database server to install.

Starting the server with `uv run python ytube/manage.py runserver` opens that database, so Python creates the file. This project's file appeared at the same time the server logged `Starting WSGI development server` (10 December 2026, 01:52). The file is still 0 bytes. The server also printed that 18 migrations are unapplied for `admin`, `auth`, `contenttypes`, and `sessions`. Those migrations are what create the tables. Until you run them, the file is only a placeholder. The command is `uv run python ytube/manage.py migrate` in the command list above.

`db.sqlite3` is listed in `.gitignore`, so the local data file is not committed.

## Create an app

`uv run django-admin startapp accounts` was run inside `ytube`, so the app is `ytube/accounts`. `startapp` adds a folder of files Django uses for one part of the site:

| File | Role |
| --- | --- |
| `apps.py` | App config. `AccountsConfig` registers the app name `accounts`. |
| `models.py` | Database models for this app. |
| `views.py` | Request handlers. |
| `admin.py` | Admin site registration. |
| `tests.py` | Tests for this app. |
| `migrations/__init__.py` | Marks the folder where schema migrations will be stored. |

`make startapp app=accounts` does the same from the repo root: it creates `ytube\<name>` and adds that name to `INSTALLED_APPS` in `settings.py`. Django only loads apps listed there. `accounts` already exists, so that run skips creating the folder and only registers it.

The first server start, on 10 December 2026 at 01:52, listened at http://127.0.0.1:8000/. `GET /` returned 200, which is Django's welcome page. `GET /json/version` returned 404 because this project has no such route. The log also said 18 migrations were unapplied, and that start created the empty `ytube/db.sqlite3` file described above.

## Environment

Copy `.env.example` to `.env` and fill in your ImageKit keys. `.env` is gitignored. `make copy-env` does that copy when `.env` is missing.

The SDK reads `IMAGEKIT_PRIVATE_KEY` from the environment. Load it before creating a client:

```python
from dotenv import load_dotenv
from imagekitio import ImageKit

load_dotenv()
client = ImageKit()
```
