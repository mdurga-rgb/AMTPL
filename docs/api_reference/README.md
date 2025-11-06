# API Reference Documentation

## Overview
This directory contains comprehensive API documentation based on real API responses collected from the MobileAppApi endpoints.

## Structure

```
docs/api_reference/
├── responses/           # Real API response examples
│   ├── auth/           # Authentication flow responses
│   ├── motor/          # Motor insurance flow responses
│   ├── medmal/         # Medical malpractice flow responses
│   ├── travel/         # Travel insurance flow responses
│   └── endorsements/   # Endorsements flow responses
├── schemas/            # JSON schemas for response validation
│   ├── auth/           # Authentication schemas
│   ├── motor/          # Motor insurance schemas
│   ├── medmal/         # Medical malpractice schemas
│   ├── travel/         # Travel insurance schemas
│   └── endorsements/   # Endorsements schemas
├── ui_mapping/         # UI component mapping documents
│   ├── auth.md         # Authentication UI mapping
│   ├── motor.md        # Motor insurance UI mapping
│   ├── medmal.md       # Medical malpractice UI mapping
│   ├── travel.md       # Travel insurance UI mapping
│   └── endorsements.md # Endorsements UI mapping
├── gaps_and_inconsistencies.md  # Issues and recommendations
└── README.md           # This file
```

## API Flows

### 1. Authentication Flow
- **Login** → **OTP Verification** → **Token-based Access**
- Endpoints: `/api/Auth/Login`, `/api/Auth/LoginVerifyOTP`, `/api/Auth/AddRegistration`
- Key Features: JWT token authentication, OTP verification, user registration

### 2. Motor Insurance Flow
- **Get Proposals** → **Get Policies** → **Get DDL** → **Get Driver Details** → **Get Motor Details** → **Get Premium** → **Save Quote**
- Endpoints: `/api/Quote/GetProposals`, `/api/Quote/GetPolicies`, `/api/Quote/GetDDLMotor`, etc.
- Key Features: Vehicle information, driver details, premium calculation, cover selection

### 3. Medical Malpractice Flow
- **Get DDL** → **Get Details** → **Get Premium** → **Save Quote**
- Endpoints: `/api/Quote/GetDDLMedmal`, `/api/Quote/GetDetailsMedmal`, `/api/Quote/GetMedmalPremium`, etc.
- Key Features: Hospital selection, profession codes, medical document upload

### 4. Travel Insurance Flow
- **Get DDL** → **Get Insured Info** → **Get Premium**
- Endpoints: `/api/Quote/GetDDLTravel`, `/api/Quote/GetInsuredInfoTravel`, `/api/Quote/GetTravelPremium`
- Key Features: Country selection, travel dates, dependent management, passport information

### 5. Endorsements Flow
- **Get General Info** → **Submit Changes**
- **Cancellation Request** → **Review Refunds** → **Submit Cancellation**
- **Update Sequence No** → **Submit**
- **Change Hospital/Profession** → **Submit**
- Endpoints: `/api/Endorsements/GetChangeInGeneralInfo`, `/api/Endorsements/MotorCancellationRequest`, `/api/Endorsements/MotorCancellationSubmit`, etc.
- Key Features: Policy modifications, cancellation requests with refunds, sequence number updates, hospital/profession changes

## Response Examples

### Success Responses
All success responses follow a consistent pattern:
```json
{
  "St": {
    "StatusCode": "S",
    "StatusDesc": "Success message",
    "StatusDescAr": "Arabic message or null"
  },
  // ... other data fields
}
```

### Error Responses
Error responses also follow a consistent pattern:
```json
{
  "St": {
    "StatusCode": "F",
    "StatusDesc": "Error message",
    "StatusDescAr": "Arabic error message or null"
  },
  // ... other data fields (may be null or empty)
}
```

## Authentication

All protected endpoints require a Bearer token in the Authorization header:
```
Authorization: Bearer <JWT_TOKEN>
```

The token is obtained from the `LoginVerifyOTP` endpoint and should be stored for subsequent requests.

## Environment Variables

For testing and development, use these environment variables:
- `baseUrl`: `http://183.82.125.61/MobileAppApi`
- `otp`: `9090` (default test OTP)
- `IdentityNo`: `1023657495` (test identity number)
- `RegNo`: `93844` (test registration number)

## Key Findings

### ✅ What Works Well
1. **Consistent Response Structure**: All responses follow a standard pattern with `St` status object
2. **Comprehensive Data**: Rich dropdown data and detailed information for all flows
3. **Multi-language Support**: Arabic and English support throughout
4. **JWT Authentication**: Secure token-based authentication

### ⚠️ Issues Identified
1. **Large Response Sizes**: Some DDL endpoints return very large responses (1.7MB+)
2. **Inconsistent Field Naming**: Mixed naming conventions across endpoints
3. **Date Format Inconsistencies**: Different date formats in different endpoints
4. **Missing Parameters**: Some endpoints fail due to missing required parameters
5. **HTTP Status Codes**: Business failures return HTTP 200 instead of 4xx/5xx

### 🔧 Recommendations
1. **Implement Pagination**: For large dropdown responses
2. **Standardize Naming**: Use consistent field naming conventions
3. **Fix Date Formats**: Use ISO 8601 format consistently
4. **Add Missing Parameters**: Fix parameter issues in premium calculation endpoints
5. **Improve Error Handling**: Return appropriate HTTP status codes

## Usage

### For Frontend Development
1. Use the UI mapping documents to understand required UI components
2. Reference the JSON schemas for data validation
3. Use the response examples for testing and development

### For Backend Integration
1. Reference the response examples for expected data structures
2. Use the JSON schemas for API contract validation
3. Check the gaps and inconsistencies document for known issues

### For Testing
1. Use the collected responses as test data
2. Test error scenarios using the error response examples
3. Validate against the JSON schemas

## Next Steps

1. **Address Critical Issues**: Fix the missing parameters and date format issues
2. **Implement Improvements**: Add pagination, standardize naming, improve error handling
3. **Expand Testing**: Add more error scenarios and edge cases
4. **Documentation Updates**: Keep this documentation updated as APIs evolve

## Contact

For questions or issues with this documentation, please refer to the gaps and inconsistencies document or contact the development team.
