#!/bin/bash

# -------------------------
# Configuration
# -------------------------
BASE_URL="http://localhost:8083"
EMAIL="ec@referendum.gov.sr"
PASSWORD="Shangrilavote&2025@"

# -------------------------
# 1. Login and get JWT token
# -------------------------
echo "Logging in..."
LOGIN_RESPONSE=$(curl -s -X POST "$BASE_URL/Voter/login" \
  -H "Content-Type: application/json" \
  -d "{\"VoterEmail\":\"$EMAIL\",\"Password\":\"$PASSWORD\"}")

# Extract token using jq 
TOKEN=$(echo "$LOGIN_RESPONSE" | jq -r '.token')

if [ "$TOKEN" == "null" ] || [ -z "$TOKEN" ]; then
  echo "Login failed. Response:"
  echo "$LOGIN_RESPONSE"
  exit 1
fi

echo "Login successful. JWT token acquired."

# -------------------------
# 2. MSLR 2.1: Get open referendums
# -------------------------
echo "Fetching open referendums (MSLR 2.1)..."
MSLR2_1_RESPONSE=$(curl -s -X GET "$BASE_URL/mslr/referendums?status=open" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Accept: application/json")

echo "MSLR 2.1 Response:"
echo "$MSLR2_1_RESPONSE" | jq

# -------------------------
# 3. MSLR 2.2: Get first referendum by ID
# -------------------------
# Extract first referendum ID
FIRST_ID=$(echo "$MSLR2_1_RESPONSE" | jq -r '.referendums[0].referendum_id')

if [ -z "$FIRST_ID" ] || [ "$FIRST_ID" == "null" ]; then
  echo "No referendums found for MSLR 2.2 test."
  exit 0
fi

echo "Fetching referendum ID $FIRST_ID (MSLR 2.2)..."
MSLR2_2_RESPONSE=$(curl -s -X GET "$BASE_URL/mslr/referendum/$FIRST_ID" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Accept: application/json")

echo "MSLR 2.2 Response:"
echo "$MSLR2_2_RESPONSE" | jq
