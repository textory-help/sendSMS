# KakaoTalk AlimTalk — `POST /openapi/v1/messages/kakao`

**🇰🇷 Korea only.**

KakaoTalk AlimTalk is a branded, informational message channel inside the Kakao messenger app.
Every message must follow a template that Kakao has reviewed and approved.

## Prerequisites

1. **Kakao Business Channel** registered on [Kakao Business Center](https://business.kakao.com).
2. **Sender Key (`senderKey`)** for that channel, registered in your Textory account
   ([https://www.textory.io](https://www.textory.io) → **Settings → Kakao Channel**).
3. **Approved templates** registered in your Textory account (same screen). Each template has a
   template code (`templateCode`), a body with `#{variable}` placeholders, and optionally buttons.
4. **`kakao_send` permission** on your Textory API key.
5. **Sufficient credits** — each accepted recipient is charged at your AlimTalk rate.

## Request

```
POST /openapi/v1/messages/kakao
Authorization: Bearer sk_live_xxx
Content-Type: application/json
```

| Field | Required | Notes |
|---|---|---|
| `senderKey` | ✅ | Sender key of your Kakao channel (as registered in Textory) |
| `templateCode` | ✅ | Code of an approved template registered in Textory |
| `recipients[]` | ✅ | `[{ "phoneNumber": "+8210..." }]` — Korean numbers only, up to the per-request limit |
| `contents` | ✅ | **The final message text** — the approved template body with every `#{variable}` replaced by its value. It must match the template exactly (line breaks and spaces included). |
| `buttons[]` | ❌ | Leave this out: the buttons registered on the template are attached automatically. If you do send `buttons`, they must match the template exactly (same type, name and links). |
| `reservedAt` | ❌ | ISO 8601 — schedule delivery |
| `clientId` | recommended | Idempotency key |

- One request = one `contents`. For personalised text (different `#{variable}` values per
  person), send one request per recipient.
- The template must be the one registered for that `senderKey` in your Textory account.

## Example

```bash
curl -X POST https://openapi.textory.io/openapi/v1/messages/kakao \
  -H "Authorization: Bearer $TEXTORY_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "senderKey": "'"$TEXTORY_KAKAO_SENDER_KEY"'",
    "templateCode": "ORDER_SHIPPED",
    "recipients": [ { "phoneNumber": "+821012345678" } ],
    "contents": "[Alice Shop]\n주문 A-1234 상품이 출고되었습니다.\n택배사: CJ대한통운",
    "clientId": "'"$(uuidgen)"'"
  }'
```

Here the approved template body is:

```
[Alice Shop]
주문 #{주문번호} 상품이 출고되었습니다.
택배사: #{택배사}
```

Response (`200`) means the message was **accepted**, not delivered:

```json
{ "success": true, "data": { "messageId": "6b2b...", "status": "queued", "acceptedCount": 1, "rejectedCount": 0 } }
```

## Checking the result

AlimTalk is delivered asynchronously. Poll `GET /openapi/v1/messages/{messageId}` after a minute or two:

```json
{
  "recipients": [
    { "phoneNumber": "01012345678", "status": "failed", "deliveredAt": null,
      "errorMessage": "알림톡 발송 실패 (코드 3016)" }
  ]
}
```

| `status` | Meaning |
|---|---|
| `queued` / `sending` | Not finished yet |
| `delivered` | Delivered to KakaoTalk |
| `failed` | Kakao rejected it — `errorMessage` carries Kakao's result code |

### Common reasons for `failed`

- `contents` does not match the approved template (a variable left as `#{...}`, a changed word,
  an extra/missing line break).
- Buttons do not match the template (only when you send `buttons` yourself — omit it instead).
- Wrong `templateCode` for this `senderKey`, or the template is not approved.
- The recipient does not use KakaoTalk or has blocked the channel.

Credits are charged when the message is accepted. If a send fails, contact
help@textory.io with the `messageId`.

## Template approval tips

- Keep variables minimal; Kakao rejects templates with too many.
- Marketing content is not allowed in AlimTalk (informational messages only).
- An approved template cannot be edited — register a new one and switch the `templateCode`.

## Links

- [Kakao AlimTalk documentation (Korean)](https://kakaobusiness.gitbook.io/main/ad/bizmessage/notice-friend)
- [Textory Kakao channel setup](https://www.textory.io/setting-kakao)
- Sample code: [`examples/`](../examples) — `send-kakao` in every language
