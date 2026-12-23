# PHP example

PHP ≥ 7.4 with the cURL extension.

```bash
cd examples/php
export TEXTORY_API_KEY=sk_live_xxxxxxxxxxxxxxxxxxxxxx
php send_phone.php
```

For web SMS, adapt the URL and body per [docs/web-send.md](../../docs/web-send.md).

MMS (image) — upload + send via web gateway:

```bash
export TEXTORY_SENDER=+821098765432
php send_mms.php ./photo.jpg
```

KakaoTalk AlimTalk (Korea only):

```bash
export TEXTORY_KAKAO_SENDER_KEY=...      # your Kakao channel's sender key (Textory → Settings → Kakao Channel)
export TEXTORY_KAKAO_TEMPLATE_CODE=...   # an approved template code
php send_kakao.php 01012345678
```

KakaoTalk AlimTalk (Korea only) — `contents` must be the approved template body with every
`#{variable}` filled in. Do not send `buttons`; the template's buttons are attached automatically.
See [docs/kakao-send.md](../../docs/kakao-send.md).
