# Production Deployment Guide

This guide covers deploying your Django application to production.

## Pre-Deployment Checklist

- [ ] All tests pass: `python manage.py test`
- [ ] Code is committed to git
- [ ] Environment variables are set in `.env`
- [ ] Database migrations are prepared: `python manage.py makemigrations`
- [ ] No hardcoded secrets in code
- [ ] DEBUG is set to False in production
- [ ] ALLOWED_HOSTS is configured correctly
- [ ] Static files are collected: `python manage.py collectstatic`
- [ ] Database backups are in place

## Environment Variables Setup

1. Copy `.env.example` to `.env` in production:
   ```bash
   cp .env.example .env
   ```

2. Update with your production values:
   ```
   DEBUG=False
   SECRET_KEY=<generate-a-strong-secret-key>
   ALLOWED_HOSTS=yourdomain.com,www.yourdomain.com
   DATABASE_URL=postgresql://user:password@host:5432/dbname
   SECURE_SSL_REDIRECT=True
   SESSION_COOKIE_SECURE=True
   CSRF_COOKIE_SECURE=True
   SECURE_HSTS_SECONDS=31536000
   ```

## Generate Secret Key

```python
from django.core.management.utils import get_random_secret_key
print(get_random_secret_key())
```

Or use:
```bash
python -c 'from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())'
```

## Local Development with Docker

### Start Services
```bash
docker-compose up -d
```

### Create Superuser
```bash
docker-compose exec web python manage.py createsuperuser
```

### View Logs
```bash
docker-compose logs -f web
```

### Stop Services
```bash
docker-compose down
```

## Heroku Deployment

### Prerequisites
- Heroku CLI installed
- Heroku account

### Deploy
```bash
# Login to Heroku
heroku login

# Create app
heroku create your-app-name

# Add PostgreSQL
heroku addons:create heroku-postgresql:hobby-dev

# Set environment variables
heroku config:set DEBUG=False
heroku config:set SECRET_KEY=$(python -c 'from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())')
heroku config:set ALLOWED_HOSTS=your-app-name.herokuapp.com

# Deploy
git push heroku main

# Run migrations
heroku run python manage.py migrate

# Create superuser
heroku run python manage.py createsuperuser

# View logs
heroku logs --tail
```

## AWS Deployment (Elastic Beanstalk)

### Prerequisites
- AWS account
- AWS CLI configured
- EB CLI installed

### Deploy
```bash
# Initialize EB
eb init -p python-3.11 django-app

# Create environment
eb create django-env

# Deploy
git push

# View logs
eb logs
```

## Manual Server Deployment (Ubuntu/Debian)

### 1. Install Dependencies
```bash
sudo apt update
sudo apt install -y python3 python3-pip python3-venv postgresql postgresql-contrib nginx
```

### 2. Create Application Directory
```bash
sudo mkdir -p /var/www/django-app
cd /var/www/django-app
```

### 3. Clone Repository
```bash
git clone your-repo-url .
```

### 4. Create Virtual Environment
```bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

### 5. Configure Database
```bash
sudo -u postgres psql
CREATE DATABASE django_db;
CREATE USER django_user WITH PASSWORD 'password';
ALTER ROLE django_user SET client_encoding TO 'utf8';
ALTER ROLE django_user SET default_transaction_isolation TO 'read committed';
ALTER ROLE django_user SET default_transaction_deferrable TO on;
ALTER ROLE django_user SET timezone TO 'UTC';
GRANT ALL PRIVILEGES ON DATABASE django_db TO django_user;
\q
```

### 6. Run Migrations
```bash
python manage.py migrate
python manage.py collectstatic --noinput
python manage.py createsuperuser
```

### 7. Create Gunicorn Service
Create `/etc/systemd/system/django.service`:
```ini
[Unit]
Description=Django Gunicorn Application
After=network.target

[Service]
User=www-data
WorkingDirectory=/var/www/django-app
ExecStart=/var/www/django-app/venv/bin/gunicorn \
    --workers 4 \
    --timeout 120 \
    --bind unix:/var/www/django-app/gunicorn.sock \
    config.wsgi:application
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

### 8. Enable and Start Service
```bash
sudo systemctl daemon-reload
sudo systemctl enable django
sudo systemctl start django
```

### 9. Configure Nginx
Create `/etc/nginx/sites-available/django`:
```nginx
upstream django {
    server unix:/var/www/django-app/gunicorn.sock;
}

server {
    listen 80;
    server_name your-domain.com www.your-domain.com;

    client_max_body_size 100M;

    location /static/ {
        alias /var/www/django-app/staticfiles/;
    }

    location /media/ {
        alias /var/www/django-app/media/;
    }

    location / {
        proxy_pass http://django;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

### 10. Enable Nginx Site
```bash
sudo ln -s /etc/nginx/sites-available/django /etc/nginx/sites-enabled/
sudo systemctl reload nginx
```

### 11. SSL with Let's Encrypt
```bash
sudo apt install certbot python3-certbot-nginx
sudo certbot --nginx -d your-domain.com
```

## Monitoring & Logging

### View Django Logs
```bash
tail -f logs/django.log
```

### Database Backups
```bash
# PostgreSQL backup
pg_dump -U django_user django_db > backup.sql

# Restore
psql -U django_user django_db < backup.sql
```

## Performance Optimization

1. Enable Caching
   ```python
   # settings.py
   CACHES = {
       'default': {
           'BACKEND': 'django.core.cache.backends.redis.RedisCache',
           'LOCATION': 'redis://127.0.0.1:6379/1',
       }
   }
   ```

2. Database Optimization
   - Add indexes to frequently queried fields
   - Use select_related() and prefetch_related()
   - Enable connection pooling

3. Static Files
   - Use CDN for static files (CloudFront, CloudFlare)
   - Enable gzip compression
   - Set far-future expires headers

4. Monitoring
   - Use New Relic or DataDog
   - Monitor application performance
   - Set up alerts

## Troubleshooting

### Common Issues

**502 Bad Gateway**
```bash
sudo systemctl status django
sudo tail -f /var/log/nginx/error.log
```

**Database Connection Error**
- Check DATABASE_URL in `.env`
- Verify database credentials
- Test connection: `psql -U user -d dbname -h host`

**Static Files Not Loading**
```bash
python manage.py collectstatic --clear --noinput
```

**Permission Denied**
```bash
sudo chown -R www-data:www-data /var/www/django-app
```

## Security Hardening

- [ ] Enable HTTPS (SSL/TLS)
- [ ] Set SECURE_SSL_REDIRECT = True
- [ ] Set SECURE_HSTS_SECONDS appropriately
- [ ] Keep dependencies updated
- [ ] Monitor for security vulnerabilities
- [ ] Use environment variables for secrets
- [ ] Enable logging and monitoring
- [ ] Regular security audits

## Resources

- [Django Deployment Checklist](https://docs.djangoproject.com/en/6.0/howto/deployment/checklist/)
- [Gunicorn Documentation](https://docs.gunicorn.org/)
- [Nginx Configuration](https://nginx.org/en/docs/)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
