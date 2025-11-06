# Motor Insurance Flow UI Mapping

## Overview
Motor insurance flow: Get Proposals → Get Policies → Get DDL → Get Driver Details → Get Motor Details → Get Premium → Save Quote

## API Endpoints

### 1. GetProposals (`/api/Quote/GetProposals`)

**Request Fields:**
- `IdentityNo` (string, required): User's identity number

**Response Fields:**
- `St.StatusCode` (string): "S" for success, "F" for failure
- `ProposalList` (array): List of proposals
  - `ProductType` (string): "Motor", "Medmal", etc.
  - `PolicyType` (string): Policy type description
  - `Proposalno` (string): Proposal number
  - `FromDate` (string): Start date
  - `ToDate` (string): End date
  - `Premium` (string): Premium amount
  - `Gross` (string): Gross amount
  - `Status` (string): Proposal status
  - `MakeDesc` (string): Vehicle make description
  - `ModelDesc` (string): Vehicle model description
  - `ChassisNo` (string): Chassis number
  - `ProposalType` (string): "Initial" or other types

**UI Components:**
- **List View:**
  - Proposal cards showing key details
  - Status badges (Active, Cancelled, etc.)
  - Premium amount display
  - Vehicle information
- **Actions:**
  - Select proposal button
  - View details button

### 2. GetPolicies (`/api/Quote/GetPolicies`)

**Request Fields:**
- `IdentityNo` (string, required): User's identity number

**Response Fields:**
- Similar structure to GetProposals but for active policies

**UI Components:**
- **Policy List:**
  - Policy cards with status indicators
  - Renewal dates
  - Coverage details
- **Actions:**
  - View policy details
  - Renew policy
  - Cancel policy

### 3. GetDDLMotor (`/api/Quote/GetDDLMotor`)

**Request Fields:**
- `RegNo` (string, required): Registration number
- `InsuredIdNo` (string, required): Insured ID number

**Response Fields:**
- `St.StatusCode` (string): "S" for success, "F" for failure
- `GenderList` (array): Gender options
- `IDTypeList` (array): ID type options
- `LicenceTypeList` (array): License type options
- `VechilePlateList` (array): Vehicle plate letter options
- `VehcielUsageList` (array): Vehicle usage options
- And many more dropdown lists...

**UI Components:**
- **Dropdown Lists:**
  - Gender selector
  - ID type selector
  - License type selector
  - Vehicle plate letter selectors
  - Vehicle usage selector
  - Make/Model selectors
  - Color selectors
  - And other form dropdowns

### 4. GetDriverDetails (`/api/Quote/GetDriverDetails`)

**Request Fields:**
- `DriverId` (string, required): Driver ID number
- `DOB` (string, required): Date of birth

**Response Fields:**
- `St.StatusCode` (string): "S" for success, "F" for failure
- `DriverInfo` (object):
  - `EnglishFullName` (string): Driver's English name
  - `ArabicFullName` (string): Driver's Arabic name
  - `DateOfBirth` (string): Date of birth
  - `NationalityCode` (string): Nationality code
  - `Gender` (string): Gender code
  - `DriverAge` (string): Driver's age
  - `DriverMaritalStatus` (string): Marital status

**UI Components:**
- **Driver Information Display:**
  - Name display (English/Arabic)
  - Age display
  - Nationality display
  - Marital status display
- **Form Pre-population:**
  - Auto-fill driver details in forms

### 5. GetMotorDetails (`/api/Quote/GetMotorDetails`)

**Request Fields:**
- `RegNo` (string, required): Registration number
- `VehDefType` (string, required): Vehicle definition type
- `InsuredIdNo` (string, required): Insured ID number
- `SequenceNo` (string, required): Sequence number
- `DOB` (string, required): Date of birth
- `CustomId` (string): Custom ID
- `OwnerIdNo` (string): Owner ID number
- `IsTransferOfShip` (boolean): Transfer of ownership flag
- `VehicleModelYear` (integer): Vehicle model year

**Response Fields:**
- `InsuredInfo` (object): Insured person details
- `Address` (object): Address information
- `VehicleInfo` (object): Vehicle details
- `DriverInfo` (array): Driver information
- `St.StatusCode` (string): Status code

**UI Components:**
- **Vehicle Information Form:**
  - Vehicle details section
  - Address section
  - Driver information section
- **Pre-filled Fields:**
  - Auto-populate from API response
- **Validation:**
  - Required field validation
  - Format validation

### 6. GetMotorPremium (`/api/Quote/GetMotorPremium`)

**Request Fields:**
- Complex object with insured info, address, vehicle info, driver info

**Response Fields:**
- `St.StatusCode` (string): "S" for success, "F" for failure
- `ProposalNo` (integer): Proposal number
- `MandatoryCoversInfo` (array): Mandatory cover options
- `AdditionalCoversInfo` (array): Additional cover options

**Cover Information Structure:**
- `ProductCode` (string): Product code
- `CoverCode` (string): Cover code
- `CoverDescription` (string): English description
- `CoverDescription_Ar` (string): Arabic description
- `Price` (number): Cover price
- `NCDPercent` (number): No Claims Discount percentage
- `NCDAmount` (number): No Claims Discount amount
- `Vat_Amount` (number): VAT amount

**UI Components:**
- **Premium Calculator:**
  - Mandatory covers section (read-only)
  - Additional covers section (selectable)
  - Price breakdown display
  - Total premium calculation
  - VAT calculation
- **Cover Selection:**
  - Checkboxes for additional covers
  - Price display for each cover
  - Discount information display
- **Summary:**
  - Total premium
  - Breakdown by cover type
  - Final amount with VAT

### 7. SaveMotorQuote (`/api/Quote/SaveMotorQuote`)

**Request Fields:**
- `ProductCode` (string): Product code
- `ProposalNo` (string): Proposal number
- `BankCode` (string): Bank code
- `IBANNumber` (string): IBAN number
- `PreferCommLang` (string): Preferred communication language
- `PreferCommChannel` (string): Preferred communication channel
- `IsHigherPosition` (string): Higher position flag
- `HigherPositionCode` (string): Higher position code
- `VehicleImages` (array): Vehicle images
- `AdditionalCoversInfo` (array): Selected additional covers

**UI Components:**
- **Quote Summary:**
  - Final premium display
  - Selected covers summary
  - Payment information form
- **Image Upload:**
  - Vehicle image upload interface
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
- **StatusCode "F"**: Error - show error message

### Form Validation
- Required field validation
- Format validation (dates, numbers, etc.)
- Business rule validation

### Data Flow
1. User selects existing proposal or starts new
2. Fill in vehicle and driver details
3. Select covers and calculate premium
4. Review and save quote
5. Proceed to payment

### Error Handling
- Display error messages from `St.StatusDesc`
- Allow retry on failure
- Validate input before submission
