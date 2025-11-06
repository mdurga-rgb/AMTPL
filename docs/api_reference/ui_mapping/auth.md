# Authentication Flow UI Mapping

## Overview
Authentication flow consists of Login → OTP Verification → Token-based access to protected endpoints.

## API Endpoints

### 1. Login (`/api/Auth/Login`)

**Request Fields:**
- `IdentityNo` (string, required): User's identity number
- `IpAddress` (string, required): User's IP address
- `DeviceId` (string, required): Device identifier
- `FCMId` (string, required): Firebase Cloud Messaging ID
- `MobileAppVersion` (string, required): App version

**Response Fields:**
- `RegNo` (string): Registration number
- `MobileNo` (string): Mobile number
- `EmailId` (string): Email address
- `Lng` (string): Language preference
- `St.StatusCode` (string): "S" for success, "F" for failure
- `St.StatusDesc` (string): Status message
- `St.StatusDescAr` (string|null): Arabic status message

**UI Components:**
- **Form Fields:**
  - Identity Number input (text field, required)
  - IP Address (auto-populated, hidden)
  - Device ID (auto-populated, hidden)
  - FCM ID (auto-populated, hidden)
  - App Version (auto-populated, hidden)
- **Actions:**
  - Login button
- **Status Handling:**
  - Success: Show OTP input screen
  - Failure: Show error message from `St.StatusDesc`

### 2. LoginVerifyOTP (`/api/Auth/LoginVerifyOTP`)

**Request Fields:**
- `RegNo` (integer, required): Registration number from login response
- `OTP` (string, required): OTP code (default: "9090")
- `ReqType` (string, required): "Login"

**Response Fields:**
- `Regno` (integer): Registration number
- `IqamaNo` (string): Iqama number
- `Token` (string|null): JWT token for authentication
- `Lng` (string): Language preference
- `InsuredName` (string): Insured name in English
- `InsuredNameAr` (string): Insured name in Arabic
- `LastVisited` (string): Last visited date
- `St.StatusCode` (string): "S" for success, "F" for failure
- `St.StatusDesc` (string): Status message
- `St.StatusDescAr` (string|null): Arabic status message

**UI Components:**
- **Form Fields:**
  - OTP input (6-digit numeric input, required)
  - Registration number (hidden, from previous step)
- **Actions:**
  - Verify OTP button
  - Resend OTP button
- **Status Handling:**
  - Success: Store token, navigate to main app
  - Failure: Show error message, allow retry

### 3. AddRegistration (`/api/Auth/AddRegistration`)

**Request Fields:**
- `InsuredIdNo` (string, required): Insured ID number
- `EmailId` (string, required): Email address
- `MobileNo` (string, required): Mobile number
- `DOB` (string): Date of birth (Gregorian)
- `DOBHijri` (string): Date of birth (Hijri)
- `IpAddress` (string, required): IP address
- `Lng` (string, required): Language preference
- `DeviceType` (string): Device type
- `DeviceID` (string, required): Device identifier
- `FCMId` (string, required): FCM ID

**Response Fields:**
- `RegNo` (string|null): Registration number
- `MobileNo` (string|null): Mobile number
- `EmailId` (string|null): Email address
- `Lng` (string|null): Language preference
- `St.StatusCode` (string): "S" for success, "F" for failure
- `St.StatusDesc` (string): Status message
- `St.StatusDescAr` (string|null): Arabic status message

**UI Components:**
- **Form Fields:**
  - Insured ID Number input (text field, required)
  - Email input (email field, required)
  - Mobile Number input (phone field, required)
  - Date of Birth (date picker, optional)
  - Hijri Date of Birth (date picker, optional)
  - Language selector (dropdown)
- **Actions:**
  - Register button
- **Status Handling:**
  - Success: Show success message, proceed to login
  - Failure: Show error message from `St.StatusDesc`

## Common UI Patterns

### Status Code Handling
- **StatusCode "S"**: Success state - proceed to next step
- **StatusCode "F"**: Error state - show error message and allow retry

### Error Display
- Use `St.StatusDesc` for English error messages
- Use `St.StatusDescAr` for Arabic error messages
- Display as toast notifications or inline error messages

### Form Validation
- All required fields must be validated before submission
- OTP should be 6 digits
- Email format validation
- Phone number format validation

### Navigation Flow
1. Login screen → OTP verification screen → Main app
2. Registration screen → Login screen (on success)
3. Error states allow retry without navigation
