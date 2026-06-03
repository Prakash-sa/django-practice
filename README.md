# Django Project - Blog/Post Management

A production-ready Django 6.0 web application for creating, viewing, and managing blog posts. Configured with security best practices, environment variables, logging, and deployment support.

## Project Structure

```
django-project/
├── config/              # Django project settings
│   ├── settings.py      # Main configuration
│   ├── urls.py          # Root URL configuration
│   ├── asgi.py          # ASGI configuration
│   └── wsgi.py          # WSGI configuration
├── app/                 # Django app (posts/blog)
│   ├── models.py        # Database models
│   ├── views.py         # View logic
│   ├── urls.py          # App URL patterns
│   ├── forms.py         # Form definitions
│   ├── admin.py         # Django admin setup
│   └── migrations/      # Database migrations
├── manage.py            # Django management script
├── db.sqlite3           # SQLite database
└── venv/                # Virtual environment
```

## Production Ready Features

✅ **Security Hardened**
- Environment variable configuration via `python-decouple`
- Security headers and CSRF protection
- HTTPS and SSL ready
- Secure cookie handling

✅ **Database Flexible**
- Supports SQLite (development) and PostgreSQL (production)
- Database URL configuration via environment
- Connection pooling enabled

✅ **Deployment Ready**
- Docker & Docker Compose support
- Gunicorn WSGI server configured
- Procfile for Heroku deployment
- Nginx configuration examples
- Static file handling with WhiteNoise

✅ **Monitoring & Logging**
- Structured logging with rotation
- Error tracking support
- Health check endpoints
- Application monitoring ready

✅ **Code Quality**
- Enhanced models with validation
- Improved views with error handling
- Better form validation
- Admin customization

## Setup & Installation

### 1. Activate Virtual Environment
```bash
source venv/bin/activate
```

### 2. Install Dependencies
```bash
pip install -r requirements.txt
```

### 3. Create .env File
```bash
cp .env.example .env
# Edit .env with your configuration
```

### 4. Run Migrations
```bash
python manage.py migrate
```

## Essential Django Commands

### Database Management

```bash
# Create database migrations based on model changes
python manage.py makemigrations

# Apply migrations to database
python manage.py migrate

# Show migration status
python manage.py showmigrations

# Create a new app
python manage.py startapp myapp

# Create superuser for admin panel
python manage.py createsuperuser

# Reset database (destructive - deletes all data)
python manage.py flush
```

### Running the Server

```bash
# Start development server (default: http://127.0.0.1:8000)
python manage.py runserver

# Run on specific port
python manage.py runserver 8080

# Run on specific IP and port
python manage.py runserver 0.0.0.0:8000
```

### Django Shell

```bash
# Interactive Python shell with Django environment loaded
python manage.py shell

# Example usage inside shell:
# >>> from app.models import Post
# >>> Post.objects.all()
# >>> post = Post.objects.create(title='Hello', content='World')
```

### Static Files & Media

```bash
# Collect static files for production
python manage.py collectstatic

# Find static files
python manage.py findstatic <filename>
```

### Development & Debugging

```bash
# Check your project configuration
python manage.py check

# Show all installed apps
python manage.py startapp --help

# Create test data
python manage.py shell < create_data.py

# Run tests
python manage.py test

# Run tests for specific app
python manage.py test app

# Run specific test class
python manage.py test app.tests.MyTestCase

# Run specific test method
python manage.py test app.tests.MyTestCase.test_method

# Run tests with verbosity
python manage.py test --verbosity=2
```

### User Management

```bash
# Change user password
python manage.py changepassword username

# Create initial data
python manage.py loaddata fixture_name

# Dump data to fixture
python manage.py dumpdata > backup.json
```

### Useful Management Commands

```bash
# List all available management commands
python manage.py help

# Get help for specific command
python manage.py help migrate

# Show SQL for migrations without running them
python manage.py sqlmigrate app 0001
```

## Common Workflows

### Creating a New Feature

```bash
# 1. Update models in app/models.py
# 2. Create migration
python manage.py makemigrations

# 3. Review migration
python manage.py sqlmigrate app 0002

# 4. Apply migration
python manage.py migrate

# 5. Register in admin if needed (app/admin.py)
# 6. Create views and URLs
# 7. Test with server
python manage.py runserver
```

### Deploying to Production

```bash
# 1. Set DEBUG = False in settings.py
# 2. Collect static files
python manage.py collectstatic --noinput

# 3. Apply migrations
python manage.py migrate

# 4. Create superuser
python manage.py createsuperuser

# 5. Run gunicorn or other WSGI server
gunicorn config.wsgi:application
```

## URL Patterns

### Available Endpoints

- `/` - Home page
- `/posts/` - List all posts
- `/posts/<id>/` - View specific post
- `/posts/create/` - Create new post
- `/posts/<id>/delete/` - Delete post
- `/admin/` - Django admin panel

## Environment Variables (Best Practice)

Create a `.env` file (never commit this):

```
DEBUG=False
SECRET_KEY=your-secret-key-here
ALLOWED_HOSTS=localhost,127.0.0.1
DATABASE_URL=postgresql://user:password@localhost/dbname
```

Install python-decouple to use environment variables:

```bash
pip install python-decouple

# In settings.py:
from decouple import config
DEBUG = config('DEBUG', default=False, cast=bool)
SECRET_KEY = config('SECRET_KEY')
```

## Deployment

### Docker Deployment

```bash
# Build and run with Docker Compose
docker-compose up -d

# Create superuser
docker-compose exec web python manage.py createsuperuser

# View logs
docker-compose logs -f web
```

### Heroku Deployment

```bash
heroku create your-app-name
heroku addons:create heroku-postgresql:hobby-dev
git push heroku main
heroku run python manage.py createsuperuser
```

### Manual Server Deployment

See [DEPLOYMENT.md](DEPLOYMENT.md) for detailed instructions on deploying to:
- Ubuntu/Debian servers
- AWS Elastic Beanstalk
- DigitalOcean
- Custom VPS

### Production Checklist

Before deploying to production, review the [PRODUCTION_CHECKLIST.md](PRODUCTION_CHECKLIST.md) to ensure all requirements are met.

## Management Commands

Use the production management script for common tasks:

```bash
./manage_prod.sh setup              # Initial setup
./manage_prod.sh migrate            # Run migrations
./manage_prod.sh static             # Collect static files
./manage_prod.sh backup             # Backup database
./manage_prod.sh createsuperuser    # Create admin user
./manage_prod.sh check              # Run system checks
./manage_prod.sh logs               # View logs
./manage_prod.sh help               # Show all commands
```

## Troubleshooting

### Port Already in Use
```bash
# Kill process on port 8000 (macOS/Linux)
lsof -ti:8000 | xargs kill -9

# Then restart server
python manage.py runserver
```

### Migration Conflicts
```bash
# Show migration history
python manage.py showmigrations

# Rollback to specific migration
python manage.py migrate app 0001

# Delete migration file if not yet applied and redo it
```

### Database Issues
```bash
# Backup database before major changes
cp db.sqlite3 db.sqlite3.backup

# Reset database (WARNING: deletes all data)
python manage.py flush
python manage.py migrate
```

## Code Quality

### Style Issues Found and Fixed

- **config/urls.py:18** - Fixed missing space after comma in imports (PEP 8)
  - Before: `from django.urls import path,include`
  - After: `from django.urls import path, include`

## Resources

- [Django Official Documentation](https://docs.djangoproject.com/)
- [Django ORM Documentation](https://docs.djangoproject.com/en/6.0/topics/db/models/)
- [Django Forms Guide](https://docs.djangoproject.com/en/6.0/topics/forms/)
- [Django Admin Customization](https://docs.djangoproject.com/en/6.0/ref/contrib/admin/)

## Notes

- Django version: 6.0.6
- Database: SQLite (default, change in settings.py for production)
- Python version: 3.10+ recommended
