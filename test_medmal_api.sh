#!/bin/bash

# Test Medical Malpractice API with real data flow
BASE_URL="http://183.82.125.61/MobileAppApi"
IDENTITY_NO="1023657495"

echo "========================================="
echo "Testing GetMedmalPremium API"
echo "========================================="
echo ""

# Login
echo "Step 1: Login..."
LOGIN_RESPONSE=$(curl -s -X POST "$BASE_URL/api/Auth/Login" \
  -H "Content-Type: application/json" \
  -d "{
    \"IdentityNo\": \"$IDENTITY_NO\",
    \"IpAddress\": \"1.2.3.4\",
    \"DeviceId\": \"device123\",
    \"FCMId\": \"fcm123\",
    \"MobileAppVersion\": \"1.0.0\"
  }")

REG_NO=$(echo "$LOGIN_RESPONSE" | jq -r '.RegNo')
echo "RegNo: $REG_NO"
echo ""

# Verify OTP
echo "Step 2: Verify OTP..."
OTP_RESPONSE=$(curl -s -X POST "$BASE_URL/api/Auth/LoginVerifyOTP" \
  -H "Content-Type: application/json" \
  -d "{
    \"RegNo\": $REG_NO,
    \"OTP\": \"9090\",
    \"ReqType\": \"Login\"
  }")

JWT_TOKEN=$(echo "$OTP_RESPONSE" | jq -r '.Token')
IQAMA_NO=$(echo "$OTP_RESPONSE" | jq -r '.IqamaNo')
echo "JWT Token: ${JWT_TOKEN:0:50}..."
echo "IqamaNo: $IQAMA_NO"
echo ""

# Get Details
echo "Step 3: Get Details..."
DETAILS_RESPONSE=$(curl -s -X POST "$BASE_URL/api/Quote/GetDetailsMedmal" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $JWT_TOKEN" \
  -d "{
    \"IqamaNo\": \"$IQAMA_NO\",
    \"RegNo\": \"$REG_NO\",
    \"DOB\": \"1980-01-01\"
  }")

PROPOSAL_NO=$(echo "$DETAILS_RESPONSE" | jq -r '.InsuredDetails.ProposalNo')
echo "ProposalNo: $PROPOSAL_NO"
echo ""

# Get DDL to find valid codes
echo "Step 4: Get DDL..."
DDL_RESPONSE=$(curl -s -X POST "$BASE_URL/api/Quote/GetDDLMedmal" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $JWT_TOKEN" \
  -d "{
    \"RegNo\": \"$REG_NO\",
    \"InsuredIdNo\": \"$IQAMA_NO\"
  }")

# Extract first valid codes
HOSP_CODE=$(echo "$DDL_RESPONSE" | jq -r '.HospitalMasters[0].HospitalCode' 2>/dev/null)
PROF_CODE=$(echo "$DDL_RESPONSE" | jq -r '.ProfessionMaster[0].ProfessionCode' 2>/dev/null)
INDEM_CODE=$(echo "$DDL_RESPONSE" | jq -r '.IndemnityLevelMaster[0].IndemnityCode' 2>/dev/null)
PERIOD=$(echo "$DDL_RESPONSE" | jq -r '.PeriodList[0].Code' 2>/dev/null)
DEDUCTABLE=$(echo "$DDL_RESPONSE" | jq -r '.Medmal_DeductableMaster[0].Code' 2>/dev/null)
EXT_PERIOD=$(echo "$DDL_RESPONSE" | jq -r '.ExtendedPeriods_Medmal[0].Code' 2>/dev/null)

echo "Extracted codes:"
echo "  HospCode: $HOSP_CODE"
echo "  ProfCode: $PROF_CODE"
echo "  IndemnityCode: $INDEM_CODE"
echo "  Period: $PERIOD"
echo "  DeductableCode: $DEDUCTABLE"
echo "  ExtPeriod: $EXT_PERIOD"
echo ""

# Test Premium API
echo "Step 5: GetMedmalPremium with all codes..."
PREMIUM_RESPONSE=$(curl -s -X POST "$BASE_URL/api/Quote/GetMedmalPremium" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $JWT_TOKEN" \
  -d "{
    \"ProposalNo\": \"$PROPOSAL_NO\",
    \"ProductCode\": \"5014\",
    \"HospCode\": \"$HOSP_CODE\",
    \"ProfCode\": \"$PROF_CODE\",
    \"LimitOfLiability\": \"$INDEM_CODE\",
    \"Period\": \"$PERIOD\",
    \"ClaimFlag\": \"0\",
    \"InsuredIdNo\": \"$IQAMA_NO\",
    \"DeductableCode\": \"$DEDUCTABLE\",
    \"ExtPeriod\": \"$EXT_PERIOD\",
    \"PolicyFromDate\": \"2025-10-31\"
  }")

echo "Premium Response:"
echo "$PREMIUM_RESPONSE" | jq '.' 2>/dev/null
echo ""

# Save to file
echo "$PREMIUM_RESPONSE" | jq '.' > real_premium_response.json 2>/dev/null
echo "Saved to real_premium_response.json"
echo ""

echo "========================================="
echo "Test Complete"
echo "========================================="


