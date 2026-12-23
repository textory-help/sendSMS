#!/usr/bin/env bash
# Send a KakaoTalk AlimTalk message (Korea only).
#
# - senderKey and templateCode must be registered in your Textory account
#   (Settings -> Kakao Channel).
# - "contents" is the approved template body with every #{variable} filled in.
#   It must match the template exactly (line breaks included).
# - Do not send "buttons": the buttons registered on the template are attached automatically.
#
#   export TEXTORY_API_KEY=sk_live_...
#   export TEXTORY_KAKAO_SENDER_KEY=...        # your channel's sender key
#   export TEXTORY_KAKAO_TEMPLATE_CODE=...     # approved template code
#   ./send-kakao.sh 01012345678

set -euo pipefail

: "${TEXTORY_API_KEY:?export TEXTORY_API_KEY=sk_live_...}"
: "${TEXTORY_KAKAO_SENDER_KEY:?export TEXTORY_KAKAO_SENDER_KEY=...}"
: "${TEXTORY_KAKAO_TEMPLATE_CODE:?export TEXTORY_KAKAO_TEMPLATE_CODE=...}"
TO="${1:?usage: ./send-kakao.sh <recipient phone number>}"

# Template body (as approved):
#   [Alice Shop]
#   주문 #{주문번호} 상품이 출고되었습니다.
#   택배사: #{택배사}
CONTENTS='[Alice Shop]\n주문 A-1234 상품이 출고되었습니다.\n택배사: CJ대한통운'

curl -sS -X POST https://openapi.textory.io/openapi/v1/messages/kakao \
  -H "Authorization: Bearer ${TEXTORY_API_KEY}" \
  -H "Content-Type: application/json" \
  -d '{
    "senderKey": "'"${TEXTORY_KAKAO_SENDER_KEY}"'",
    "templateCode": "'"${TEXTORY_KAKAO_TEMPLATE_CODE}"'",
    "recipients": [ { "phoneNumber": "'"${TO}"'" } ],
    "contents": "'"${CONTENTS}"'",
    "clientId": "'"$(uuidgen)"'"
  }'
echo

# 200 = accepted (not yet delivered). Check the result a minute later:
#   curl -sS https://openapi.textory.io/openapi/v1/messages/<messageId> \
#     -H "Authorization: Bearer ${TEXTORY_API_KEY}"
# recipients[].status: delivered | failed (errorMessage carries Kakao's result code) | sending | queued
