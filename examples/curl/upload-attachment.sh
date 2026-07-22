#!/usr/bin/env bash
# Upload 1-3 JPG images for MMS. Returns a textory-hosted url for each file.
# Feed the returned url into the messages/phone or messages/web attachments[] array.
#
#   export TEXTORY_API_KEY=sk_live_...
#   ./upload-attachment.sh photo.jpg [photo2.jpg photo3.jpg]
#
# Constraints: JPG (image/jpeg) only, max 3 files, combined <= 1 MB.

set -euo pipefail

: "${TEXTORY_API_KEY:?export TEXTORY_API_KEY=sk_live_...}"

if [ "$#" -lt 1 ] || [ "$#" -gt 3 ]; then
  echo "Usage: $0 <file1.jpg> [file2.jpg] [file3.jpg]   (1-3 JPG files)" >&2
  exit 1
fi

# Build one -F 'file=@path' flag per image (repeat the same field name for multiple files).
form_args=()
for f in "$@"; do
  form_args+=(-F "file=@${f};type=image/jpeg")
done

curl -sS -X POST https://openapi.textory.io/openapi/v1/attachments \
  -H "Authorization: Bearer ${TEXTORY_API_KEY}" \
  "${form_args[@]}"
# Response: { "success": true, "data": { "attachments": [
#   { "attachmentId": "a1b2...", "url": "https://files.textory.io/images/<uid>/a1b2.jpg",
#     "type": "image/jpeg", "size": 87234, "filename": "photo.jpg" } ], "count": 1, "totalBytes": 87234 } }
