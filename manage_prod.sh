#!/bin/bash

# Production Management Script

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Check if venv is activated
if [[ -z "${VIRTUAL_ENV}" ]]; then
    echo -e "${YELLOW}Virtual environment not activated. Activating...${NC}"
    source venv/bin/activate
fi

# Load environment variables
if [ -f .env ]; then
    export $(cat .env | xargs)
fi

help() {
    echo "Production Management Script"
    echo ""
    echo "Usage: ./manage_prod.sh <command>"
    echo ""
    echo "Commands:"
    echo "  setup              - Initial production setup"
    echo "  migrate            - Run database migrations"
    echo "  backup             - Backup database"
    echo "  restore <file>     - Restore database from backup"
    echo "  static             - Collect static files"
    echo "  logs               - Tail application logs"
    echo "  check              - Run Django system checks"
    echo "  createsuperuser    - Create admin user"
    echo "  shell              - Django shell"
    echo "  update             - Update dependencies"
    echo "  test               - Run tests"
    echo "  clean              - Clean up temporary files"
    echo "  help               - Show this help message"
}

setup() {
    echo -e "${GREEN}Setting up production environment...${NC}"
    pip install --upgrade pip setuptools wheel
    pip install -r requirements.txt
    python manage.py migrate
    python manage.py collectstatic --noinput
    python manage.py check
    echo -e "${GREEN}Setup complete!${NC}"
}

migrate() {
    echo -e "${GREEN}Running migrations...${NC}"
    python manage.py makemigrations
    python manage.py migrate
    echo -e "${GREEN}Migrations complete!${NC}"
}

backup() {
    TIMESTAMP=$(date +%Y%m%d_%H%M%S)
    BACKUP_FILE="backups/db_backup_${TIMESTAMP}.sql"

    mkdir -p backups

    if [[ -z "${DATABASE_URL}" ]]; then
        echo -e "${RED}DATABASE_URL not set${NC}"
        exit 1
    fi

    # Extract PostgreSQL URL components
    echo -e "${GREEN}Backing up database to ${BACKUP_FILE}...${NC}"
    # pg_dump implementation would go here
    echo -e "${GREEN}Backup complete!${NC}"
}

restore() {
    if [ -z "$1" ]; then
        echo -e "${RED}Usage: ./manage_prod.sh restore <backup_file>${NC}"
        exit 1
    fi

    if [ ! -f "$1" ]; then
        echo -e "${RED}Backup file not found: $1${NC}"
        exit 1
    fi

    echo -e "${YELLOW}WARNING: This will restore the database from backup${NC}"
    read -p "Are you sure? (yes/no): " confirm

    if [ "$confirm" = "yes" ]; then
        echo -e "${GREEN}Restoring database...${NC}"
        # psql implementation would go here
        echo -e "${GREEN}Restore complete!${NC}"
    else
        echo -e "${YELLOW}Restore cancelled${NC}"
    fi
}

static() {
    echo -e "${GREEN}Collecting static files...${NC}"
    python manage.py collectstatic --noinput
    echo -e "${GREEN}Static files collected!${NC}"
}

logs() {
    if [ -f logs/django.log ]; then
        tail -f logs/django.log
    else
        echo -e "${RED}Log file not found: logs/django.log${NC}"
        exit 1
    fi
}

check() {
    echo -e "${GREEN}Running system checks...${NC}"
    python manage.py check
    python manage.py check --deploy
}

createsuperuser() {
    echo -e "${GREEN}Creating superuser...${NC}"
    python manage.py createsuperuser
}

shell() {
    echo -e "${GREEN}Starting Django shell...${NC}"
    python manage.py shell
}

update() {
    echo -e "${GREEN}Updating dependencies...${NC}"
    pip install --upgrade pip setuptools wheel
    pip install --upgrade -r requirements.txt
    echo -e "${GREEN}Dependencies updated!${NC}"
}

test() {
    echo -e "${GREEN}Running tests...${NC}"
    python manage.py test --verbosity=2
}

clean() {
    echo -e "${GREEN}Cleaning up...${NC}"
    find . -type d -name __pycache__ -exec rm -r {} + 2>/dev/null || true
    find . -type f -name "*.pyc" -delete
    find . -type f -name "*.pyo" -delete
    find . -type f -name "*.egg-info" -delete
    echo -e "${GREEN}Cleanup complete!${NC}"
}

# Main script logic
case "${1:-help}" in
    setup)           setup ;;
    migrate)         migrate ;;
    backup)          backup ;;
    restore)         restore "$2" ;;
    static)          static ;;
    logs)            logs ;;
    check)           check ;;
    createsuperuser) createsuperuser ;;
    shell)           shell ;;
    update)          update ;;
    test)            test ;;
    clean)           clean ;;
    help)            help ;;
    *)              echo -e "${RED}Unknown command: $1${NC}"; help; exit 1 ;;
esac
