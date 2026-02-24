# Liyana Mart – Production Deployment

## Backend (PHP)

### VPS / cPanel

1. **Upload** the `backend/` folder to your server (e.g. `public_html/backend` or `htdocs/backend`).
2. **Database**
   - Create a MySQL database and user.
   - Import `backend/database/schema.sql`.
   - Set env or edit `backend/config/database.php`: `DB_HOST`, `DB_NAME`, `DB_USER`, `DB_PASS`.
3. **Config**
   - Set `JWT_SECRET` to a long random string (e.g. `openssl rand -base64 32`).
   - Set `CORS_ORIGIN` to your Flutter app / web origin (e.g. `https://yourdomain.com`).
   - In production set `APP_ENV=production` and ensure `display_errors` is Off.
4. **.htaccess**
   - Already in `backend/.htaccess`. Ensure `mod_rewrite` is enabled.
   - If the API is at `https://yourdomain.com/backend/`, then `RewriteBase /backend/` is correct.
5. **HTTPS**
   - Enable SSL (Let’s Encrypt or your provider). Redirect HTTP → HTTPS in server config or .htaccess.
6. **Credentials**
   - Never commit real DB or JWT secrets. Use server env vars or a secure config outside the repo.

### Optional .htaccess for HTTPS redirect

```apache
RewriteCond %{HTTPS} off
RewriteRule ^(.*)$ https://%{HTTP_HOST}%{REQUEST_URI} [L,R=301]
```

---

## Flutter

### Release build

```bash
flutter build apk --release
# or
flutter build appbundle --release
```

### Obfuscation

```bash
flutter build apk --obfuscate --split-debug-info=build/symbols
```

### API URL

- Set `lib/core/constants/api_constants.dart` `baseUrl` to your production API (e.g. `https://yourdomain.com/backend`).
- For Android emulator use `http://10.0.2.2:8080/backend` if the API runs on host:8080.

### Play Store checklist

- Sign the app (upload key / Play App Signing).
- Bump `version` / `versionCode` in `pubspec.yaml` and `android/app/build.gradle.kts`.
- Privacy policy URL if you collect personal data (email, phone).
- Content rating questionnaire.
- Store listing (screenshots, description, feature graphic).
- Ensure release build is tested (API URL, login, OTP, add/edit/delete expense, role behavior).
