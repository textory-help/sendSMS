# cURL examples

One-liner samples. Export your API key once:

```bash
export TEXTORY_API_KEY=sk_live_xxxxxxxxxxxxxxxxxxxxxx
```

Then run:

```bash
bash send-phone.sh         # global SMS via paired phone
bash send-web.sh           # Korea-only web gateway (requires TEXTORY_SENDER)
bash upload-attachment.sh photo.jpg   # upload a JPG for MMS (returns a hosted url)
bash send-mms.sh photo.jpg # upload + send an MMS image (requires TEXTORY_SENDER, jq)
bash send-kakao.sh 01012345678   # KakaoTalk AlimTalk (requires TEXTORY_KAKAO_SENDER_KEY, TEXTORY_KAKAO_TEMPLATE_CODE)
bash get-balance.sh        # credit balance
bash list-senders.sh       # registered sender numbers
```

KakaoTalk AlimTalk (Korea only) — `contents` must be the approved template body with every
`#{variable}` filled in. Do not send `buttons`; the template's buttons are attached automatically.
See [docs/kakao-send.md](../../docs/kakao-send.md).
