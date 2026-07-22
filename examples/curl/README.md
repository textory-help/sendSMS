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
bash get-balance.sh        # credit balance
bash list-senders.sh       # registered sender numbers
```
