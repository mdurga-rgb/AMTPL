#!/bin/bash

# Test Login and OTP Verification with new secure endpoint
# This script tests the LoginVerifyOTP endpoint

echo "=========================================="
echo "Testing Login OTP with New Secure Endpoint"
echo "=========================================="
echo ""

# Configuration
BASE_URL="https://www.apiamtpl.com/MobilAppAPI"
LOGIN_ENDPOINT="${BASE_URL}/api/Auth/Login"
OTP_ENDPOINT="${BASE_URL}/api/Auth/LoginVerifyOTP"

# Test credentials (update these with real test credentials)
IDENTITY_NO="1023657495"
OTP_CODE="9090"  # Default test OTP

echo "📡 Testing Login Endpoint..."
echo "Endpoint: $LOGIN_ENDPOINT"
echo ""

# Step 1: Test Login
LOGIN_REQUEST=$(cat <<EOF
{
  "IdentityNo": "$IDENTITY_NO",
  "IpAddress": "1.2.3.4",
  "DeviceId": "test-device-123",
  "FCMId": "test-fcm-id",
  "MobileAppVersion": "1.0.0"
}
EOF
)

echo "Request Body:"
echo "$LOGIN_REQUEST" | jq '.'
echo ""

LOGIN_RESPONSE=$(curl -s -X POST "$LOGIN_ENDPOINT" \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d "$LOGIN_REQUEST")

echo "Response:"
echo "$LOGIN_RESPONSE" | jq '.'
echo ""

# Extract RegNo from login response
REG_NO=$(echo "$LOGIN_RESPONSE" | jq -r '.RegNo // empty')

if [ -z "$REG_NO" ] || [ "$REG_NO" == "null" ]; then
  echo "❌ Login failed - Could not extract RegNo"
  echo "Response: $LOGIN_RESPONSE"
  exit 1
fi

echo "✅ Login successful!"
echo "📋 Registration Number: $REG_NO"
echo ""

# Step 2: Test OTP Verification
echo "📡 Testing OTP Verification Endpoint..."
echo "Endpoint: $OTP_ENDPOINT"
echo ""

OTP_REQUEST=$(cat <<EOF
{
  "RegNo": "$REG_NO",
  "OTP": "$OTP_CODE",
  "ReqType": "Login"
}
EOF
)

echo "Request Body:"
echo "$OTP_REQUEST" | jq '.'
echo ""

OTP_RESPONSE=$(curl -s -X POST "$OTP_ENDPOINT" \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d "$OTP_REQUEST")

echo "Response:"
echo "$OTP_RESPONSE" | jq '.'
echo ""

# Check if OTP verification was successful
STATUS_CODE=$(echo "$OTP_RESPONSE" | jq -r '.St.StatusCode // empty')

if [ "$STATUS_CODE" == "S" ]; then
  echo "✅ OTP Verification successful!"
  TOKEN=$(echo "$OTP_RESPONSE" | jq -r '.Token // empty')
  if [ ! -z "$TOKEN" ] && [ "$TOKEN" != "null" ]; then
    echo "🔐 Token received: ${TOKEN:0:20}..."
  fi
  echo ""
  echo "=========================================="
  echo "✅ All tests passed!"
  echo "=========================================="
else
  STATUS_DESC=$(echo "$OTP_RESPONSE" | jq -r '.St.StatusDesc // "Unknown error"')
  echo "❌ OTP Verification failed!"
  echo "Error: $STATUS_DESC"
  echo ""
  echo "=========================================="
  echo "❌ Test failed!"
  echo "=========================================="
  exit 1
fi

