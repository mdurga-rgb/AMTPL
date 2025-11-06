# Endorsements Flow UI Mapping

## Overview
Endorsements flow allows users to modify existing policies through various endorsement types: General Info changes, cancellations, sequence number updates, and hospital/profession changes.

## API Endpoints

### 1. GetChangeInGeneralInfo (`/api/Endorsements/GetChangeInGeneralInfo`)

**Request Fields:**
- `PolicyNo` (string, required): Policy number
- `InsuredIdNo` (string, required): Insured ID number

**Response Fields:**
- `St.StatusCode` (string): "S" for success, "F" for failure
- `GeneralInfo` (object): Current policy general information
  - `PolicyNo` (string): Policy number
  - `PolicyFromDate` (string): Policy start date
  - `PolicyToDate` (string): Policy end date
  - `Insured_Name` (string): Full name
  - `Insured_IDNo` (string): ID number
  - `Insured_DOB` (string): Date of birth
  - `Insured_MobileNo` (string): Mobile number
  - `Insured_EmailId` (string): Email address
  - `Insured_Gender` (string): Gender code
  - `Insured_Nationality` (integer): Nationality code
  - `IBANNumber` (string): Bank IBAN
  - `Insured_BuildingNo` (integer): Building number
  - `Insured_City` (integer): City code
  - `Insured_PostalCode` (integer): Postal code
  - `Insured_AdditionalCode` (integer): Additional code
  - `Insured_AreaName` (string): Area name
  - `Insured_UnitNo` (integer): Unit number
  - `Insured_DistName` (string): District name
  - `Insured_StreetName` (string): Street name
  - `Insured_WorkPlace` (string|null): Work place

**UI Components:**
- **Form Fields:**
  - Policy number input/selection
  - Insured ID number input
  - Request button
- **Display:**
  - Current policy information form
  - Editable contact fields (mobile, email)
  - Editable address fields (building, postal code, etc.)

### 2. SubmitChangeInGeneralInfo (`/api/Endorsements/SubmitChangeInGeneralInfo`)

**Request Fields:**
- `PolicyNo` (string, required): Policy number
- `Insured_MobileNo` (string, required): Mobile number
- `Insured_EmailId` (string, required): Email address
- `Insured_BuildingNo` (integer, required): Building number
- `Insured_PostalCode` (integer, required): Postal code
- `Insured_AdditionalCode` (integer, required): Additional code
- `Insured_UnitNo` (integer, required): Unit number
- `Insured_DistName` (string, required): District name
- `Insured_StreetName` (string, required): Street name
- `ProductCode` (string, required): Product code

**Response Fields:**
- `St.StatusCode` (string): "S" for success, "F" for failure
- `St.StatusDesc` (string): Status description
- `St.StatusDescAr` (string): Arabic status description

**UI Components:**
- **Form Fields:**
  - Mobile number input (validated)
  - Email input (validated)
  - Building number input
  - Postal code input
  - Additional code input
  - Unit number input
  - District name input
  - Street name input
- **Actions:**
  - Submit button
  - Cancel button

### 3. MotorCancellationRequest (`/api/Endorsements/MotorCancellationRequest`)

**Request Fields:**
- `RegNo` (string, required): Registration number
- `PolicyNo` (string, required): Policy number
- `InsuredId` (string, required): Insured ID
- `CancellationDate` (DateTime, required): Requested cancellation date

**Response Fields:**
- `St.StatusCode` (string): "S" for success, "F" for failure
- `canDetails` (object): Cancellation details
  - `PolicyNo` (string): Policy number
  - `Insured_IDNo` (integer): ID number
  - `InsuredName_Eng` (string): Name
  - `Insured_MobileNo` (integer): Mobile number
  - `GrossAmount` (double): Gross premium
  - `VatAmount` (double): VAT amount
  - `TotalPremium` (double): Total premium
  - `UsedDays` (string): Days used
  - `Remainingdays` (string): Remaining days
  - `RefundAmountExcVat` (double): Refund excluding VAT
  - `VatOnRefundAmount` (double): VAT on refund
  - `RefundAmount` (double): Total refund
  - `ClaimAmount` (double): Claims amount

**UI Components:**
- **Form Fields:**
  - Registration number (auto-filled)
  - Policy number selector
  - Insured ID (auto-filled)
  - Cancellation date picker
- **Display:**
  - Cancellation summary card
  - Refund amount display
  - Used/remaining days
  - VAT breakdown

### 4. MotorCancellationSubmit (`/api/Endorsements/MotorCancellationSubmit`)

**Request Fields:**
- `PolicyNo` (string, required): Policy number
- `CancellationDate` (DateTime, required): Cancellation date
- `CancellationReasonCode` (integer, required): Reason code
- `IBANNumber` (string, required): Bank IBAN

**Response Fields:**
- `St.StatusCode` (string): "S" for success, "F" for failure
- `St.StatusDesc` (string): Status message

**UI Components:**
- **Form Fields:**
  - Cancellation reason dropdown
  - IBAN number input (validated)
- **Actions:**
  - Confirm cancellation button
  - Cancel button
- **Validation:**
  - IBAN format validation
  - Confirmation dialog

### 5. MedmalCancellationRequest (`/api/Endorsements/MedmalCancellationRequest`)

**Request Fields:**
- `RegNo` (string, required): Registration number
- `PolicyNo` (string, required): Policy number
- `InsuredId` (string, required): Insured ID
- `CancellationDate` (DateTime, required): Requested cancellation date

**Response Fields:**
- Same structure as MotorCancellationRequest
- Note: Can have negative refund amounts if policy expired

**UI Components:**
- Same as MotorCancellationRequest
- Additional warning for negative refunds

### 6. MedmalCancellationSubmit (`/api/Endorsements/MedmalCancellationSubmit`)

**Request Fields:**
- `PolicyNo` (string, required): Policy number
- `CancellationDate` (DateTime, required): Cancellation date
- `CancellationReasonCode` (integer, required): Reason code
- `IBANNumber` (string, required): Bank IBAN
- `CancellationDescription` (string, required): Description
- `CancellationImages` (object, required): Document images
  - `ImageTitle` (string): Image title
  - `ImageMedia` (string): Base64 encoded image (PDF/PNG/JPG)

**Response Fields:**
- `St.StatusCode` (string): "S" for success, "F" for failure
- `St.StatusDesc` (string): Status message

**UI Components:**
- **Form Fields:**
  - Cancellation reason dropdown
  - Description text area
  - IBAN number input
  - Document upload (PDF/PNG/JPG)
- **Actions:**
  - Upload document button
  - Confirm cancellation button

### 7. UpdateSequenceNo (`/api/Endorsements/UpdateSequenceNo`)

**Request Fields:**
- `PolicyNo` (string, required): Policy number
- `InsuredIdNo` (string, required): Insured ID number
- `SequenceNo` (string, required): New sequence number

**Response Fields:**
- `StatusCode` (string): "S" for success, "F" for failure
- `StatusDesc` (string): Status message
- `StatusDescAr` (string): Arabic message

**UI Components:**
- **Form Fields:**
  - Policy number selector
  - Insured ID (auto-filled)
  - Sequence number input
- **Actions:**
  - Submit button

### 8. ChangeinHospitalAndProfession (`/api/Endorsements/ChangeinHospitalAndProfession`)

**Request Fields:**
- `PolicyNo` (string, required): Policy number
- `InsuredId` (string, required): Insured ID
- `HospitalCode` (integer, required): Hospital code
- `ProfessionCode` (integer, required): Profession code

**Response Fields:**
- `St.StatusCode` (string): "S" for success, "F" for failure
- `St.StatusDesc` (string): Success message with endorsement number
- `St.StatusDescAr` (string): Arabic message with endorsement number

**UI Components:**
- **Form Fields:**
  - Policy number selector (Medmal policies only)
  - Insured ID (auto-filled)
  - Hospital dropdown
  - Profession dropdown
- **Actions:**
  - Submit button

## Key UI Patterns

### Cancellation Flow
1. Request → Display refund details
2. User reviews and confirms
3. Submit → Success with confirmation

### General Info Flow
1. Get current info → Display editable form
2. User edits fields
3. Submit → Success confirmation

### Sequence Number Flow
1. Select policy
2. Enter new sequence number
3. Submit → Update

### Hospital/Profession Flow
1. Select Medmal policy
2. Choose new hospital/profession
3. Submit → Endorsement number

## Validation Rules

### Mobile Number
- 9 digits starting with 5 (Saudi format)

### Email
- Standard email format

### IBAN
- Saudi IBAN format: SA followed by 22 digits

### Date Fields
- ISO 8601 format
- Cancellation date cannot be in future

### Sequence Number
- Alphanumeric, typically 4-9 characters

### Documents
- Accept only: PDF, PNG, JPG
- Max file size typically 5MB

## Error Handling

### Common Errors
1. **Maximum endorsements exceeded**: User has reached limit for endorsements
2. **Date overflow**: Date format issue or invalid date range
3. **Invalid file type**: Document must be PDF/PNG/JPG
4. **Policy not found**: Invalid policy number or expired policy
5. **SSL/TLS error**: Backend service issue (for UpdateSequenceNo)

### UI Response to Errors
- Display error message prominently
- Clear form fields if needed
- Provide helpful suggestions
- Log error for debugging

## Success Flow

### Success Indicators
1. `StatusCode: "S"` in response
2. Display success message
3. Show endorsement number if provided
4. Navigate back or refresh policies
5. Update policy list if necessary

### Endorsement Numbers
- Format example: `20-MME-2024-000092-000/0001`
- Display prominently in success message
- Allow user to copy/share

## Notes

- All endorsement endpoints require JWT authentication
- Some endpoints may have business rule constraints
- Refund amounts can be negative if policy has expired
- Endorsement requests are typically pending until approval
- Endorsements appear in policy details under "Endorsements" array

