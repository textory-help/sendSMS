"""Send an MMS (image) through the Web channel — two steps: upload -> send.

  1) POST /openapi/v1/attachments   (multipart, JPG only, <=3 files, <=1 MB total)
  2) POST /openapi/v1/messages/web  (pass the returned url in attachments[])

Usage:
    export TEXTORY_API_KEY=sk_live_...
    export TEXTORY_SENDER=+821098765432
    python send_mms.py ./photo.jpg

Notes:
  - JPG (image/jpeg) only. PNG/GIF are rejected (unsupported_file_type).
  - contentsType auto-detects to "mms" when attachments are present.
  - Only URLs returned by /openapi/v1/attachments are accepted.
"""
import os
import sys

from textory_client import TextoryClient, TextoryError


def main() -> int:
    sender = os.environ.get("TEXTORY_SENDER")
    if not os.environ.get("TEXTORY_API_KEY") or not sender:
        print("Set TEXTORY_API_KEY and TEXTORY_SENDER.", file=sys.stderr)
        return 1

    image_path = sys.argv[1] if len(sys.argv) > 1 else "./photo.jpg"
    tx = TextoryClient()

    try:
        # 1) Upload the image -> textory-hosted url.
        uploaded = tx.upload_attachments(image_path)
        attachments = [{"url": a["url"]} for a in uploaded["data"]["attachments"]]
        print("Uploaded:", uploaded["data"]["attachments"])

        # 2) Send the MMS. title is recommended for MMS. contentsType auto -> "mms".
        result = tx.send_web(
            sender=sender,
            title="배송 안내",
            recipients=[{"phoneNumber": "+821012345678"}],
            contents="주문하신 상품이 발송되었습니다. 이미지를 확인해 주세요.",
            attachments=attachments,
        )
        print("Sent MMS:", result)
        return 0
    except TextoryError as e:
        print(f"Error {e.status} {e.code}: {e.message}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
