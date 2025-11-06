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

echo "=== Step 3: Get Details (to see UnitNumber and languageCode) ==="
DETAILS=$(curl -s -X POST "$BASE_URL/api/Quote/GetDetailsMedmal" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d "{\"IqamaNo\":\"$IQAMA\",\"RegNo\":\"$REG_NO\",\"DOB\":\"1980-01-01\"}")

echo "AddressDetails from GetDetailsMedmal:"
echo "$DETAILS" | jq '.AddressDetails'
echo ""

echo "=== Step 4: Get DDL (check for language/preference dropdowns) ==="
DDL=$(curl -s -X POST "$BASE_URL/api/Quote/GetDDLMedmal" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d "{\"RegNo\":\"$REG_NO\",\"InsuredIdNo\":\"$IQAMA\"}")

echo "Available DDL keys:"
echo "$DDL" | jq 'keys | sort'
echo ""

echo "=== Checking for Language/Communication dropdowns ==="
echo "Searching for language, comm, preference related keys..."
echo "$DDL" | jq 'keys | .[] | select(test("(?i)(lang|comm|pref)"))'
echo ""

