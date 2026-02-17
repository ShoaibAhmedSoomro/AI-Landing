# AI Landing – Comprehensive Technical Documentation

> **AI Landing** is a Laravel 11-based SaaS platform enabling users to generate, manage, and subscribe to AI-powered websites through multiple payment gateways, with full admin management, multi-language support, role-based access control, and extensibility through a dynamic plugin system.

---

## 📋 Quick Links

- [Project Overview](#-project-overview)
- [Architecture](#-architecture--system-design)
- [Core Features](#-core-features)
- [Data Models](#-data-models--database-schema)
- [Key User Flows](#-key-user-flows)
- [Tech Stack](#-tech-stack--dependencies)
- [Local Setup](#-local-setup)
- [Configuration Guide](#-configuration-guide)
- [Development & Testing](#-development--testing)
- [Build & Deployment](#-build--deployment)
- [Architectural Issues & Recommendations](#-architectural-issues--recommendations)
- [Troubleshooting](#-troubleshooting)
- [Contributing](#-contributing)

---

## 🎯 Project Overview

### Purpose

AI Landing is a **subscription-based SaaS platform** that automates website generation using AI engines (OpenAI GPT or Google Gemini). Key use cases include:

- **End Users**: Subscribe to plans, generate custom websites via AI, manage pages, and make payments.
- **Admins**: Manage users, plans, support tickets, payment gateways, system extensions, and monitor analytics.
- **Integrators**: Extend functionality via customizable forms, plugins (Extensions), and multiple payment gateway support.

### System Identity

```
System Name: webai
Version: 1.1
Build Version: 5.1.19
```

---

## 🏗 Architecture & System Design

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                     Frontend & Assets                            │
│  (Blade Views, Vue/AJAX, CSS, JS, Images)                      │
└─────────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────────┐
│                    HTTP Request Router                           │
│  (Laravel Routing: web, api, admin, user, ipn)                 │
└─────────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────────┐
│                  Middleware Stack                                │
│  (Auth, CheckStatus, Maintenance, CORS, Sessions)              │
└─────────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────────┐
│              Controllers & Request Handling                      │
│  (SiteController, PaymentController, AdminController, etc.)    │
└─────────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────────┐
│         Services & Business Logic Layer                          │
│  (Traits: SupportTicketManager, UserNotify, ApiQuery)          │
│  (Lib: FormProcessor, Captcha, FileManager, SocialLogin)       │
└─────────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────────┐
│            Eloquent ORM & Data Models                            │
│  (User, Plan, Subscription, Deposit, Gateway, Extension, etc.) │
└─────────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────────┐
│                  Database (MySQL/SQLite)                         │
│  (Relational data storage, caching via Laravel Cache)          │
└─────────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────────┐
│           External Services & APIs                               │
│  (Payment Gateways, Mail, SMS, AI Engines, Firebase, etc.)     │
└─────────────────────────────────────────────────────────────────┘
```

### Module Responsibilities

| Module | Responsibility | Key Files |
|--------|---|---|
| **Routing** | Map HTTP requests to controllers | `routes/*.php` |
| **Controllers** | Handle requests, orchestrate logic | `app/Http/Controllers/*` |
| **Models** | Represent database tables, define relationships | `app/Models/*` |
| **Traits** | Encapsulate reusable business logic | `app/Traits/*` |
| **Libraries** | Utility & glue code (forms, captcha, file mgmt) | `app/Lib/*` |
| **Middleware** | Guard routes, enforce auth/status checks | `app/Http/Middleware/*` |
| **Views** | Render HTML responses (Blade templates) | `resources/views/` |
| **Assets** | CSS, JS, fonts, images for frontend | `assets/` |
| **Config** | Environment-driven settings | `config/*.php` |
| **Notifications** | Email, SMS, push notifications | `app/Notify/*` |

---

## ⚡ Core Features

### 1. **User Management**
- Registration with email/mobile verification
- Social login (OAuth via Laravel Socialite)
- Profile management, password reset
- Two-factor authentication (2FA) via Google Authenticator
- Login tracking (IP, browser, OS, country)
- KYC verification workflow

### 2. **Subscription & Billing**
- Multiple plans (monthly, yearly)
- Subscription lifecycle management (active, expired, renewal)
- Payment deposits via 35+ gateways (Stripe, PayPal, Razorpay, Mollie, BTC Pay, etc.)
- Coupon/discount system
- Automatic plan expiration and user downgrade
- Wallet balance system

### 3. **AI-Powered Website Generation**
- Users request website generation (stored in `generate_websites` table)
- Background cron job processes queue via OpenAI or Gemini APIs
- Generated pages stored in `website_information` table
- Automatic screenshot generation via APIFlash
- Website status tracking: pending → generated → failed

### 4. **Admin Dashboard**
- Real-time analytics: user stats, deposit/withdraw reports, plan subscriptions
- User management: list, ban, unban, verify
- Plan management: CRUD operations
- Support ticket management: view, reply, close
- Payment gateway configuration
- System extensions management
- Notification logs and custom notification templates
- Report bug submission

### 5. **Support Ticketing System**
- Create, view, reply, close tickets
- File attachments on messages
- User-facing and admin interfaces
- Notification triggers on ticket events

### 6. **Payment Gateways**
- **Automatic (IPN-based)**: Stripe, PayPal, Razorpay, Mollie, etc.
- **Manual Approval**: Bank transfer, manual payment methods
- **Cryptocurrency**: Bitcoin (via BTC Pay), crypto wallets
- Deposit status tracking: initiated → pending → success/rejected
- Currency conversion support per gateway

### 7. **Extensibility**
- Dynamic **Extensions** system: add custom scripts, shortcodes, and widgets
- **Form Builder**: create custom forms with validation (contact, registration extensions)
- **Page Builder**: customizable blocks and sections in frontend templates
- Enabled/disabled extensions toggle

### 8. **Multi-Language Support**
- Language model stores translations
- Active language via session or config
- Helper function `__()` for translating strings
- Admin translation management

### 9. **Notifications**
- **Channels**: Email, SMS, Push notifications
- **Templates**: Configurable templates with shortcodes
- Notification logs track all sent notifications
- Dynamic shortcode replacement (e.g., `{{username}}`, `{{balance}}`)

### 10. **Frontend Page Management**
- Dynamic pages tied to active template
- SEO metadata (title, description, keywords, image)
- Section-based composition (hero, features, testimonials, etc.)
- Template-aware rendering via `activeTemplate()` helper

---

## 💾 Data Models & Database Schema

### Primary Models & Relationships

#### **User Model** (`App\Models\User`)
```
Relationships:
├─ subscriptions() → hasMany(Subscription)
├─ deposits() → hasMany(Deposit)
├─ loginLogs() → hasMany(UserLogin)
├─ tickets() → hasMany(SupportTicket)
├─ generateWebsites() → hasMany(GenerateWebsite)
└─ plan() → belongsTo(Plan)

Key Fields:
├─ email, phone, password
├─ status (active/banned)
├─ ev, sv, tv (email/mobile/2FA verified flags)
├─ kyc_data (object, KYC info)
├─ plan_id, expired_date, website_limit
├─ balance (wallet balance)
└─ preferences (notification settings, etc.)
```

#### **Plan Model** (`App\Models\Plan`)
```
Relationships:
└─ subscriptions() → hasMany(Subscription)

Key Fields:
├─ name, description
├─ price, interval (monthly/yearly)
├─ features (JSON: page limit, section limit, website limit)
├─ status (enable/disable)
└─ created_at, updated_at
```

#### **Subscription Model** (`App\Models\Subscription`)
```
Relationships:
├─ user() → belongsTo(User)
├─ plan() → belongsTo(Plan)
└─ deposit() → hasOne(Deposit)

Key Fields:
├─ user_id, plan_id
├─ price, discount_amount
├─ status (PAYMENT_SUCCESS or PAYMENT_NO)
├─ renew_at, expire_at
└─ created_at, updated_at
```

#### **Deposit Model** (`App\Models\Deposit`)
```
Relationships:
├─ user() → belongsTo(User)
├─ gateway() → belongsTo(Gateway, 'method_code', 'code')
└─ subscription() → has one related subscription via subscription_id

Key Fields:
├─ user_id, method_code (gateway code)
├─ method_currency, amount, charge
├─ detail (JSON: extra payment data)
├─ status (PAYMENT_INITIATE, PAYMENT_PENDING, PAYMENT_SUCCESS, PAYMENT_REJECT)
├─ trx (transaction ID)
└─ created_at, updated_at
```

#### **Gateway Model** (`App\Models\Gateway`)
```
Relationships:
├─ currencies() → hasMany(GatewayCurrency)
├─ form() → belongsTo(Form)
└─ singleCurrency() → hasOne(GatewayCurrency)

Key Fields:
├─ code (unique identifier)
├─ title, name
├─ gateway_parameters (JSON: API credentials)
├─ input_form (JSON: form configuration)
├─ supported_currencies (JSON: array of currency codes)
├─ crypto (1 = crypto, 0 = fiat)
└─ status (enable/disable)
```

#### **GenerateWebsite Model** (`App\Models\GenerateWebsite`)
```
Relationships:
├─ user() → belongsTo(User)
├─ websiteInformation() → hasMany(WebsiteInformation)
└─ websiteType() → belongsTo(WebsiteType)

Key Fields:
├─ user_id, website_type_id
├─ folder_name, status (PENDING, GENERATED, FAILED)
├─ total_page, page_remain
├─ complete_percentage
└─ created_at, updated_at
```

#### **Extension Model** (`App\Models\Extension`)
```
Relationships: None (self-contained)

Key Fields:
├─ act (action/identifier)
├─ title, description
├─ status (enable/disable)
├─ script (executable JavaScript/HTML)
├─ shortcode (JSON: {key: {value, title}})
└─ created_at, updated_at
```

#### **SupportTicket Model** (`App\Models\SupportTicket`)
```
Relationships:
├─ user() → belongsTo(User)
├─ admin() → belongsTo(Admin)
├─ messages() → hasMany(SupportMessage)
└─ attachments() → hasMany(SupportAttachment)

Key Fields:
├─ user_id, admin_id
├─ ticket_no (unique number)
├─ subject, status (OPEN, ANSWER, REPLY, CLOSE)
├─ priority (LOW, MEDIUM, HIGH)
└─ created_at, updated_at
```

#### **GeneralSetting Model** (`App\Models\GeneralSetting`)
```
Key Fields (cached, single row):
├─ site_name, base_color, timezone
├─ currency_symbol, currency_text, currency_format
├─ mail_config, sms_config (JSON: provider credentials)
├─ global_shortcodes (JSON: app-wide variables)
├─ socialite_credentials (OAuth app keys)
├─ firebase_config (Firebase SDK config)
├─ active_template, language_id
├─ openai_api_key, gemini_api_key
├─ default_engine (OpenAI or Gemini)
└─ last_cron (tracking cron execution)
```

---

## 🔄 Key User Flows

### **Flow 1: User Registration & Email Verification**

```
POST /register
  ↓
[User Validation] (email, password, captcha)
  ↓
Create User record (status=0, ev=0, sv=0, tv=0)
  ↓
Generate verification code (email)
  ↓
[Send Email via Notify system]
  ↓
Redirect: POST /verify-email (code submitted)
  ↓
Verify code + mark ev=1 (email verified)
  ↓
If no mobile/2FA required → login
Else → prompt mobile/2FA verification
```

### **Flow 2: Plan Selection & Subscription Payment**

```
GET /user/pricing
  ↓
Display available Plans
  ↓
POST /user/subscribe (plan_id)
  ↓
[Check user status, validate plan]
  ↓
Create Subscription record (status=NO)
  ↓
Store subscription_id in session
  ↓
GET /user/payment/deposit
  ↓
Display Payment Methods (Gateways)
  ↓
POST /user/payment/deposit-insert
  ↓
[Validate amount, coupon, gateway]
  ↓
Create Deposit (status=PAYMENT_INITIATE)
  ↓
Route to Payment Gateway Controller:
  ├─ /ipn/stripe → StripeProcessController
  ├─ /ipn/paypal → PaypalProcessController
  ├─ /ipn/razorpay → RazorpayProcessController
  └─ (35+ gateways supported)
  ↓
Gateway Redirect: user pays on provider site
  ↓
IPN Callback: POST /ipn/{gateway}
  ↓
[Verify signature, update Deposit status=SUCCESS]
  ↓
Update Subscription status=PAYMENT_SUCCESS
  ↓
Update User (plan_id, expired_date, limits)
  ↓
Send Notification: 'SUBSCRIPTION_ACTIVATED'
  ↓
Redirect: success page
```

### **Flow 3: Website Generation (Background Cron)**

```
User requests website generation
  ↓
Create GenerateWebsite record (status=PENDING)
  ↓
Create WebsiteInformation (status=WEBSITE_PENDING)
  ↓
[Background Cron Job Runs]
  ↓
GET /cron (callable from external cronjob)
  ↓
Fetch pending GenerateWebsite records (limit 3)
  ↓
Loop each website:
  ├─ Fetch AI engine config (OpenAI or Gemini)
  ├─ Call AI API: prompt for website HTML
  ├─ Extract files from response (index.html, style.css, etc.)
  ├─ Write files to disk: `/websites/{folder_name}/`
  ├─ Generate screenshot via APIFlash API
  ├─ Update WebsiteInformation status=WEBSITE_GENERATED
  ├─ Decrement page_remain counter
  ├─ If complete (page_remain=0):
  │   └─ Update GenerateWebsite status=WEBSITE_GENERATED
  │   └─ Send Notification: 'WEBSITE_GENERATED'
  └─ On AI error: update status=WEBSITE_FAILED
```

### **Flow 4: Support Ticket Creation & Response**

```
GET /user/ticket/new (or API endpoint)
  ↓
Display form (subject, priority, message, attachments)
  ↓
POST /user/ticket/create
  ↓
[Validate subject, priority, attachments (file types)]
  ↓
Create SupportTicket (status=TICKET_OPEN)
  ↓
Create SupportMessage (initial message)
  ↓
Upload & attach files → SupportAttachment
  ↓
Send Notification to Admin: 'SUPPORT_TICKET_CREATE'
  ↓
Redirect: to ticket view
  ↓
[Admin views ticket: /admin/support/tickets]
  ↓
Admin replies: POST /admin/support/reply/{id}
  ↓
Update ticket status → TICKET_ANSWER
  ↓
Create SupportMessage (admin reply)
  ↓
Send Notification to User: 'SUPPORT_TICKET_REPLY'
  ↓
User sees notification & views reply
  ↓
User can reply again or close ticket
  ↓
When closed: status=TICKET_CLOSE
```

### **Flow 5: Admin User Management & Analytics**

```
Admin Login: /admin → POST /admin (OTP/password)
  ↓
Redirect: /admin/dashboard
  ↓
Middleware [admin] validates admin role
  ↓
Load dashboard metrics:
  ├─ User stats (total, verified, unverified)
  ├─ Deposit stats (amount, pending, rejected)
  ├─ Plan subscription breakdown
  ├─ Login history (browser, OS, country)
  └─ System health (last cron, error logs)
  ↓
Charts rendered via JavaScript (Chart.js, etc.)
  ↓
Admin can drill-down:
  ├─ /admin/users → list, search, ban/unban
  ├─ /admin/plan → CRUD plans
  ├─ /admin/support/tickets → manage tickets
  ├─ /admin/gateway → configure payment gateways
  ├─ /admin/extension → enable/disable plugins
  └─ /admin/notification-template → edit email/SMS templates
  ↓
Admin updates settings: POST /admin/settings/update
  ↓
Update GeneralSetting model
  ↓
Cache invalidated via observer
  ↓
Changes reflected app-wide
```

---

## 🛠 Tech Stack & Dependencies

### **Core Framework**
- **Laravel 11** (Full-stack framework, Eloquent ORM, Blade templating)
- **PHP 8.3+** (Typed properties, match expressions, named arguments)

### **Frontend Technologies**
- **Vite** (module bundler, hot reload)
- **Blade** (Laravel's template engine)
- **HTML/CSS/JavaScript** (vanilla + third-party libraries)
- **jQuery, Bootstrap** (UI framework)
- **Chart.js** (analytics charts)
- **jQuery plugins**: Select2, DateRangePicker, TinyMCE, SortableJS

### **Payment Gateway SDKs** (36+ integrations)
```
Fiat: Stripe, PayPal, Razorpay, Mollie, Paytm, Payeer, Paystack, 
      Instamojo, 2Checkout, Authorize.Net, NMI, SslCommerz, Aamarpay,
      BKash, MercadoPago, Flutterwave, Checkout.com, Cashmaal

Crypto: BTC Pay Server, CoinGate, Coinbase Commerce, Blockchain.com,
        CoinPayments, NowPayments, Binance Pay
```

### **Notification Services**
- **Mailjet** (Email)
- **Twilio** (SMS)
- **Vonage/Nexmo** (SMS alternative)
- **MessageBird** (SMS)
- **SendGrid** (Email)
- **Firebase** (Push notifications)
- **PHPMailer** (SMTP fallback)

### **AI Engines**
- **OpenAI** (GPT models for website generation)
- **Google Gemini** (Alternative AI engine)

### **Utility Packages**
- **Guzzle HTTP** (HTTP client for external APIs)
- **Intervention Image** (Image manipulation)
- **HTMLPurifier** (XSS prevention, HTML sanitization)
- **Spatie Browsershot/Puppeteer** (Screenshot generation)
- **Laravel Sanctum** (API token authentication)
- **Laravel Socialite** (OAuth: Google, Facebook, GitHub, etc.)

### **Database Drivers**
- **MySQL/MariaDB** (default production)
- **PostgreSQL** (supported)
- **SQLite** (development/testing)

### **Front-End Build Dependencies**
- **Axios** (HTTP client for AJAX)
- **Puppeteer** (headless browser scripting)

---

## 🚀 Local Setup

### **Prerequisites**
- **PHP 8.3+** with extensions: `openssl, pdo_mysql, mbstring, tokenizer, xml, ctype, json, fileinfo`
- **MySQL 8.0+** or **SQLite**
- **Node.js 18+** & npm
- **Composer 2.0+**

### **Step-by-Step Installation**

#### 1. **Clone Repository**
```bash
git clone <repository-url> ai-landing
cd ai-landing
```

#### 2. **Install PHP Dependencies**
```bash
cd core
composer install
```

#### 3. **Install Node Dependencies**
```bash
npm install
```

#### 4. **Configure Environment**
```bash
cp .env.example .env
```
Edit `.env` with your settings (see [Configuration Guide](#-configuration-guide)).

#### 5. **Generate Application Key**
```bash
php artisan key:generate
```

#### 6. **Create Database**
```bash
# For MySQL
mysql -u root -p -e "CREATE DATABASE ai_landing CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"

# For SQLite (auto-created)
touch database/database.sqlite
```

#### 7. **Run Migrations**
```bash
php artisan migrate
```

#### 8. **Seed Initial Data** (optional, creates admin user, plans, etc.)
```bash
php artisan db:seed
```

#### 9. **Build Assets**
```bash
npm run dev    # Development with hot reload
# OR
npm run build  # Production build
```

#### 10. **Start Development Server**
```bash
php artisan serve
```
Visit `http://127.0.0.1:8000`

#### 11. **Access Admin Panel**
- URL: `http://127.0.0.1:8000/admin`
- Credentials: check seeder or `.env` for default admin

---

## ⚙ Configuration Guide

### **Essential Environment Variables**

#### **Application**
```dotenv
APP_NAME=AI Landing
APP_ENV=local          # local, staging, production
APP_DEBUG=true         # false in production
APP_URL=http://localhost:8000
APP_TIMEZONE=UTC
```

#### **Database**
```dotenv
DB_CONNECTION=mysql    # mysql, sqlite, pgsql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=ai_landing
DB_USERNAME=root
DB_PASSWORD=secret
```

#### **Mail Configuration**
```dotenv
MAIL_MAILER=smtp
MAIL_HOST=smtp.mailtrap.io
MAIL_PORT=2525
MAIL_USERNAME=your_mailtrap_user
MAIL_PASSWORD=your_mailtrap_password
MAIL_FROM_ADDRESS=noreply@ailand.local
MAIL_FROM_NAME="AI Landing"
```

#### **Session & Cache**
```dotenv
SESSION_DRIVER=database      # or cookie, redis
CACHE_STORE=database         # or redis, file
```

#### **Payment Gateways** (exemplar, see `.env.example`)
```dotenv
STRIPE_KEY=pk_test_...
STRIPE_SECRET=sk_test_...
PAYPAL_CLIENT_ID=...
PAYPAL_CLIENT_SECRET=...
RAZORPAY_KEY_ID=...
RAZORPAY_KEY_SECRET=...
MOLLIE_KEY=...
# ... 30+ more gateway keys
```

#### **AI Engines**
```dotenv
OPENAI_API_KEY=sk-...         # for website generation
GEMINI_API_KEY=...            # alternative AI engine
DEFAULT_ENGINE=1              # 1=Gemini, 2=OpenAI
```

#### **Notifications**
```dotenv
TWILIO_ACCOUNT_SID=...
TWILIO_AUTH_TOKEN=...
TWILIO_FROM_NUMBER=+1234567890
FIREBASE_API_KEY=...          # for push notifications
```

#### **Social Login (OAuth)**
```dotenv
GOOGLE_CLIENT_ID=...
GOOGLE_CLIENT_SECRET=...
GITHUB_CLIENT_ID=...
GITHUB_CLIENT_SECRET=...
FACEBOOK_CLIENT_ID=...
FACEBOOK_CLIENT_SECRET=...
```

#### **Purchase Code Verification** (if required)
```dotenv
PURCHASECODE=your_codecanyon_purchase_code
```

### **Configuration Files Location**
All config files in `core/config/`:
- `app.php` – Application settings, providers
- `database.php` – Database connections
- `mail.php` – Mail provider, SMTP settings
- `services.php` – Third-party service credentials
- `queue.php` – Job queue driver
- `cache.php` – Cache store settings
- `session.php` – Session configuration
- `logging.php` – Logging channels
- `auth.php` – Authentication guards, providers
- `filesystems.php` – Disk configurations

Store **sensitive keys** in `.env`, never in config files. Use `env('KEY_NAME')` to access.

---

## 🧪 Development & Testing

### **Running Tests**
```bash
# All tests
php artisan test

# Specific test file
php artisan test tests/Feature/UserRegistrationTest.php

# With coverage
php artisan test --coverage
```

**Test Configuration**: `core/phpunit.xml`
- Uses SQLite in-memory database (`:memory:`)
- Test-specific env variables (MAIL_MAILER=array, QUEUE_CONNECTION=sync)
- Code coverage for `app/` directory

### **Debugging**

#### **Enable Debug Mode**
```bash
# In .env
APP_DEBUG=true
```
Stack traces and detailed errors shown on exceptions.

#### **Laravel Debugbar**
```php
// Built-in (if included in composer.json)
// Displays in bottom bar: queries, routes, events, logs
```

#### **Log Files**
```bash
tail -f core/storage/logs/laravel.log
```

#### **Using dd() or dump()**
```php
dd($variable);     // dump and die
dump($variable);   // dump, continue execution
```

#### **Database Query Logging**
```php
// In a controller or middleware
\DB::enableQueryLog();
// ... code ...
dd(\DB::getQueryLog());  // see all queries
```

#### **Tinker Interactive Shell**
```bash
php artisan tinker
> User::count()
> $user = User::first()
> $user->subscriptions
```

---

## 📦 Build & Deployment

### **Production Build**

#### 1. **Optimize Code & Configuration**
```bash
php artisan optimize       # Caches routes, config, providers
php artisan config:cache   # Pre-process config
php artisan route:cache    # Pre-compile routes
php artisan view:cache     # Pre-compile Blade templates
```

#### 2. **Build Frontend Assets**
```bash
npm run build
```

#### 3. **Set Environment to Production**
```bash
APP_ENV=production
APP_DEBUG=false
```

#### 4. **Database Migrations**
```bash
php artisan migrate --force
```

#### 5. **File Permissions**
```bash
chmod -R 755 storage/
chmod -R 755 bootstrap/cache/
chmod -R 755 core/storage/
chmod -R 755 core/bootstrap/cache/
```

### **Deployment Checklist**
- [ ] `.env` configured with production values
- [ ] Database credentials secured (environment variables)
- [ ] Debug mode disabled (`APP_DEBUG=false`)
- [ ] HTTPS/SSL configured
- [ ] Web root points to project root (index.php is at root)
- [ ] File permissions set correctly
- [ ] Cron job configured for background tasks

### **Cron Job Configuration**

```bash
# Add to system crontab (e.g., /etc/cron.d/ailand)
* * * * * php /path/to/core/artisan schedule:run >> /dev/null 2>&1
```

This triggers Laravel's task scheduler inside `core/app/Console/Kernel.php`.

### **Background Job Queue** (if configured)
```bash
# Start queue worker
php artisan queue:work

# Or use supervisord for persistent worker
```

### **Deployment Platforms**

#### **Traditional Server (VPS/Dedicated)**
1. SSH into server
2. Clone repository
3. Run setup steps above
4. Configure Nginx/Apache virtual host
5. Set up SSL certificate (Let's Encrypt)
6. Configure firewall rules

#### **Docker** (if Dockerfile provided)
```bash
docker build -t ai-landing .
docker run -d -p 8000:8000 ai-landing
```

#### **Heroku/AWS/DigitalOcean App Platform**
- Use Procfile (if provided)
- Configure buildpacks
- Set environment variables via dashboard
- Push code: `git push heroku main`

---

## 🐛 Troubleshooting

### **Blank Page / 500 Error**
**Cause**: Misconfigured `.env` or database connection.

**Solution**:
```bash
php artisan config:clear
php artisan cache:clear
tail -f core/storage/logs/laravel.log  # check error details
```

### **Database Connection Error**
```
SQLSTATE[HY000]: General error: 1 unable to open database file
```
**Cause**: SQLite database file missing or permissions wrong.

**Solution**:
```bash
touch core/database/database.sqlite
chmod 666 core/database/database.sqlite
php artisan migrate
```

### **"Command 'artisan' not found"**
**Cause**: Not in `core/` directory.

**Solution**:
```bash
cd core
php artisan migrate
# OR
php ./core/artisan migrate  # from project root
```

### **"Seed Class Not Found"**
**Cause**: Seeder not registered or namespace wrong.

**Solution**:
```bash
php artisan tinker
> composer dump-autoload
> exit
php artisan db:seed
```

### **Mail Not Sending**
**Cause**: MAIL_MAILER, credentials, or DNS records misconfigured.

**Solution**:
1. Verify credentials in `.env`
2. Check MAIL_FROM_ADDRESS domain has SPF/DKIM
3. Inspect mail logs: `tail -f core/storage/logs/laravel.log | grep -i mail`
4. Use `php artisan tinker` to test:
   ```php
   Mail::raw('Test', function ($msg) {
       $msg->to('test@example.com');
   });
   ```

### **Payment Gateway "Invalid Signature" Error**
**Cause**: Webhook secret key mismatch or request body tampered.

**Solution**:
- Verify gateway secret key in `.env` and gateway dashboard match
- Confirm IPN URL registered in gateway dashboard points to `/ipn/{gateway}`
- Check request timestamp validation (some gateways require synchronized clocks)

### **Website Generation Stuck in "Pending"**
**Cause**: Cron job not running or AI API quota exceeded.

**Solution**:
```bash
# Test cron manually
php artisan tinker
> (new App\Http\Controllers\CronController)->generateWebsite()

# Check AI API keys in .env
OPENAI_API_KEY=sk-...
GEMINI_API_KEY=...

# Monitor logs
tail -f core/storage/logs/laravel.log | grep -i "website\|api"
```

### **Session Expires Quickly**
**Cause**: SESSION_LIFETIME too short or cookies not being set.

**Solution**:
- Check `.env`: `SESSION_LIFETIME=120` (minutes)
- Verify `SESSION_DRIVER=database` (tables created)
- Check browser cookie settings (allow third-party cookies if needed)

### **CORS Errors on API Calls**
**Cause**: Cross-origin requests blocked by server.

**Solution**:
- Verify `config/cors.php` allows frontend origin
- Check middleware stack: `CorsMiddleware` applied to API routes
- Set headers in API responses:
  ```php
  header('Access-Control-Allow-Origin: *');
  header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
  ```

---

## 🏛 Architectural Issues & Recommendations

### **Identified Issues**

#### 1. **Tight Coupling Between Payment Logic & Subscriptions**
**Problem**: Payment gateway controllers directly update subscription status. Changes to payment logic require touching multiple gateway controllers.

**Impact**: High maintenance burden, increased bug surface.

**Recommendation**:
```php
// Create a PaymentProcessor service:
class PaymentProcessor {
    public function handleSuccess(Deposit $deposit, Subscription $subscription) {
        $subscription->status = Status::PAYMENT_SUCCESS;
        $subscription->renew_at = now()->addMonth();
        $subscription->save();
        notify($deposit->user, 'PAYMENT_SUCCESS', [...]);
    }
}

// Use in all gateway IPN handlers:
$processor = new PaymentProcessor();
$processor->handleSuccess($deposit, $subscription);
```

#### 2. **Missing Input Validation in Some Controllers**
**Problem**: Some endpoints (e.g., contact form, API endpoints) may lack comprehensive validation.

**Impact**: XSS, SQL injection, unexpected errors.

**Recommendation**:
```php
// Always validate with custom rules:
$validated = $request->validate([
    'email' => 'required|email:rfc,dns',
    'message' => 'required|string|max:5000|not_regex:/javascript/i',
    'attachment' => 'file|max:5120|mimes:pdf,doc,docx',
]);

// Use custom rules:
use App\Rules\FileTypeValidate;
$request->validate([
    'file' => ['required', new FileTypeValidate(['pdf', 'doc'])]
]);
```

#### 3. **Insufficient Error Handling in Background Jobs**
**Problem**: Cron job (`CronController::generateWebsite()`) catches exceptions but doesn't escalate critical errors (API failures, invalid config).

**Impact**: Silent failures, admin unaware of issues.

**Recommendation**:
```php
try {
    $this->generateWebsite();
} catch (\Exception $e) {
    if ($e->getMessage() contains 'API key') {
        notify(Admin::first(), 'CRITICAL_ERROR', ['error' => $e->getMessage()]);
    }
    \Log::critical('Website generation failed', ['error' => $e]);
}
```

#### 4. **No Rate Limiting on Public Endpoints**
**Problem**: Contact form, registration, login, and API endpoints lack rate limiting.

**Impact**: Spam, brute force attacks, DDoS vulnerability.

**Recommendation**:
```php
// Apply throttle middleware to public routes:
Route::post('/contact', 'SiteController@contactSubmit')->middleware('throttle:5,15'); // 5 per 15 min
Route::post('/register', 'UserController@register')->middleware('throttle:5,60');
Route::post('/api/login', 'Api\LoginController@login')->middleware('throttle:10,60');

// Or use Spatie rate limit package
```

#### 5. **Hardcoded File Paths & No Centralized File Management**
**Problem**: File uploads scattered across controllers, paths hardcoded in multiple places.

**Impact**: Difficult to audit, move storage, or enforce consistent policies.

**Recommendation**:
```php
// Create FileRepository service:
class FileRepository {
    const UPLOAD_PATHS = [
        'ticket_attachment' => 'uploads/tickets/',
        'website_screenshot' => 'uploads/websites/',
        'user_avatar' => 'uploads/users/',
    ];
    
    public function store($file, $context) {
        $path = self::UPLOAD_PATHS[$context];
        return $file->store($path, 'local');
    }
}

// Use consistently:
$filePath = (new FileRepository)->store($file, 'ticket_attachment');
```

#### 6. **Missing Audit Logging**
**Problem**: Admin actions (delete user, ban, modify settings) not logged.

**Impact**: No accountability, cannot trace security incidents.

**Recommendation**:
```php
// Create AuditLog model & observer:
class AdminActionObserver {
    public function saving(User $user) {
        AuditLog::create([
            'admin_id' => auth()->id(),
            'action' => 'user.update',
            'model' => User::class,
            'model_id' => $user->id,
            'changes' => $user->getDirty(),
        ]);
    }
}
```

#### 7. **Notification System Not Testable**
**Problem**: Notifications tightly coupled to external services (email, SMS). Unit tests require mocking complex chains.

**Impact**: Difficult to test notification logic.

**Recommendation**:
```php
// Inject dependencies:
class NotificationService {
    public function __construct(
        private MailService $mail,
        private SmsService $sms
    ) {}
    
    public function send($user, $template, $data) {
        if ($user->notification_email) {
            $this->mail->send($user->email, $template, $data);
        }
    }
}

// Test with mocks:
$mailMock = Mockery::mock(MailService::class);
$service = new NotificationService($mailMock, $smsMock);
$service->send($user, 'WELCOME', []);
```

#### 8. **No Caching of Expensive Queries**
**Problem**: Dashboard queries (user stats, deposit sums) execute every page load.

**Impact**: Slow dashboard, unnecessary database load.

**Recommendation**:
```php
// Cache aggregate queries:
$stats = Cache::remember('dashboard.user_stats', 3600, function () {
    return [
        'total' => User::count(),
        'active' => User::active()->count(),
        'verified' => User::emailUnverified()->count(),
    ];
});

// Invalidate on user creation:
User::created(function ($user) {
    Cache::forget('dashboard.user_stats');
});
```

#### 9. **Inconsistent Status Constants**
**Problem**: Magic numbers used throughout (1, 0, 2, 3) for statuses, not always mapped to `Status::` constants.

**Impact**: Bugs from incorrect status comparisons, maintainability issues.

**Recommendation**:
- Always use `Status::CONSTANT` instead of literals
- Add validation:
  ```php
  $request->validate([
      'status' => 'in:' . implode(',', [Status::ENABLE, Status::DISABLE]),
  ]);
  ```

#### 10. **Missing Pagination Limits**
**Problem**: Some list queries don't paginate (e.g., large `findMany()` calls).

**Impact**: Memory exhaustion, slow queries on large datasets.

**Recommendation**:
```php
// Always paginate:
$users = User::paginate(getPaginate()); // uses config value
$deposits = Deposit::simplePaginate(100);

// Set sensible defaults:
// config/app.php:
return [
    'pagination' => [
        'per_page' => 50,
    ],
];
```

### **Improvement Roadmap**

| Priority | Issue | Effort | Impact |
|----------|-------|--------|--------|
| **High** | Add request rate limiting | 1 day | Prevents brute force, spam |
| **High** | Implement audit logging for admin actions | 2 days | Security, accountability |
| **Medium** | Extract payment logic into service | 3 days | Maintainability, testability |
| **Medium** | Add comprehensive input validation | 2 days | Security |
| **Medium** | Cache expensive dashboard queries | 1 day | Performance |
| **Low** | Standardize error handling in cron | 1 day | Reliability |
| **Low** | Centralize file upload paths | 2 days | Maintainability |

---

## 📖 Contributing

### **Code Style & Standards**
- Follow **PSR-12** coding standards
- Use PHPStan for static analysis:
  ```bash
  vendor/bin/phpstan analyse app/
  ```
- Format with Laravel Pint:
  ```bash
  vendor/bin/pint core/app
  ```

### **Commit Message Format**
```
[TYPE] Brief description

# Types: feat, fix, docs, style, refactor, test, chore
# Example:
[feat] Add two-factor authentication for users
[fix] Correct payment status update race condition
[docs] Update API documentation
```

### **Pull Request Process**
1. Fork repository
2. Create feature branch: `git checkout -b feature/my-feature`
3. Commit changes: `git commit -am '[feat] My feature'`
4. Write/update tests
5. Run test suite: `php artisan test`
6. Push branch: `git push origin feature/my-feature`
7. Create PR with description
8. Request review from maintainers
9. Address feedback, update PR
10. Merge once approved

### **Testing Requirements**
- New features must include unit/feature tests
- Tests must pass: `php artisan test`
- Maintain >80% code coverage
- Test edge cases: empty data, null values, permissions

---

## 📞 Support & Documentation

- **Issue Tracker**: GitHub Issues
- **Discussion Forum**: GitHub Discussions
- **Documentation**: See `/docs` (if present) or wiki
- **Email Support**: support@example.com

---

## 📄 License& Legal

- License: Specified in LICENSE file
- Purchase Code: Required for installation (see ENV setup)
- Third-party licenses: Check `core/vendor/*/LICENSE` files

---

## 🙋 FAQ

**Q:** How do I change the active payment gateway?  
**A:** Update `Gateway::where('status', Status::ENABLE)` query or set `make_default` field.

**Q:** How do I add a custom email template?  
**A:** Create record in `notification_templates` table with shortcodes, e.g., `{{username}}`, `{{plan_name}}`.

**Q:** Can I use multiple AI engines simultaneously?  
**A:** Currently, `default_engine` (config) selects one. Enhance by modifying `CronController::generateWebsite()` to rotate engines.

**Q:** How do I debug a failed payment?  
**A:** Check `deposits` table status, review logs, verify gateway webhook signature, check IPN route.

**Q:** How do I extend the form builder?  
**A:** Modify `FormProcessor` to support new field types, update validation rules, and re-run form seeding.

---

## 🎉 Getting Started Checklist

- [ ] Clone repository
- [ ] Install dependencies (Composer, npm)
- [ ] Configure `.env` with database & API keys
- [ ] Run migrations & seeders
- [ ] Build assets (`npm run dev`)
- [ ] Start server (`php artisan serve`)
- [ ] Access admin at `/admin`
- [ ] Create a test plan and subscribe
- [ ] Configure payment gateway(s)
- [ ] Test website generation via cron
- [ ] Read through contributing guidelines

---

**Welcome to AI Landing!** For questions or issues, consult the documentation above or open an issue on GitHub.

