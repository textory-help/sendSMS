#!/usr/bin/env bash
# Send an MMS (image) through the Web channel — two steps: upload -> send.
# Requires `jq` to extract the uploaded url.
#
#   export TEXTORY_API_KEY=sk_live_...
#   export TEXTORY_SENDER=+821098765432
#   ./send-mms.sh photo.jpg

set -euo pipefail

: "${TEXTORY_API_KEY:?export TEXTORY_API_KEY=sk_live_...}"
: "${TEXTORY_SENDER:?export TEXTORY_SENDER=+821098765432}"

IMAGE="${1:-photo.jpg}"

# 1) Upload the JPG -> textory-hosted url.
upload_res=$(curl -sS -X POST https://openapi.textory.io/openapi/v1/attachments \
  -H "Authorization: Bearer ${TEXTORY_API_KEY}" \
  -F "file=@${IMAGE};type=image/jpeg")

url=$(printf '%s' "$upload_res" | jq -r '.data.attachments[0].url')
if [ -z "$url" ] || [ "$url" = "null" ]; then
  echo "Upload failed: $upload_res" >&2
  exit 1
fi
echo "Uploaded: $url"

# 2) Send the MMS. `title` is recommended for MMS. contentsType auto -> "mms".
curl -sS -X POST https://openapi.textory.io/openapi/v1/messages/web \
  -H "Authorization: Bearer ${TEXTORY_API_KEY}" \
  -H "Content-Type: application/json" \
  -d '{
    "sender": "'"${TEXTORY_SENDER}"'",
    "title": "배송 안내",
    "recipients": [ { "phoneNumber": "+821012345678" } ],
    "contents": "주문하신 상품이 발송되었습니다. 이미지를 확인해 주세요.",
    "attachments": [ { "url": "'"${url}"'" } ],
    "clientId": "'"$(uuidgen)"'"
  }'
