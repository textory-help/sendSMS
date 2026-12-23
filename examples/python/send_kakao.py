"""Send a KakaoTalk AlimTalk message (Korea only), then wait for the delivery result.

    export TEXTORY_API_KEY=sk_live_...
    export TEXTORY_KAKAO_SENDER_KEY=...       # registered in Textory (Settings -> Kakao Channel)
    export TEXTORY_KAKAO_TEMPLATE_CODE=...    # approved template code
    python send_kakao.py 01012345678

- ``contents`` = the approved template body with every #{variable} filled in (must match exactly).
- Do not send ``buttons``: the template's registered buttons are attached automatically.
"""
import os
import sys
import time

from textory_client import TextoryClient, TextoryError

# Template body (as approved):
#   [Alice Shop]
#   주문 #{주문번호} 상품이 출고되었습니다.
#   택배사: #{택배사}
TEMPLATE = "[Alice Shop]\n주문 {order_no} 상품이 출고되었습니다.\n택배사: {carrier}"


def main() -> int:
    sender_key = os.environ.get("TEXTORY_KAKAO_SENDER_KEY")
    template_code = os.environ.get("TEXTORY_KAKAO_TEMPLATE_CODE")
    if not sender_key or not template_code or len(sys.argv) < 2:
        print("Set TEXTORY_KAKAO_SENDER_KEY, TEXTORY_KAKAO_TEMPLATE_CODE and pass a recipient number.", file=sys.stderr)
        return 1

    tx = TextoryClient()
    try:
        accepted = tx.send_kakao(
            sender_key=sender_key,
            template_code=template_code,
            recipients=[{"phoneNumber": sys.argv[1]}],
            contents=TEMPLATE.format(order_no="A-1234", carrier="CJ대한통운"),
        )
        message_id = accepted["data"]["messageId"]
        print("Accepted:", accepted["data"])

        # AlimTalk is delivered asynchronously: poll for up to ~3 minutes.
        for _ in range(18):
            time.sleep(10)
            r = tx.get_message(message_id)["data"]["recipients"][0]
            if r["status"] in ("delivered", "failed"):
                reason = f" ({r['errorMessage']})" if r.get("errorMessage") else ""
                print(f"Result: {r['status']}{reason}")
                return 0 if r["status"] == "delivered" else 2
        print("Still in progress — check again later with get_message().")
        return 0
    except TextoryError as err:
        print(f"ERROR {err.status} {err.code}: {err.message}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
