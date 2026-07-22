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
