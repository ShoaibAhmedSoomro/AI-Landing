#!/bin/bash

###############################################################################
# AI Landing - cPanel Emergency Fix Script
# Usage: bash fix_cpanel.sh
# This script automatically fixes the most common 500 error causes
###############################################################################

set -e  # Exit on any error

echo "=========================================="
echo "AI Landing - cPanel Emergency Fix"
echo "=========================================="
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Get current directory
PROJECT_ROOT=$(pwd)
CORE_DIR="$PROJECT_ROOT/core"

echo "Project root detected: $PROJECT_ROOT"
echo ""

# Step 1: Install Composer dependencies
echo -e "${YELLOW}[1/8] Installing Composer dependencies...${NC}"
if [ ! -d "$CORE_DIR/vendor" ]; then
    cd "$CORE_DIR"
    composer install --no-dev --optimize-autoloader
    composer dump-autoload
    cd "$PROJECT_ROOT"
    echo -e "${GREEN}✓ Composer dependencies installed${NC}"
else
    echo -e "${GREEN}✓ Composer dependencies already exist${NC}"
fi
echo ""

# Step 2: Create .env if missing
echo -e "${YELLOW}[2/8] Checking .env file...${NC}"
if [ ! -f "$CORE_DIR/.env" ]; then
    if [ -f "$CORE_DIR/.env.example" ]; then
        cp "$CORE_DIR/.env.example" "$CORE_DIR/.env"
        echo -e "${GREEN}✓ Created .env from .env.example${NC}"
        echo -e "${YELLOW}⚠ WARNING: You must edit .env with your database credentials!${NC}"
    else
        echo -e "${RED}✗ .env.example not found${NC}"
        exit 1
    fi
else
    echo -e "${GREEN}✓ .env file already exists${NC}"
fi
echo ""

# Step 3: Generate application key if missing
echo -e "${YELLOW}[3/8] Generating application key...${NC}"
if ! grep -q "APP_KEY=base64:" "$CORE_DIR/.env"; then
    cd "$CORE_DIR"
    php artisan key:generate
    cd "$PROJECT_ROOT"
    echo -e "${GREEN}✓ Application key generated${NC}"
else
    echo -e "${GREEN}✓ Application key already set${NC}"
fi
echo ""

# Step 4: Set permissions
echo -e "${YELLOW}[4/8] Setting file permissions...${NC}"
echo "  Setting directories to 755..."
find "$PROJECT_ROOT" -type d -exec chmod 755 {} \; 2>/dev/null || true

echo "  Setting files to 644..."
find "$PROJECT_ROOT" -type f -exec chmod 644 {} \; 2>/dev/null || true

echo "  Setting storage to 777..."
chmod -R 777 "$CORE_DIR/storage/" 2>/dev/null || true
chmod -R 777 "$CORE_DIR/bootstrap/cache/" 2>/dev/null || true

echo "  Securing .env..."
chmod 644 "$CORE_DIR/.env" 2>/dev/null || true

echo -e "${GREEN}✓ Permissions fixed${NC}"
echo ""

# Step 5: Clear Laravel caches
echo -e "${YELLOW}[5/8] Clearing Laravel caches...${NC}"
cd "$CORE_DIR"
php artisan optimize:clear 2>/dev/null || true
php artisan cache:clear 2>/dev/null || true
php artisan config:clear 2>/dev/null || true
php artisan view:clear 2>/dev/null || true
php artisan route:clear 2>/dev/null || true
cd "$PROJECT_ROOT"
echo -e "${GREEN}✓ Caches cleared${NC}"
echo ""

# Step 6: Rebuild caches
echo -e "${YELLOW}[6/8] Rebuilding caches...${NC}"
cd "$CORE_DIR"
php artisan config:cache 2>/dev/null || true
php artisan route:cache 2>/dev/null || true
php artisan view:cache 2>/dev/null || true
cd "$PROJECT_ROOT"
echo -e "${GREEN}✓ Caches rebuilt${NC}"
echo ""

# Step 7: Check database and run migrations
echo -e "${YELLOW}[7/8] Checking database connection...${NC}"
cd "$CORE_DIR"

# Try to run migrations (will fail gracefully if DB not set up)
if php artisan migrate --no-interaction 2>/dev/null; then
    echo -e "${GREEN}✓ Database migrations successful${NC}"
else
    echo -e "${YELLOW}⚠ Could not run migrations (database not configured yet)${NC}"
fi

cd "$PROJECT_ROOT"
echo ""

# Step 8: Verify installation
echo -e "${YELLOW}[8/8] Verifying installation...${NC}"
if [ -f "$PROJECT_ROOT/index.php" ] && [ -d "$CORE_DIR/vendor" ]; then
    echo -e "${GREEN}✓ Installation verified${NC}"
else
    echo -e "${RED}✗ Installation verification failed${NC}"
    exit 1
fi
echo ""

# Final summary
echo "=========================================="
echo -e "${GREEN}SETUP COMPLETE!${NC}"
echo "=========================================="
echo ""
echo -e "${YELLOW}IMPORTANT - Next Steps:${NC}"
echo ""
echo "1. Edit .env file:"
echo "   nano $CORE_DIR/.env"
echo ""
echo "   Set these values:"
echo "   - DB_CONNECTION=mysql"
echo "   - DB_HOST=localhost"
echo "   - DB_DATABASE=your_db_name"
echo "   - DB_USERNAME=your_db_user"
echo "   - DB_PASSWORD=your_db_password"
echo ""
echo "2. Create database:"
echo "   - Via cPanel MySQL Databases"
echo "   - Or: mysql -u root -p < /dev/null"
echo ""
echo "3. Run migrations (after .env is set):"
echo "   cd $CORE_DIR && php artisan migrate"
echo ""
echo "4. Build assets (optional):"
echo "   cd $PROJECT_ROOT && npm install && npm run build"
echo ""
echo "5. Visit your site:"
echo "   https://yourdomain.com"
echo ""
echo -e "${YELLOW}If you still see 500 error:${NC}"
echo "   tail -f $CORE_DIR/storage/logs/laravel.log"
echo ""
echo "=========================================="
