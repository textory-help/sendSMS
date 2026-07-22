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
