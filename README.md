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

# Print every app Django has loaded from INSTALLED_APPS
make apps

# Create or update tables in ytube/db.sqlite3
make migrate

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

Starting the server the first time created an empty `ytube/db.sqlite3` file, because `settings.py` points SQLite at that path. `make migrate` is what fills the file with tables. It updates the schema for installed apps that have migrations.

`accounts` has no models and no migration files, so `migrate` created no tables for it. These installed apps do have models, and `make migrate` applied their migrations:

| App | Tables it created |
| --- | --- |
| `django.contrib.auth` | `auth_user`, `auth_group`, `auth_permission`, and the tables that link users, groups, and permissions |
| `django.contrib.admin` | `django_admin_log`, the history of edits made in the admin site |
| `django.contrib.contenttypes` | `django_content_type`, one row for each model Django knows about |
| `django.contrib.sessions` | `django_session`, login sessions |

`django_migrations` records which of those migrations have already been applied. `django.contrib.staticfiles` and `django.contrib.messages` are installed too, but they do not store rows, so they got no tables.

Registration can now insert a row in `auth_user`. Login can store a session in `django_session`. `db.sqlite3` is listed in `.gitignore`, so the local data file is not committed.

## What a Django app is

A Django app is one feature of the site, kept in its own folder. The project `ytube` is the whole site. An app is a piece of that site.

`ytube/accounts` is the app for sign-up and login. Django loads it because `'accounts'` is listed in `INSTALLED_APPS` in `settings.py`. Apps that ship with Django are listed there too, such as `django.contrib.auth` and `django.contrib.admin`. `accounts` is the one this project added.

## Create an app

`uv run django-admin startapp accounts` was run inside `ytube`, so the app is `ytube/accounts`. `startapp` adds a folder of files Django uses for one part of the site:

| File | Role |
| --- | --- |
| `apps.py` | App config. `AccountsConfig` registers the app name `accounts`. |
| `models.py` | Database tables for this feature. |
| `views.py` | Code that handles requests, including registration. |
| `forms.py` | The sign-up form, `CustomUserCreationForm`. |
| `templates/accounts/` | HTML pages for register, login, and logout. |
| `admin.py` | Admin site registration. |
| `tests.py` | Tests for this app. |
| `migrations/__init__.py` | Marks the folder where schema migrations will be stored. |

`make startapp app=accounts` does the same from the repo root: it creates `ytube\<name>` and adds that name to `INSTALLED_APPS` in `settings.py`. Django only loads apps listed there. `accounts` already exists, so that run skips creating the folder and only registers it.

## Server rendering and client rendering

Neither is better for every screen. Server-side rendering (SSR) means the server sends finished HTML. Client-side rendering (CSR) means the browser builds and updates the interface after the page loads.

| | Server-side rendering | Client-side rendering |
| --- | --- | --- |
| Who builds the page | The server fills an HTML template and sends the finished page | The browser downloads JavaScript, then that code builds the page |
| First response | HTML the browser can show immediately | A shell, then content after JavaScript runs and fetches data |
| How the next screen appears | A new request loads a new page | JavaScript updates the current page |
| Data | The server reads the database while rendering | The browser requests JSON, then renders it |
| Search engines | The content is in the first HTML response | The content appears only after JavaScript runs, unless extra work adds it to the first response |
| Fits | Register, login, a video page, an article | Live chat, a feed that inserts items without reloading, a dashboard that updates in place |
| In this project | `RegisterView` renders `accounts/register.html` on the server | Not used yet |

Use SSR for this site's pages. A live section inside a page, such as comments that update without a reload, can be CSR later. Django can serve the HTML page and a JSON endpoint for that one section.

## `RegisterView`

`RegisterView` in `ytube/accounts/views.py` is the sign-up view. A view is the Python that handles one request and returns a response. This class extends Django's `CreateView`, which shows a form on `GET` and saves it on a valid `POST`.

| Attribute or method | What it does |
| --- | --- |
| `form_class = CustomUserCreationForm` | The form with username, email, and the two password fields. |
| `template_name` | Renders `accounts/register.html` on the server. |
| `success_url = reverse_lazy('accounts:login')` | The URL `CreateView` would redirect to after a successful save. `reverse_lazy` waits until URLs are loaded, then looks up the name `login` in the `accounts` group. |
| `dispatch` | Runs first. A visitor who is already logged in is redirected to `/` and never sees the form. Everyone else continues to Django's normal `GET` or `POST` handling. |
| `form_valid` | Runs only after the form passes validation. The parent `form_valid` saves the user. `login` starts that user's session. The method then redirects to `/`. |

Invalid data never enters `form_valid`. Django calls `form_invalid` instead and shows `accounts/register.html` again with the errors. A mismatched password, a taken username, or a bad email stops there.

`accounts/urls.py` maps the class to a path:

```python
path("register/", views.RegisterView.as_view(), name="register")
```

`as_view()` turns the class into the callable Django's URL router expects. The same file maps `login/` to Django's `LoginView` and `logout/` to `LogoutView`. `app_name = "accounts"` is why the login route's full name is `accounts:login`. The project URL list in `ytube/ytube/urls.py` still only includes `admin/`, so these routes are not active until that file includes `accounts.urls`.

The first server start, on 10 December 2026 at 01:52, listened at http://127.0.0.1:8000/. `GET /` returned 200, which is Django's welcome page. `GET /json/version` returned 404 because this project has no such route. That start created the empty `ytube/db.sqlite3` file. `make migrate` later filled it with the tables described above.

## Environment

Copy `.env.example` to `.env` and fill in your ImageKit keys. `.env` is gitignored. `make copy-env` does that copy when `.env` is missing.

The SDK reads `IMAGEKIT_PRIVATE_KEY` from the environment. Load it before creating a client:

```python
from dotenv import load_dotenv
from imagekitio import ImageKit

load_dotenv()
client = ImageKit()
```
