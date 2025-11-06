# Security Vulnerability Report
**Project:** AMTPL Insurance Mobile Application  
**Date:** 2025-10-30  
**Report Version:** 1.0

---

## Executive Summary

This security audit identified **10 security vulnerabilities** across multiple severity levels:
- **3 Critical** vulnerabilities
- **2 High** vulnerabilities  
- **3 Medium** vulnerabilities
- **2 Low** vulnerabilities

Immediate action is required to address the critical and high-severity findings before production deployment.

---

## Critical Vulnerabilities

### 1. HTTP (Unencrypted) API Communication
**Severity:** 🔴 CRITICAL  
**Location:** `lib/config/api_config.dart:5`

**Description:**
The API base URL uses HTTP instead of HTTPS, exposing all network traffic to man-in-the-middle attacks.

**Code Reference:**
```dart
static const String baseUrl = 'http://183.82.125.61/MobileAppApi';
```

**Impact:**
- All API requests/responses are transmitted in plain text
- Authentication tokens, user credentials, and sensitive data can be intercepted
- Complete compromise of user accounts and data

**Recommendation:**
- Immediately switch to HTTPS: `https://183.82.125.61/MobileAppApi`
- Ensure the backend API supports HTTPS
- Add certificate pinning (see Medium vulnerability #3)

---

### 2. Hardcoded Payment Service Credentials
**Severity:** 🔴 CRITICAL  
**Location:** `lib/config/aps_config.dart:7-13`

**Description:**
Amazon Payment Services (APS) credentials are hardcoded in the application source code, making them accessible to anyone who decompiles the app.

**Code Reference:**
```dart
static const String merchantIdentifier = 'omLODYSY';
static const String accessCode = '42yy0mWtKzHG2t28s6Xp';
static const String shaRequestPhrase = 'ALSagr2022#';
static const String shaResponsePhrase = 'PassPass2\$';
```

**Impact:**
- Payment credentials can be extracted from APK/IPA files
- Attackers can generate fraudulent payment tokens
- Financial fraud and unauthorized transactions
- Credentials cannot be rotated without app update

**Recommendation:**
- **IMMEDIATELY ROTATE** all exposed credentials
- Move all payment credential handling to backend (Firebase Cloud Functions)
- Use the existing `generateApsSdkToken` Cloud Function pattern (see `functions/index.js`)
- Store credentials in Firebase Environment Config or secure key management
- Never store sensitive credentials in client-side code

---

### 3. Exposed Firebase API Keys
**Severity:** 🔴 CRITICAL  
**Location:** 
- `android/app/google-services.json:18`
- `ios/Runner/GoogleService-Info.plist:6`

**Description:**
Firebase API keys are exposed in configuration files that are bundled with the application.

**Code Reference:**
```json
"current_key": "AIzaSyCahlFIeHr_X3oNAp0T4ylaDybC9J-fjCE"
```

**Impact:**
- API keys can be extracted from the application
- Potential unauthorized access to Firebase services
- Resource quota abuse and potential costs

**Recommendation:**
- **Note:** Firebase API keys in config files are partially expected for client apps
- Implement Firebase App Check to restrict API usage to legitimate app instances
- Configure Firebase Security Rules more restrictively (see High vulnerability #2)
- Monitor API usage for unusual patterns
- Set up budget alerts in Firebase Console

---

## High Vulnerabilities

### 4. CORS Misconfiguration
**Severity:** 🟠 HIGH  
**Location:** `functions/index.js:30`

**Description:**
Firebase Cloud Function allows CORS requests from any origin (`*`), making it vulnerable to cross-origin attacks.

**Code Reference:**
```javascript
res.set('Access-Control-Allow-Origin', '*');
```

**Impact:**
- Any website can make requests to the payment token generation endpoint
- Potential for CSRF attacks
- Unauthorized payment token generation

**Recommendation:**
- Restrict CORS to specific origins:
  ```javascript
  const allowedOrigins = [
    'https://yourdomain.com',
    'https://your-app.web.app'
  ];
  const origin = req.headers.origin;
  if (allowedOrigins.includes(origin)) {
    res.set('Access-Control-Allow-Origin', origin);
  }
  ```
- Validate origin header before processing requests
- Add CSRF token validation for state-changing operations

---

### 5. Weak Admin Authentication Mechanism
**Severity:** 🟠 HIGH  
**Location:** `lib/core/providers/admin_auth_provider.dart:62-97`

**Description:**
Admin authentication uses plain text password comparison stored in Firestore, with a hardcoded username.

**Code Reference:**
```dart
if (username == 'admin' && password == settings.adminPassword) {
  // Login successful
}
```

**Issues:**
- Password stored in Firestore (readable by anyone with Firestore access)
- Plain text comparison (no hashing)
- Hardcoded username 'admin'
- No rate limiting or account lockout
- Weak session management

**Impact:**
- Brute force attacks are feasible
- Password can be extracted from Firestore
- Admin panel compromise

**Recommendation:**
- Implement Firebase Authentication for admin users
- Use password hashing (bcrypt, Argon2) if storing in Firestore
- Enforce strong password policy
- Implement rate limiting and account lockout after failed attempts
- Use Firebase custom tokens for admin authentication
- Add 2FA for admin accounts
- Log all admin authentication attempts

---

## Medium Vulnerabilities

### 6. Excessive Debug Logging of Sensitive Data
**Severity:** 🟡 MEDIUM  
**Location:** Multiple files in `lib/core/services/`

**Description:**
Application logs sensitive information including JWT tokens, API requests/responses, and payment details.

**Code References:**
- `lib/core/services/medmal_service.dart:21` - Logs JWT token substring
- `lib/core/services/api_service.dart:165` - Logs full request data
- `lib/core/services/aps_payment_service.dart:58-110` - Logs payment details

**Impact:**
- Sensitive data in device logs accessible via debugging tools
- Logs may be collected by analytics tools
- Potential data leakage if logs are shared or uploaded

**Recommendation:**
- Remove or conditionally disable debug logging in production builds
- Use `kDebugMode` check:
  ```dart
  if (kDebugMode) {
    print('Debug info');
  }
  ```
- Sanitize logs by removing/masking sensitive fields
- Never log:
  - Full JWT tokens (use substring only if necessary)
  - Passwords or credentials
  - Payment details (card numbers, CVV)
  - Personal identifiable information (PII)

---

### 7. JWT Tokens Stored in SharedPreferences
**Severity:** 🟡 MEDIUM  
**Location:** `lib/core/services/storage_service.dart:19-25`

**Description:**
JWT authentication tokens are stored in SharedPreferences, which is not encrypted by default on Android and can be accessed on rooted devices.

**Code Reference:**
```dart
static Future<void> saveToken(String token) async {
  await prefs.setString(AppConstants.tokenKey, token);
}
```

**Impact:**
- Tokens can be extracted from rooted devices
- No encryption at rest
- Tokens persist longer than necessary

**Recommendation:**
- Use `flutter_secure_storage` package for sensitive data:
  ```dart
  import 'package:flutter_secure_storage/flutter_secure_storage.dart';
  
  static const _storage = FlutterSecureStorage();
  static Future<void> saveToken(String token) async {
    await _storage.write(key: AppConstants.tokenKey, value: token);
  }
  ```
- Implement token rotation/refresh mechanism
- Set appropriate expiration times for tokens
- Clear tokens on app uninstall/sign out

---

### 8. No SSL Certificate Pinning
**Severity:** 🟡 MEDIUM  
**Location:** API configuration and HTTP clients

**Description:**
No certificate pinning is implemented, making the app vulnerable to man-in-the-middle attacks even with HTTPS.

**Impact:**
- MITM attacks possible with compromised/fake certificates
- Attackers can intercept and modify HTTPS traffic

**Recommendation:**
- Implement certificate pinning using `certificate_pins` in Dio interceptors
- Pin to specific server certificates
- Have a backup pin for certificate rotation
- Example implementation:
  ```dart
  (_dio.httpClientAdapter as IOHttpClientAdapter).onHttpClientCreate = 
    (HttpClient client) {
      client.badCertificateCallback = (X509Certificate cert, String host, int port) {
        // Implement certificate pinning validation
        return validateCertificate(cert);
      };
      return client;
    };
  ```

---

## Low Vulnerabilities

### 9. Hardcoded Placeholder Values in API Requests
**Severity:** 🔵 LOW  
**Location:** `lib/core/services/api_service.dart:267-271`

**Description:**
Registration API requests contain hardcoded placeholder string values instead of actual device information.

**Code Reference:**
```dart
requestData['DeviceID'] = 'string';
requestData['DeviceType'] = 'string';
requestData['IpAddress'] = 'string';
requestData['FCMId'] = 'string';
requestData['Lng'] = 'string';
```

**Impact:**
- Backend cannot properly track devices
- Security monitoring may be ineffective
- Difficulties in fraud detection

**Recommendation:**
- Replace placeholders with actual values:
  - Use actual device ID from `_getDeviceInfo()`
  - Implement real IP address detection (already has placeholder method)
  - Get actual FCM ID when available
  - Use actual language code

---

### 10. Lack of Input Rate Limiting
**Severity:** 🔵 LOW  
**Location:** Login and OTP verification flows

**Description:**
No rate limiting implemented on client side or visible enforcement on API calls for login/OTP attempts.

**Impact:**
- Brute force attacks on login credentials
- OTP enumeration possible
- Resource exhaustion attacks

**Recommendation:**
- Implement client-side rate limiting with exponential backoff
- Backend should enforce rate limits per IP/device ID
- Lock accounts after N failed attempts
- Implement CAPTCHA after multiple failures
- Add device fingerprinting for suspicious activity detection

---

## Additional Security Recommendations

### General Best Practices

1. **Dependency Management**
   - Regularly update dependencies to patch known vulnerabilities
   - Run `flutter pub outdated` and review security advisories
   - Consider using `dependabot` or similar tools

2. **Code Obfuscation**
   - Enable code obfuscation for release builds:
     ```bash
     flutter build apk --release --obfuscate --split-debug-info=./debug-info
     ```

3. **Secure Firebase Configuration**
   - Review and tighten Firestore Security Rules
   - Implement proper access controls
   - Enable Firebase App Check
   - Set up Firebase monitoring and alerts

4. **Data Protection**
   - Encrypt sensitive data at rest
   - Use HTTPS for all network communications
   - Implement proper session management
   - Add data encryption for sensitive user information

5. **Authentication & Authorization**
   - Implement biometric authentication where applicable
   - Add session timeout and auto-logout
   - Use secure token storage
   - Implement token refresh mechanism

6. **Testing & Monitoring**
   - Implement security testing in CI/CD pipeline
   - Set up error tracking (Sentry, Crashlytics)
   - Monitor for suspicious API activity
   - Implement security event logging

---

## Prioritized Action Plan

### Immediate (This Week)
1. ✅ Switch API base URL to HTTPS
2. ✅ Rotate all exposed payment credentials
3. ✅ Move payment credentials to backend/Cloud Functions
4. ✅ Fix CORS configuration in Cloud Functions

### Short Term (This Month)
5. Implement Firebase Authentication for admin panel
6. Replace SharedPreferences with flutter_secure_storage
7. Remove/disable debug logging in production
8. Implement certificate pinning

### Medium Term (Next Quarter)
9. Implement rate limiting and brute force protection
10. Replace placeholder values with real device data
11. Add comprehensive security testing
12. Implement security monitoring and alerting

---

## References

- [OWASP Mobile Top 10](https://owasp.org/www-project-mobile-top-10/)
- [Flutter Security Best Practices](https://docs.flutter.dev/security)
- [Firebase Security Rules](https://firebase.google.com/docs/rules)
- [Android Network Security Config](https://developer.android.com/training/articles/security-config)

---

## Notes

- This report was generated through automated and manual code review
- Some findings may require additional backend changes
- Test all security fixes in development before deploying to production
- Regular security audits should be performed quarterly

---

**Report Generated:** 2025-10-30  
**Reviewed By:** [Security Team]

