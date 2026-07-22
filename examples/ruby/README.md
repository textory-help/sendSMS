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
