# Production Readiness Checklist

Use this checklist to ensure your Django application is ready for production deployment.

## Security

- [ ] `DEBUG` is set to `False` in production
- [ ] `SECRET_KEY` is generated and kept secret (not in version control)
- [ ] `ALLOWED_HOSTS` is properly configured for your domain
- [ ] `SECURE_SSL_REDIRECT` is enabled
- [ ] `SESSION_COOKIE_SECURE` is enabled
- [ ] `CSRF_COOKIE_SECURE` is enabled
- [ ] `SECURE_HSTS_SECONDS` is set appropriately (e.g., 31536000)
- [ ] `SECURE_HSTS_INCLUDE_SUBDOMAINS` is enabled
- [ ] `X_FRAME_OPTIONS` is set to "DENY"
- [ ] Security headers are properly configured
- [ ] CORS is properly configured (not allowing all origins)
- [ ] All dependencies are up-to-date: `pip list --outdated`
- [ ] No hardcoded secrets in source code
- [ ] `.env` file is in `.gitignore`
- [ ] Only necessary packages are installed

## Database

- [ ] Using PostgreSQL or similar production database (not SQLite)
- [ ] Database backups are configured
- [ ] `DATABASE_URL` is set from environment variable
- [ ] Database user has minimal required permissions
- [ ] Database connection pooling is enabled
- [ ] Indexes are created on frequently queried fields
- [ ] All migrations are applied: `python manage.py migrate`
- [ ] Database is backed up before deployment

## Code Quality

- [ ] All tests pass: `python manage.py test`
- [ ] Code style is consistent (PEP 8)
- [ ] No unused imports or variables
- [ ] Error handling is implemented
- [ ] Logging is configured properly
- [ ] No debug print statements in code
- [ ] Exception handling is appropriate
- [ ] Input validation is implemented
- [ ] CSRF protection is enabled on forms

## Static Files & Media

- [ ] Static files are collected: `python manage.py collectstatic`
- [ ] `STATIC_ROOT` is properly configured
- [ ] `STATIC_URL` is properly configured
- [ ] Media files are handled correctly
- [ ] Static files are served by web server (not Django)
- [ ] CDN is configured for static files (optional but recommended)
- [ ] Whitenoise is configured for static file serving

## Performance

- [ ] Database queries are optimized
- [ ] `select_related()` and `prefetch_related()` are used appropriately
- [ ] Caching is implemented where applicable
- [ ] Page load times are acceptable
- [ ] Database connection pooling is enabled
- [ ] Static files are minified/compressed
- [ ] Images are optimized

## Monitoring & Logging

- [ ] Logging is configured and tested
- [ ] Log files are rotated to prevent disk space issues
- [ ] Error monitoring is set up (Sentry, New Relic, etc.)
- [ ] Uptime monitoring is configured
- [ ] Database backups are monitored
- [ ] Disk space is monitored
- [ ] System health checks are in place

## Deployment

- [ ] Web server is configured (Nginx/Apache)
- [ ] Application server is configured (Gunicorn/uWSGI)
- [ ] Process manager is configured (systemd/supervisor)
- [ ] Reverse proxy is properly configured
- [ ] SSL certificate is valid and not expired
- [ ] Domain name is properly configured
- [ ] Email is configured for error notifications
- [ ] Admin user is created: `python manage.py createsuperuser`

## Environment Variables

- [ ] `.env` file is created from `.env.example`
- [ ] All required variables are set
- [ ] `SECRET_KEY` is strong and unique
- [ ] Database credentials are secure
- [ ] Email credentials are secure
- [ ] Third-party API keys are secure
- [ ] Variables are not hardcoded in settings

## Testing

- [ ] Unit tests pass
- [ ] Integration tests pass
- [ ] Load testing is done
- [ ] Security testing is performed
- [ ] Browser compatibility is tested
- [ ] Mobile responsiveness is tested

## Documentation

- [ ] Deployment instructions are documented
- [ ] Database schema is documented
- [ ] API documentation is available
- [ ] Environment variables are documented
- [ ] Backup/restore procedures are documented
- [ ] Troubleshooting guide is available

## Backup & Recovery

- [ ] Database backup strategy is in place
- [ ] Regular backups are tested and verified
- [ ] Recovery procedures are documented
- [ ] Backup retention policy is defined
- [ ] Disaster recovery plan is in place

## Post-Deployment

- [ ] Access admin panel and verify it works
- [ ] Test all major features
- [ ] Monitor error logs for issues
- [ ] Check database for errors
- [ ] Verify email notifications work
- [ ] Monitor performance metrics
- [ ] Review security headers with online tools
- [ ] Test from different locations/networks

## Maintenance Plan

- [ ] Regular security updates scheduled
- [ ] Dependency updates scheduled
- [ ] Database maintenance scheduled
- [ ] Log rotation configured
- [ ] Backup verification scheduled
- [ ] Performance monitoring scheduled

## Additional Recommendations

1. **Use Django System Check**
   ```bash
   python manage.py check --deploy
   ```

2. **Monitor with Tools**
   - Sentry for error tracking
   - New Relic/DataDog for performance
   - Uptime monitoring service
   - SSL monitoring

3. **Security**
   - Enable two-factor authentication for admin accounts
   - Implement rate limiting
   - Use security headers (CSP, HSTS, etc.)
   - Regular security audits

4. **Performance**
   - Use CDN for static assets
   - Implement caching strategy
   - Optimize database queries
   - Use connection pooling

5. **Documentation**
   - Keep deployment docs up-to-date
   - Document all custom configurations
   - Create runbooks for common issues
   - Maintain change log

## Resources

- [Django Security Documentation](https://docs.djangoproject.com/en/6.0/topics/security/)
- [Django Deployment Checklist](https://docs.djangoproject.com/en/6.0/howto/deployment/checklist/)
- [OWASP Security Guidelines](https://owasp.org/)
- [Mozilla Web Security Guidelines](https://infosec.mozilla.org/guidelines/web_security)
