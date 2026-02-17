# 🚀 AI Landing - cPanel Quick Fix (5 Minutes)

## **One-Line Auto-Fix** (requires SSH)
```bash
bash fix_cpanel.sh
```

---

## **If Auto-Fix Doesn't Work, Follow These Steps:**

### **Step 1: SSH into Your Server**
```bash
ssh username@yourdomain.com
# or via cPanel Terminal
cd ~/public_html  # (or wherever you cloned the repo)
```

---

### **Step 2: Install Dependencies** (Most Common Issue!)
```bash
cd core
composer install --no-dev
composer dump-autoload
cd ..
```

**If `composer` command not found:**
```bash
# Use full PHP path
/opt/cpanel/ea-php83/root/usr/bin/php /home/username/public_html/core/composer.phar install
```

---

### **Step 3: Create & Configure .env**
```bash
cp core/.env.example core/.env
nano core/.env  # Edit with your database details
```

**Minimum required edits in .env:**
```
DB_CONNECTION=mysql
DB_HOST=localhost
DB_DATABASE=your_database_name
DB_USERNAME=your_database_user
DB_PASSWORD=your_database_password
APP_KEY=  # Will be generated next
```

---

### **Step 4: Generate Application Key**
```bash
cd core
php artisan key:generate
```

Should output: `Application key set successfully.`

---

### **Step 5: Set Permissions** (Critical!)
```bash
cd /home/username/public_html

# Directories & files
find . -type d -exec chmod 755 {} \;
find . -type f -exec chmod 644 {} \;

# Writable directories (IMPORTANT)
chmod -R 777 core/storage/
chmod -R 777 core/bootstrap/cache/

# Secure .env
chmod 644 core/.env
```

---

### **Step 6: Create Database**

#### **Via cPanel:**
1. Go to **MySQL Databases**
2. Create database (e.g., `username_ailand`)
3. Create user with all privileges
4. Note the full names (includes cPanel prefix)

#### **Or via MySQL command:**
```bash
mysql -u root -p
CREATE DATABASE yourusername_ailand CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'youruser'@'localhost' IDENTIFIED BY 'password';
GRANT ALL PRIVILEGES ON yourusername_ailand.* TO 'youruser'@'localhost';
FLUSH PRIVILEGES;
EXIT;
```

---

### **Step 7: Run Database Migrations**
```bash
cd core
php artisan migrate
```

---

### **Step 8: Clear Caches**
```bash
cd core
php artisan optimize:clear
php artisan config:cache
php artisan route:cache
```

---

### **Step 9: Test the Installation**
```bash
# Visit in browser:
https://yourdomain.com
```

**Should see AI Landing homepage!**

---

## **Still Getting 500 Error?**

### **Check the actual error:**
```bash
tail -f core/storage/logs/laravel.log
```

### **Or run diagnostics:**
```bash
bash diagnose_cpanel.sh
```

---

## **Common Error Causes & Quick Fixes**

| Error | Cause | Fix |
|-------|-------|-----|
| "Class not found" | Dependencies missing | `cd core && composer install` |
| "No application key" | APP_KEY empty | `php artisan key:generate` |
| "Access denied" (database) | Wrong DB credentials | Edit `.env` DB_* values |
| "Permission denied" | Permissions wrong | `chmod 777 core/storage/` |
| "File not found" | htaccess broken | Verify `.htaccess` exists in root |

---

## **File Locations to Verify**

```
public_html/
├── index.php ........... (MUST exist)
├── .htaccess ........... (MUST exist)
├── core/
│   ├── .env ........... (you create this)
│   ├── composer.json ... (MUST exist)
│   ├── vendor/ ......... (created by composer install)
│   ├── bootstrap/cache/ (MUST be writable 777)
│   ├── storage/ ........ (MUST be writable 777)
│   └── artisan ......... (MUST exist)
└── assets/ ............. (CSS, JS, images)
```

---

## **Verify PHP Version & Extensions**

```bash
php -v
php -m | grep -i pdo_mysql
php -m | grep -i openssl
```

**All should return results!**

---

## **Need More Help?**

1. **Run full diagnostics**: `bash diagnose_cpanel.sh`
2. **Check error logs**: `tail -f core/storage/logs/laravel.log`
3. **Check Apache logs**: `tail -f error_log` (in your domain's folder)
4. **Enable debugging** (temporarily):
   - Edit `core/.env`: set `APP_DEBUG=true`
   - Visit site, check error
   - Set back to `APP_DEBUG=false`

---

## **Final Checklist**

- [ ] `composer install` completed successfully
- [ ] `.env` created with DB credentials
- [ ] `php artisan key:generate` ran successfully
- [ ] Permissions set: `chmod 777 core/storage` & `core/bootstrap/cache`
- [ ] Database created (MySQL)
- [ ] `php artisan migrate` completed
- [ ] Site visits `https://yourdomain.com` without 500 error

---

**🎉 You're done! Welcome to AI Landing deployment.**
