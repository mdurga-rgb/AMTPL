#!/bin/bash
BASE_URL="http://183.82.125.61/MobileAppApi"
IDENTITY_NO="1023657495"

echo "=== Step 1: Login ==="
LOGIN=$(curl -s -X POST "$BASE_URL/api/Auth/Login" \
  -H "Content-Type: application/json" \
  -d "{\"IdentityNo\":\"$IDENTITY_NO\",\"IpAddress\":\"1.2.3.4\",\"DeviceId\":\"device123\",\"FCMId\":\"fcm123\",\"MobileAppVersion\":\"1.0.0\"}")
REG_NO=$(echo "$LOGIN" | jq -r '.RegNo')
echo "RegNo: $REG_NO"
echo ""

echo "=== Step 2: Verify OTP ==="
OTP=$(curl -s -X POST "$BASE_URL/api/Auth/LoginVerifyOTP" \
  -H "Content-Type: application/json" \
  -d "{\"RegNo\":$REG_NO,\"OTP\":\"9090\",\"ReqType\":\"Login\"}")
TOKEN=$(echo "$OTP" | jq -r '.Token')
IQAMA=$(echo "$OTP" | jq -r '.IqamaNo')
echo "IqamaNo: $IQAMA"
echo ""

echo "=== Step 3: Get Details ==="
DETAILS=$(curl -s -X POST "$BASE_URL/api/Quote/GetDetailsMedmal" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d "{\"IqamaNo\":\"$IQAMA\",\"RegNo\":\"$REG_NO\",\"DOB\":\"1980-01-01\"}")
PROPOSAL_NO=$(echo "$DETAILS" | jq -r '.InsuredDetails.ProposalNo')
echo "ProposalNo: $PROPOSAL_NO"
echo ""

echo "=== Step 4: Get DDL ==="
DDL=$(curl -s -X POST "$BASE_URL/api/Quote/GetDDLMedmal" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d "{\"RegNo\":\"$REG_NO\",\"InsuredIdNo\":\"$IQAMA\"}")

HOSP_CODE=$(echo "$DDL" | jq -r '.HospitalMasters[0].HospitalCode' 2>/dev/null)
PROF_CODE=$(echo "$DDL" | jq -r '.ProfessionMaster[0].ProfessionCode' 2>/dev/null)
INDEM_CODE=$(echo "$DDL" | jq -r '.IndemnityLevelMaster[0].IndemnityCode' 2>/dev/null)
PERIOD=$(echo "$DDL" | jq -r '.PeriodList[0].Code' 2>/dev/null)
DEDUCTABLE=$(echo "$DDL" | jq -r '.Medmal_DeductableMaster[0].Code' 2>/dev/null)
EXT_PERIOD=$(echo "$DDL" | jq -r '.ExtendedPeriods_Medmal[0].Code' 2>/dev/null)

echo "Using codes: HospCode=$HOSP_CODE, ProfCode=$PROF_CODE, Period=$PERIOD, Deductable=$DEDUCTABLE, ExtPeriod=$EXT_PERIOD"
echo ""

echo "=== Step 5: Get Premium ==="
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
    \"PolicyFromDate\": \"$(date +%Y-%m-%d)\"
  }")

echo "=== Premium Response Structure ==="
echo "$PREMIUM" | jq 'keys'
echo ""

echo "=== AdditionalCoversInfo Structure ==="
echo "$PREMIUM" | jq '.AdditionalCoversInfo'
echo ""

echo "=== AdditionalCoversInfo Sample (first 2 items) ==="
echo "$PREMIUM" | jq '.AdditionalCoversInfo[0:2]'
echo ""

echo "=== MandatoryCoversInfo Sample (first 2 items) ==="
echo "$PREMIUM" | jq '.MandatoryCoversInfo[0:2]'
echo ""

