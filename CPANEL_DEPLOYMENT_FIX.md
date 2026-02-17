# cPanel Deployment Error 500 - Complete Fix Guide

## Step 1: Check & Fix Web Root Configuration

### Via cPanel File Manager

1. **Login to cPanel**
2. Go to **File Manager** → **Root Directory**
3. Look for your domain's folder (e.g., `public_html`)
4. The current structure is likely:
   ```
   public_html/
   ├── index.php (WRONG - should point to actual index.php)
   ├── core/
   ├── assets/
   ├── install/
   └── ... (rest of project)
   ```

### Option A: Use Existing Root (Recommended)

If Laravel files are directly in `public_html`, the `.htaccess` will work. Just ensure permissions are correct.

### Option B: Create Subdomain (Better Practice)

If your hosting allows, create a subdomain pointing to `public_html/subdomain`:

1. Go to **Addon Domains** or **Subdomains** in cPanel
2. Create subdomain pointing to a new folder
3. Push code to that folder

---

## Step 2: Install Composer Dependencies

This is the most common cause of 500 errors.

### Via cPanel Terminal (SSH)

```bash
# Login via SSH
ssh username@yourdomain.com

# Navigate to project
cd public_html  # or wherever you cloned the repo

# Install PHP dependencies
cd core
composer install
composer dump-autoload

# Return to root
cd ..
```

### If `composer` Command Not Found

1. Go to cPanel → **Software Collections** → **PHP Version Selector**
2. Ensure PHP 8.3+ is selected
3. SSH again and try `php -v` to verify
4. If still not working, use full path:
   ```bash
   /opt/cpanel/ea-php83/root/usr/bin/php /home/username/public_html/core/composer.phar install
   ```

---

## Step 3: Create & Configure .env File

### Via cPanel File Manager

1. **File Manager** → navigate to `core/` folder
2. Right-click → **Create New File** → name it `.env`
3. Edit it with: **Right-click** → **Edit**
4. Paste this content:

```dotenv
APP_NAME="AI Landing"
APP_ENV=production
APP_KEY=
APP_DEBUG=false
APP_URL=https://yourdomain.com

APP_TIMEZONE=UTC

DB_CONNECTION=mysql
DB_HOST=localhost
DB_PORT=3306
DB_DATABASE=cpanel_username_ailand
DB_USERNAME=cpanel_username_user
DB_PASSWORD=your_password_here

CACHE_STORE=file
SESSION_DRIVER=file
QUEUE_CONNECTION=sync

MAIL_MAILER=sendmail
MAIL_HOST=localhost
MAIL_FROM_ADDRESS=noreply@yourdomain.com
MAIL_FROM_NAME="AI Landing"

# Add these if using payment gateways
STRIPE_KEY=
STRIPE_SECRET=
OPENAI_API_KEY=your_key_here
GEMINI_API_KEY=your_key_here

# Add more as needed per .env.example
```

**Note**: Replace placeholders with actual values.

---

## Step 4: Generate Application Key

### Via SSH Terminal

```bash
cd /home/username/public_html/core
php artisan key:generate
```

**Expected output**: `Application key set successfully.`

If this fails, manually add to `.env`:
```bash
APP_KEY=base64:... (long random string)
```

---

## Step 5: Set Correct File Permissions

### Via cPanel Terminal (SSH)

```bash
cd /home/username/public_html

# Set directory permissions to 755 (read+execute for www-data)
find . -type d -exec chmod 755 {} \;

# Set file permissions to 644 (read-only for www-data)
find . -type f -exec chmod 644 {} \;

# Writable directories (must be 777):
chmod -R 777 core/storage/
chmod -R 777 core/bootstrap/cache/

# Secure .env file (644 = read-only)
chmod 644 core/.env

# Make artisan executable
chmod +x core/artisan
```

### Alternative: Via cPanel File Manager

1. Right-click file/folder → **Change Permissions**
2. Set as follows:
   - Directories: `755`
   - Files: `644`
   - `core/storage/`: `777`
   - `core/bootstrap/cache/`: `777`
   - `core/.env`: `644`

---

## Step 6: Create Database

### Via cPanel

1. Go to **MySQL Databases**
2. Create new database (note the full name with prefix)
3. Create new MySQL user with all privileges
4. Note credentials: `DB_DATABASE`, `DB_USERNAME`, `DB_PASSWORD`

Update these in `.env`.

### Via MySQL Command Line

```bash
mysql -u root -p
CREATE DATABASE cpanel_username_ailand CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'cpanel_username_user'@'localhost' IDENTIFIED BY 'secure_password';
GRANT ALL PRIVILEGES ON cpanel_username_ailand.* TO 'cpanel_username_user'@'localhost';
FLUSH PRIVILEGES;
EXIT;
```

---

## Step 7: Run Database Migrations

### Via SSH

```bash
cd /home/username/public_html/core

# Create tables
php artisan migrate

# Seed initial data (optional)
php artisan db:seed
```

**If migrations fail**, check:
- Database credentials are correct in `.env`
- Database exists and is empty
- Check logs: `tail -f storage/logs/laravel.log`

---

## Step 8: Fix File Ownership (If Needed)

### Via SSH (if you have sudo)

```bash
# Find the web server user (usually 'nobody' or 'www-data' in cPanel)
ps aux | grep apache

# Change ownership to web server user
sudo chown -R nobody:nobody /home/username/public_html
# or
sudo chown -R www-data:www-data /home/username/public_html
```

---

## Step 9: Check & Fix .htaccess

Ensure `/public_html/.htaccess` exists with this content:

```apache
<IfModule mod_rewrite.c>
    <IfModule mod_negotiation.c>
        Options -MultiViews -Indexes
    </IfModule>

    RewriteEngine On

    # Handle Authorization Header
    RewriteCond %{HTTP:Authorization} .
    RewriteRule .* - [E=HTTP_AUTHORIZATION:%{HTTP:Authorization}]

    # Redirect Trailing Slashes If Not A Folder...
    RewriteCond %{REQUEST_FILENAME} !-d
    RewriteCond %{REQUEST_URI} (.+)/$
    RewriteRule ^ %1 [L,R=301]

    # Send Requests To Front Controller...
    RewriteCond %{REQUEST_FILENAME} !-d
    RewriteCond %{REQUEST_FILENAME} !-f
    RewriteRule ^ index.php [L]

    <Files .env>
        Order allow,deny
        Deny from all
    </Files>
</IfModule>
```

---

## Step 10: Enable PHP Extensions

### Via cPanel

1. Go to **Select PHP Version**
2. Switch to **PHP 8.3** (or 8.4)
3. Click **Extensions**
4. Ensure these are enabled:
   - `pdo_mysql` or `mysqli`
   - `openssl`
   - `mbstring`
   - `tokenizer`
   - `xml`
   - `ctype`
   - `json`
   - `fileinfo`
   - `gd` (for images)

---

## Step 11: Check Error Logs

### View Actual Error

1. **cPanel** → **Error Log**
2. Look for recent PHP errors
3. If not detailed, enable debug mode temporarily:

Edit `core/.env`:
```dotenv
APP_DEBUG=true
```

Then visit your site and check logs again.

**Important**: Set `APP_DEBUG=false` when done!

---

## Step 12: Clear Caches

### Via SSH

```bash
cd /home/username/public_html/core

# Clear all caches
php artisan optimize:clear
php artisan cache:clear
php artisan config:clear
php artisan view:clear
php artisan route:clear

# Rebuild
php artisan config:cache
php artisan route:cache
php artisan view:cache
```

---

## Step 13: Build Frontend Assets

### Via SSH

```bash
cd /home/username/public_html

npm install
npm run build
```

If npm not available, skip for now (assets can load from CDN or pre-built).

---

## Step 14: Verify Installation

Visit: `https://yourdomain.com`

You should see the **AI Landing home page**.

If you still see error 500:

### Debug Steps

1. **Check Laravel logs**:
   ```bash
   tail -f core/storage/logs/laravel.log
   ```

2. **Check Apache error logs**:
   ```bash
   tail -f /home/username/public_html/error_log
   ```

3. **Test PHP**:
   Create `test.php`:
   ```php
   <?php
   echo "PHP Works";
   phpinfo();
   ?>
   ```
   Visit `https://yourdomain.com/test.php`

4. **Test database connection**:
   ```bash
   cd core
   php artisan tinker
   > DB::connection()->getPdo()
   # Should return connection object, not error
   ```

---

## Common Error Messages & Fixes

### "Class 'Illuminate\...' not found"
- Cause: Composer dependencies not installed
- Fix: `cd core && composer install && composer dump-autoload`

### "No application key set"
- Cause: `.env` missing or APP_KEY empty
- Fix: `php artisan key:generate`

### "SQLSTATE[HY000] [1045] Access denied"
- Cause: Database credentials wrong
- Fix: Verify DB_HOST, DB_USERNAME, DB_PASSWORD in `.env`

### "File not found" for assets
- Cause: htaccess misconfigured
- Fix: Verify `.htaccess` exists in root and has correct rewrite rules

### "Call to undefined function..."
- Cause: Missing PHP extension
- Fix: Enable extension in cPanel → Select PHP Version → Extensions

### "Permission denied"
- Cause: File permissions too restrictive
- Fix: `chmod 755 core/storage && chmod 644 core/storage/logs/*`

---

## Final Checklist

- [ ] Cloned repo to `public_html`
- [ ] Installed Composer: `cd core && composer install`
- [ ] Created `.env` file with correct database credentials
- [ ] Generated app key: `php artisan key:generate`
- [ ] Set permissions: `chmod 755 core/storage`, `chmod 777 core/bootstrap/cache`
- [ ] Created MySQL database
- [ ] Ran migrations: `php artisan migrate`
- [ ] Verified `.htaccess` exists and is correct
- [ ] PHP 8.3+ selected with required extensions
- [ ] Cleared caches: `php artisan optimize:clear`
- [ ] Built assets: `npm run build` (optional)
- [ ] Tested site: visit `https://yourdomain.com`

---

## Support

If you still get errors:

1. Share the exact error from `core/storage/logs/laravel.log`
2. Run: `php artisan about` and note PHP/Laravel versions
3. Check: `php -m` to list enabled extensions

---

**Note**: This is a production setup guide. Always keep `APP_DEBUG=false` and `APP_ENV=production` in production.
