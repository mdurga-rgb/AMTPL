#!/bin/bash

BASE_URL="http://183.82.125.61/MobileAppApi"
IDENTITY_NO="1023657495"

# Login
LOGIN=$(curl -s -X POST "$BASE_URL/api/Auth/Login" \
  -H "Content-Type: application/json" \
  -d "{\"IdentityNo\":\"$IDENTITY_NO\",\"IpAddress\":\"1.2.3.4\",\"DeviceId\":\"device123\",\"FCMId\":\"fcm123\",\"MobileAppVersion\":\"1.0.0\"}")
REG_NO=$(echo "$LOGIN" | jq -r '.RegNo')

# Verify OTP
OTP=$(curl -s -X POST "$BASE_URL/api/Auth/LoginVerifyOTP" \
  -H "Content-Type: application/json" \
  -d "{\"RegNo\":$REG_NO,\"OTP\":\"9090\",\"ReqType\":\"Login\"}")
TOKEN=$(echo "$OTP" | jq -r '.Token')
IQAMA=$(echo "$OTP" | jq -r '.IqamaNo')

# Get Details
DETAILS=$(curl -s -X POST "$BASE_URL/api/Quote/GetDetailsMedmal" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d "{\"IqamaNo\":\"$IQAMA\",\"RegNo\":\"$REG_NO\",\"DOB\":\"1980-01-01\"}")
PROPOSAL_NO=$(echo "$DETAILS" | jq -r '.InsuredDetails.ProposalNo')

# Get DDL
DDL=$(curl -s -X POST "$BASE_URL/api/Quote/GetDDLMedmal" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d "{\"RegNo\":\"$REG_NO\",\"InsuredIdNo\":\"$IQAMA\"}")

# Extract codes
HOSP_CODE=$(echo "$DDL" | jq -r '.HospitalMasters[0].HospitalCode')
PROF_CODE=$(echo "$DDL" | jq -r '.ProfessionMaster[0].ProfessionCode')
INDEM_CODE=$(echo "$DDL" | jq -r '.IndemnityLevelMaster[0].IndemnityCode')
PERIOD=$(echo "$DDL" | jq -r '.PeriodList[0].Code')
DEDUCTABLE=$(echo "$DDL" | jq -r '.Medmal_DeductableMaster[0].DeductableCode')
EXT_PERIOD=$(echo "$DDL" | jq -r '.ExtendedPeriods_Medmal[0].PeridCode')

echo "Codes:"
echo "  HospCode: $HOSP_CODE"
echo "  ProfCode: $PROF_CODE"
echo "  IndemnityCode: $INDEM_CODE"
echo "  Period: $PERIOD"
echo "  DeductableCode: $DEDUCTABLE"
echo "  ExtPeriod: $EXT_PERIOD"
echo "  ProposalNo: $PROPOSAL_NO"
echo ""

# Test Premium API
echo "Testing GetMedmalPremium..."
PREMIUM=$(curl -s -X POST "$BASE_URL/api/Quote/GetMedmalPremium" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d "{
    \"ProposalNo\": \"$PROPOSAL_NO\",
    \"ProductCode\": \"5014\",
    \"HospCode\": \"$HOSP_CODE\",
    \"ProfCode\": \"$PROF_CODE\",
    \"LimitOfLiability\": \"$INDEM_CODE\",
    \"Period\": \"$PERIOD\",
    \"ClaimFlag\": \"0\",
    \"InsuredIdNo\": \"$IQAMA\",
    \"DeductableCode\": \"$DEDUCTABLE\",
    \"ExtPeriod\": \"$EXT_PERIOD\",
    \"PolicyFromDate\": \"2025-10-31\"
  }")

echo "Response:"
echo "$PREMIUM" | jq '.'
echo ""


