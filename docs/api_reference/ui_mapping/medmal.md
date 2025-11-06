# Medical Malpractice Insurance Flow UI Mapping

## Overview
Medical malpractice insurance flow: Get DDL → Get Details → Get Premium → Save Quote

## API Endpoints

### 1. GetDDLMedmal (`/api/Quote/GetDDLMedmal`)

**Request Fields:**
- `RegNo` (string, required): Registration number
- `InsuredIdNo` (string, required): Insured ID number

**Response Fields:**
- `St.StatusCode` (string): "S" for success, "F" for failure
- Large response with various dropdown lists for medical malpractice insurance

**UI Components:**
- **Dropdown Lists:**
  - Hospital selection
  - Profession selection
  - Coverage options
  - Period options
  - Deductible options
  - And other medical-specific options

### 2. GetDetailsMedmal (`/api/Quote/GetDetailsMedmal`)

**Request Fields:**
- `IqamaNo` (string, required): Iqama number
- `RegNo` (string, required): Registration number
- `DOB` (string, required): Date of birth

**Response Fields:**
- `St.StatusCode` (string): "S" for success, "F" for failure
- `InsuredDetails` (object): Insured person details
  - `ProposalNo` (integer): Proposal number
  - `InsuredIdNo` (string): Insured ID number
  - `NameEng` (string): English name
  - `NameAr` (string): Arabic name
  - `BirthDateG` (string): Gregorian birth date
  - `BirthDateH` (string): Hijri birth date
  - `GenderCode` (integer): Gender code
  - `MaritalStatusCode` (integer): Marital status code
  - `OccupationCode` (integer): Occupation code
  - `EducationCode` (integer): Education code
  - `NationalityCode` (integer): Nationality code
  - `MobileNo` (string): Mobile number
  - `EmailId` (string): Email address
- `AddressDetails` (object): Address information
  - `Street` (string): Street name
  - `District` (string): District name
  - `CityCode` (integer): City code
  - `PostalCode` (integer): Postal code
  - `BuildingNumber` (integer): Building number
  - `AdditionalNumber` (integer): Additional number
  - `UnitNumber` (string|null): Unit number
  - `languageCode` (string): Language code

**UI Components:**
- **Insured Information Display:**
  - Name display (English/Arabic)
  - Personal details (age, gender, marital status)
  - Contact information
  - Address information
- **Form Pre-population:**
  - Auto-fill insured details in forms

### 3. GetMedmalPremium (`/api/Quote/GetMedmalPremium`)

**Request Fields:**
- `ProposalNo` (string, required): Proposal number
- `ProductCode` (string, required): Product code
- `HospCode` (string, required): Hospital code
- `ProfCode` (string, required): Profession code
- `LimitOfLiability` (string, required): Limit of liability
- `Period` (string, required): Period
- `ClaimFlag` (string, required): Claim flag
- `InsuredIdNo` (string, required): Insured ID number
- `PrvPolicyNo` (string): Previous policy number
- `PrvPolicyFromdate` (string): Previous policy from date
- `PrvPolicyTodate` (string): Previous policy to date
- `PrvPolicyRetroActivedate` (string): Previous policy retroactive date
- `RetroActivedate` (string): Retroactive date
- `AddRetroActivedate` (string): Additional retroactive date
- `DeductableCode` (string, required): Deductible code
- `ExtPeriod` (string, required): Extension period
- `PolicyFromDate` (string, required): Policy from date
- `PromoCode` (string): Promotional code

**Response Fields:**
- `St.StatusCode` (string): "S" for success, "F" for failure
- `St.StatusDesc` (string): Status description
- `MandatoryCoversInfo` (array): Mandatory cover information
- `AdditionalCoversInfo` (array): Additional cover information

**UI Components:**
- **Premium Calculator:**
  - Hospital selection dropdown
  - Profession selection dropdown
  - Coverage period selection
  - Deductible selection
  - Liability limit selection
- **Cover Information:**
  - Mandatory covers (read-only)
  - Additional covers (selectable)
  - Price breakdown
  - Total premium calculation

### 4. SaveMedmalQuote (`/api/Quote/SaveMedmalQuote`)

**Request Fields:**
- `ProductCode` (string): Product code
- `ProposalNo` (string): Proposal number
- `BankCode` (string): Bank code
- `IBANNumber` (string): IBAN number
- `PreferCommLang` (string): Preferred communication language
- `PreferCommChannel` (string): Preferred communication channel
- `IsHigherPosition` (string): Higher position flag
- `HigherPositionCode` (string): Higher position code
- `MedmalImages` (array): Medical malpractice images
- `AdditionalCoversInfo` (array): Selected additional covers

**UI Components:**
- **Quote Summary:**
  - Final premium display
  - Selected covers summary
  - Hospital and profession details
- **Document Upload:**
  - Medical malpractice document upload
  - Image upload interface
- **Payment Details:**
  - Bank selection
  - IBAN input
  - Communication preferences
- **Actions:**
  - Save quote button
  - Proceed to payment

## Common UI Patterns

### Status Handling
- **StatusCode "S"**: Success - proceed to next step
- **StatusCode "F"**: Error - show error message from `St.StatusDesc`

### Form Validation
- Required field validation
- Date format validation
- Code validation (hospital, profession, etc.)
- Business rule validation

### Data Flow
1. Select hospital and profession
2. Fill in coverage details
3. Calculate premium
4. Review and save quote
5. Proceed to payment

### Error Handling
- Display error messages from `St.StatusDesc`
- Allow retry on failure
- Validate input before submission

### Medical-Specific Features
- Hospital directory integration
- Profession code lookup
- Medical document upload
- Professional liability coverage options
