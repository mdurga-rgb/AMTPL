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

# Get DDL
DDL=$(curl -s -X POST "$BASE_URL/api/Quote/GetDDLMedmal" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d "{\"RegNo\":\"$REG_NO\",\"InsuredIdNo\":\"$IQAMA\"}")

echo "=== DDL Structure ==="
echo "$DDL" | jq 'keys'
echo ""
echo "=== ExtendedPeriods_Medmal ==="
echo "$DDL" | jq '.ExtendedPeriods_Medmal[0:3]'
echo ""
echo "=== Medmal_DeductableMaster ==="
echo "$DDL" | jq '.Medmal_DeductableMaster[0:3]'
echo ""


