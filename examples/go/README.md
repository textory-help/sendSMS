# Go example

Single-file, zero third-party dependencies. Requires Go ≥ 1.20.

```bash
cd examples/go
export TEXTORY_API_KEY=sk_live_xxxxxxxxxxxxxxxxxxxxxx
go run send_phone.go
```

MMS (image) — upload + send via web gateway:

```bash
export TEXTORY_SENDER=+821098765432
go run send_mms.go ./photo.jpg
```

KakaoTalk AlimTalk (Korea only):

```bash
export TEXTORY_KAKAO_SENDER_KEY=...      # your Kakao channel's sender key (Textory → Settings → Kakao Channel)
export TEXTORY_KAKAO_TEMPLATE_CODE=...   # an approved template code
go run send_kakao.go 01012345678
```

KakaoTalk AlimTalk (Korea only) — `contents` must be the approved template body with every
`#{variable}` filled in. Do not send `buttons`; the template's buttons are attached automatically.
See [docs/kakao-send.md](../../docs/kakao-send.md).
