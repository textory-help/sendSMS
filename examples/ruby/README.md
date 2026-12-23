# Ruby example

Pure standard library. Requires Ruby ≥ 2.7.

```bash
cd examples/ruby
export TEXTORY_API_KEY=sk_live_xxxxxxxxxxxxxxxxxxxxxx
ruby send_phone.rb
```

MMS (image) — upload + send via web gateway:

```bash
export TEXTORY_SENDER=+821098765432
ruby send_mms.rb ./photo.jpg
```

KakaoTalk AlimTalk (Korea only):

```bash
export TEXTORY_KAKAO_SENDER_KEY=...      # your Kakao channel's sender key (Textory → Settings → Kakao Channel)
export TEXTORY_KAKAO_TEMPLATE_CODE=...   # an approved template code
ruby send_kakao.rb 01012345678
```

KakaoTalk AlimTalk (Korea only) — `contents` must be the approved template body with every
`#{variable}` filled in. Do not send `buttons`; the template's buttons are attached automatically.
See [docs/kakao-send.md](../../docs/kakao-send.md).
