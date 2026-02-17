#!/bin/bash

###############################################################################
# AI Landing - cPanel Diagnostic Script
# Usage: bash diagnose_cpanel.sh
# This script diagnoses the cause of frequent 500 errors
###############################################################################

echo "=========================================="
echo "AI Landing - Diagnostic Report"
echo "=========================================="
echo ""

PROJECT_ROOT=$(pwd)
CORE_DIR="$PROJECT_ROOT/core"

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Test results
ERRORS=0
WARNINGS=0

# Helper functions
check_file() {
    if [ -f "$1" ]; then
        echo -e "${GREEN}✓${NC} $2"
        return 0
    else
        echo -e "${RED}✗${NC} $2 (not found: $1)"
        ((ERRORS++))
        return 1
    fi
}

check_dir() {
    if [ -d "$1" ]; then
        echo -e "${GREEN}✓${NC} $2"
        return 0
    else
        echo -e "${RED}✗${NC} $2 (not found: $1)"
        ((ERRORS++))
        return 1
    fi
}

check_writable() {
    if [ -w "$1" ]; then
        echo -e "${GREEN}✓${NC} $2 (writable)"
        return 0
    else
        echo -e "${YELLOW}⚠${NC} $2 (NOT writable - may cause errors)"
        ((WARNINGS++))
        return 1
    fi
}

echo "=== 1. File Structure ==="
echo ""
check_file "$PROJECT_ROOT/index.php" "Root index.php"
check_dir "$CORE_DIR" "Core directory"
check_file "$CORE_DIR/.env" ".env configuration"
check_file "$CORE_DIR/composer.json" "Composer config"
check_file "$PROJECT_ROOT/.htaccess" ".htaccess"
check_dir "$CORE_DIR/vendor" "Vendor (Composer dependencies)"
check_dir "$CORE_DIR/storage" "Storage directory"
check_dir "$CORE_DIR/bootstrap/cache" "Bootstrap cache"
echo ""

echo "=== 2. PHP Version & Extensions ==="
echo ""
echo "PHP Version:"
php -v | head -1
echo ""

echo "Required Extensions:"
php -m | grep -i -E "(pdo_mysql|mysqli)" > /dev/null && echo -e "${GREEN}✓${NC} MySQL PDO/MySQLi" || echo -e "${RED}✗${NC} MySQL PDO/MySQLi - MISSING"
php -m | grep -i "openssl" > /dev/null && echo -e "${GREEN}✓${NC} OpenSSL" || echo -e "${RED}✗${NC} OpenSSL - MISSING"
php -m | grep -i "mbstring" > /dev/null && echo -e "${GREEN}✓${NC} MBString" || echo -e "${RED}✗${NC} MBString - MISSING"
php -m | grep -i "tokenizer" > /dev/null && echo -e "${GREEN}✓${NC} Tokenizer" || echo -e "${RED}✗${NC} Tokenizer - MISSING"
php -m | grep -i "xml" > /dev/null && echo -e "${GREEN}✓${NC} XML" || echo -e "${RED}✗${NC} XML - MISSING"
php -m | grep -i "ctype" > /dev/null && echo -e "${GREEN}✓${NC} CTYPE" || echo -e "${RED}✗${NC} CTYPE - MISSING"
php -m | grep -i "json" > /dev/null && echo -e "${GREEN}✓${NC} JSON" || echo -e "${RED}✗${NC} JSON - MISSING"
echo ""

echo "=== 3. Permissions ==="
echo ""
echo "Directory Permissions:"
STORAGE_PERM=$(stat -c %a "$CORE_DIR/storage" 2>/dev/null || echo "unknown")
CACHE_PERM=$(stat -c %a "$CORE_DIR/bootstrap/cache" 2>/dev/null || echo "unknown")
echo "  storage/: $STORAGE_PERM (should be 777)"
echo "  bootstrap/cache/: $CACHE_PERM (should be 777)"

echo ""
echo "Writability Check:"
check_writable "$CORE_DIR/storage" "Storage directory"
check_writable "$CORE_DIR/bootstrap/cache" "Cache directory"
if check_writable "$CORE_DIR/.env" ".env file (INFO ONLY)"; then
    echo -e "    ${YELLOW}⚠${NC} .env should NOT be world-writable (644 recommended)"
fi
echo ""

echo "=== 4. Configuration ==="
echo ""

# Check .env values
APP_KEY=$(grep "^APP_KEY=" "$CORE_DIR/.env" 2>/dev/null | cut -d= -f2)
if [ -z "$APP_KEY" ] || [ "$APP_KEY" = "base64:" ]; then
    echo -e "${RED}✗${NC} APP_KEY not set"
    ((ERRORS++))
else
    echo -e "${GREEN}✓${NC} APP_KEY configured"
fi

DB_CONNECTION=$(grep "^DB_CONNECTION=" "$CORE_DIR/.env" 2>/dev/null | cut -d= -f2)
echo "  DB_CONNECTION: $DB_CONNECTION"

DB_HOST=$(grep "^DB_HOST=" "$CORE_DIR/.env" 2>/dev/null | cut -d= -f2)
DB_DATABASE=$(grep "^DB_DATABASE=" "$CORE_DIR/.env" 2>/dev/null | cut -d= -f2)
DB_USERNAME=$(grep "^DB_USERNAME=" "$CORE_DIR/.env" 2>/dev/null | cut -d= -f2)

if [ -z "$DB_DATABASE" ]; then
    echo -e "${RED}✗${NC} Database not configured"
    ((ERRORS++))
else
    echo -e "${GREEN}✓${NC} Database configured: $DB_DATABASE"
fi

APP_ENV=$(grep "^APP_ENV=" "$CORE_DIR/.env" 2>/dev/null | cut -d= -f2)
echo "  APP_ENV: $APP_ENV"

APP_DEBUG=$(grep "^APP_DEBUG=" "$CORE_DIR/.env" 2>/dev/null | cut -d= -f2)
echo "  APP_DEBUG: $APP_DEBUG"
echo ""

echo "=== 5. Database Connection ==="
echo ""
cd "$CORE_DIR"
if php artisan tinker <<EOF 2>/dev/null
DB::connection()->getPdo();
die('✓ Database connection successful\n');
EOF
then
    echo -e "${GREEN}✓${NC} Database connection works"
else
    echo -e "${RED}✗${NC} Database connection failed"
    echo "   Check DB_HOST, DB_DATABASE, DB_USERNAME, DB_PASSWORD in .env"
    ((ERRORS++))
fi
cd "$PROJECT_ROOT"
echo ""

echo "=== 6. Laravel Installation ==="
echo ""
cd "$CORE_DIR"
if php -r "require 'vendor/autoload.php'; \Illuminate\Foundation\Application::VERSION;" > /dev/null 2>&1; then
    LARAVEL_VERSION=$(php -r "require 'vendor/autoload.php'; echo \Illuminate\Foundation\Application::VERSION;")
    echo -e "${GREEN}✓${NC} Laravel installed: $LARAVEL_VERSION"
else
    echo -e "${RED}✗${NC} Laravel not properly installed"
    ((ERRORS++))
fi
cd "$PROJECT_ROOT"
echo ""

echo "=== 7. Important Logs ==="
echo ""
if [ -f "$CORE_DIR/storage/logs/laravel.log" ]; then
    echo "Latest errors in laravel.log:"
    tail -n 5 "$CORE_DIR/storage/logs/laravel.log" | sed 's/^/  /'
else
    echo -e "${YELLOW}⚠${NC} No laravel.log yet (will be created on first request)"
fi

if [ -f "$PROJECT_ROOT/error_log" ]; then
    echo ""
    echo "Latest Apache errors (error_log):"
    tail -n 5 "$PROJECT_ROOT/error_log" | sed 's/^/  /'
fi
echo ""

echo "=========================================="
echo -e "SUMMARY"
echo "=========================================="
echo -e "Errors: ${RED}$ERRORS${NC}"
echo -e "Warnings: ${YELLOW}$WARNINGS${NC}"
echo ""

if [ $ERRORS -eq 0 ]; then
    echo -e "${GREEN}All critical checks passed!${NC}"
    echo ""
    echo "If you still see 500 error:"
    echo "1. Visit your site: https://yourdomain.com"
    echo "2. Check error logs:"
    echo "   tail -f $CORE_DIR/storage/logs/laravel.log"
    echo "3. Enable debug temporarily:"
    echo "   grep APP_DEBUG $CORE_DIR/.env"
else
    echo -e "${RED}Please fix the $ERRORS error(s) above${NC}"
    echo ""
    echo "Quick fixes:"
    if [ ! -d "$CORE_DIR/vendor" ]; then
        echo "  • Run: cd $CORE_DIR && composer install"
    fi
    if ! check_writable "$CORE_DIR/storage" 2>/dev/null | grep -q "writable"; then
        echo "  • Run: chmod -R 777 $CORE_DIR/storage/"
    fi
    if ! check_writable "$CORE_DIR/bootstrap/cache" 2>/dev/null | grep -q "writable"; then
        echo "  • Run: chmod -R 777 $CORE_DIR/bootstrap/cache/"
    fi
fi
echo ""
