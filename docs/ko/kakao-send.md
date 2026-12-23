# 카카오 알림톡 — `POST /openapi/v1/messages/kakao`

**🇰🇷 한국 전용.**

카카오 알림톡은 카카오톡 앱 안에서 받는 정보성 메시지입니다. 모든 메시지는 카카오가 심사 · 승인한 템플릿을 따라야 합니다.

## 준비

1. [카카오 비즈니스 센터](https://business.kakao.com)에 등록된 **카카오톡 채널**
2. 그 채널의 **발신 프로필 키(`senderKey`)** — Textory 에 등록([https://www.textory.io](https://www.textory.io) → **설정 → 카카오 채널**)
3. Textory 에 등록된 **승인 템플릿**(같은 화면). 템플릿마다 템플릿 코드(`templateCode`), `#{변수}` 가 들어간 본문, (있으면) 버튼이 있습니다.
4. Textory API 키에 **`kakao_send` 권한**
5. **충분한 크레딧** — 접수된 수신자마다 알림톡 단가가 차감됩니다.

## 요청

```
POST /openapi/v1/messages/kakao
Authorization: Bearer sk_live_xxx
Content-Type: application/json
```

| 필드 | 필수 | 설명 |
|---|---|---|
| `senderKey` | ✅ | Textory 에 등록한 카카오 채널의 발신 프로필 키 |
| `templateCode` | ✅ | Textory 에 등록된 승인 템플릿 코드 |
| `recipients[]` | ✅ | `[{ "phoneNumber": "010..." }]` — 한국 번호만 |
| `contents` | ✅ | **실제로 보낼 최종 문구** — 승인 템플릿 본문의 `#{변수}` 를 모두 값으로 바꾼 것. 줄바꿈 · 띄어쓰기까지 템플릿과 **똑같아야** 합니다. |
| `buttons[]` | ❌ | **보내지 마세요.** 템플릿에 등록된 버튼이 자동으로 붙습니다. 직접 보내면 템플릿 버튼과 종류 · 이름 · 링크가 정확히 같아야 합니다. |
| `reservedAt` | ❌ | ISO 8601 — 예약 발송 |
| `clientId` | 권장 | 중복 방지 키 |

- 요청 1건 = 문구(`contents`) 1개입니다. 사람마다 `#{변수}` 값이 다르면 수신자별로 따로 요청하세요.
- 템플릿은 그 `senderKey` 로 Textory 에 등록된 것이어야 합니다.

## 예제

```bash
curl -X POST https://openapi.textory.io/openapi/v1/messages/kakao \
  -H "Authorization: Bearer $TEXTORY_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "senderKey": "'"$TEXTORY_KAKAO_SENDER_KEY"'",
    "templateCode": "ORDER_SHIPPED",
    "recipients": [ { "phoneNumber": "01012345678" } ],
    "contents": "[Alice Shop]\n주문 A-1234 상품이 출고되었습니다.\n택배사: CJ대한통운",
    "clientId": "'"$(uuidgen)"'"
  }'
```

이때 승인 템플릿 본문은 아래와 같습니다.

```
[Alice Shop]
주문 #{주문번호} 상품이 출고되었습니다.
택배사: #{택배사}
```

응답 `200` 은 **접수**되었다는 뜻이지 도착했다는 뜻이 아닙니다.

```json
{ "success": true, "data": { "messageId": "6b2b...", "status": "queued", "acceptedCount": 1, "rejectedCount": 0 } }
```

## 결과 확인

알림톡은 비동기로 발송됩니다. 1~2분 뒤 `GET /openapi/v1/messages/{messageId}` 로 확인하세요.

```json
{
  "recipients": [
    { "phoneNumber": "01012345678", "status": "failed", "deliveredAt": null,
      "errorMessage": "알림톡 발송 실패 (코드 3016)" }
  ]
}
```

| `status` | 뜻 |
|---|---|
| `queued` / `sending` | 아직 끝나지 않음 |
| `delivered` | 카카오톡으로 도착 |
| `failed` | 카카오가 거절 — `errorMessage` 에 카카오 결과 코드 |

### `failed` 의 흔한 원인

- `contents` 가 승인 템플릿과 다름(`#{...}` 가 그대로 남음 · 낱말 변경 · 줄바꿈 차이)
- 버튼이 템플릿과 다름(직접 `buttons` 를 보냈을 때만 — 빼고 보내세요)
- 그 `senderKey` 의 템플릿 코드가 아니거나, 승인되지 않은 템플릿
- 수신자가 카카오톡을 쓰지 않거나 채널을 차단함

크레딧은 접수 시점에 차감됩니다. 발송 실패 건은 `messageId` 와 함께 help@textory.io 로 문의해 주세요.

## 템플릿 승인 팁

- 변수는 꼭 필요한 만큼만 쓰세요. 변수가 너무 많으면 반려됩니다.
- 광고성 내용은 알림톡으로 보낼 수 없습니다(정보성만).
- 승인된 템플릿은 고칠 수 없습니다 — 새로 등록하고 `templateCode` 를 바꾸세요.

## 링크

- [카카오 알림톡 공식 문서](https://kakaobusiness.gitbook.io/main/ad/bizmessage/notice-friend)
- [Textory 카카오 채널 설정](https://www.textory.io/setting-kakao)
- 예제 코드: [`examples/`](../../examples) — 언어마다 `send-kakao`
