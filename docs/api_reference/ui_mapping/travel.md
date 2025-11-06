# Travel Insurance Flow UI Mapping

## Overview
Travel insurance flow: Get DDL → Get Insured Info → Get Premium

## API Endpoints

### 1. GetDDLTravel (`/api/Quote/GetDDLTravel`)

**Request Fields:**
- `RegNo` (string, required): Registration number
- `InsuredIdNo` (string, required): Insured ID number

**Response Fields:**
- `St.StatusCode` (string): "S" for success, "F" for failure
- Large response with various dropdown lists for travel insurance

**UI Components:**
- **Dropdown Lists:**
  - Country selection (from/to)
  - Travel period options
  - Coverage options
  - Age group options
  - Travel purpose options
  - And other travel-specific options

### 2. GetInsuredInfoTravel (`/api/Quote/GetInsuredInfoTravel`)

**Request Fields:**
- `IqamaNo` (string, required): Iqama number
- `DOB` (string): Date of birth (Gregorian)
- `DOBHijri` (string, required): Date of birth (Hijri)
- `RegNo` (integer, required): Registration number

**Response Fields:**
- `RegNo` (string|null): Registration number
- `CountryFrom` (integer): Country from code
- `CountryTo` (integer): Country to code
- `Days` (integer): Travel days
- `TravelFromDate` (string|null): Travel from date
- `TravelToDate` (string|null): Travel to date
- `UserId` (string|null): User ID
- `PromoCode` (string|null): Promotional code
- `InsuredInfo` (object): Insured person details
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
- `Address` (object): Address information
- `Dependents` (array): Dependent information
- `St.StatusCode` (string): "S" for success, "F" for failure

**UI Components:**
- **Travel Information Form:**
  - Country from/to selection
  - Travel dates (from/to)
  - Travel duration display
  - Promotional code input
- **Insured Information Display:**
  - Name display (English/Arabic)
  - Personal details
  - Contact information
  - Address information
- **Dependents Section:**
  - Add dependent button
  - Dependent information forms
  - Remove dependent option

### 3. GetTravelPremium (`/api/Quote/GetTravelPremium`)

**Request Fields:**
- `UserId` (string, required): User ID
- `CountryFrom` (integer, required): Country from code
- `CountryTo` (integer, required): Country to code
- `TravelFrom` (string, required): Travel from date
- `TravelTo` (string, required): Travel to date
- `InsuredDOB` (string, required): Insured date of birth
- `Period` (integer, required): Period
- `ProposalNo` (integer, required): Proposal number
- `PromoCode` (string): Promotional code
- `Dependents` (array): Dependent information
  - `DependentId` (integer): Dependent ID
  - `DependentBirthDate` (string): Dependent birth date
  - `DependentBirthDateG` (string): Dependent Gregorian birth date
  - `DependentPassportExpDateG` (string): Dependent passport expiry date
  - `DependentGenderCode` (string): Dependent gender code
  - `DependentNationalityCode` (string): Dependent nationality code
  - `DependentFirstNameEn` (string): Dependent first name (English)
  - `DependentMiddleNameEn` (string): Dependent middle name (English)
  - `DependentLastNameEn` (string): Dependent last name (English)
  - `DependentPassportNo` (string): Dependent passport number
  - `DependentRelationCode` (integer): Dependent relation code

**Response Fields:**
- `St.StatusCode` (string): "S" for success, "F" for failure
- `St.StatusDesc` (string): Status description
- `MandatoryCoversInfo` (array): Mandatory cover information
- `AdditionalCoversInfo` (array): Additional cover information

**UI Components:**
- **Travel Details Form:**
  - Country selection (from/to)
  - Travel date selection
  - Travel duration calculation
  - Promotional code input
- **Dependents Management:**
  - Add dependent form
  - Dependent information fields
  - Passport information
  - Relationship selection
- **Premium Calculator:**
  - Coverage options
  - Price breakdown
  - Total premium calculation
  - VAT calculation

## Common UI Patterns

### Status Handling
- **StatusCode "S"**: Success - proceed to next step
- **StatusCode "F"**: Error - show error message from `St.StatusDesc`

### Form Validation
- Required field validation
- Date format validation
- Passport number validation
- Country code validation
- Business rule validation

### Data Flow
1. Select travel destination and dates
2. Add dependents if needed
3. Calculate premium
4. Review and proceed to payment

### Error Handling
- Display error messages from `St.StatusDesc`
- Allow retry on failure
- Validate input before submission

### Travel-Specific Features
- Country selection with flags
- Date picker for travel dates
- Duration calculation
- Dependent management
- Passport information collection
- Travel purpose selection
