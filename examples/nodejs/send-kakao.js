// Send a KakaoTalk AlimTalk message (Korea only), then wait for the delivery result.
//
//   export TEXTORY_API_KEY=sk_live_...
//   export TEXTORY_KAKAO_SENDER_KEY=...       # registered in Textory (Settings -> Kakao Channel)
//   export TEXTORY_KAKAO_TEMPLATE_CODE=...    # approved template code
//   node send-kakao.js 01012345678
//
// - `contents` = the approved template body with every #{variable} filled in (must match exactly).
// - Do not send `buttons`: the template's registered buttons are attached automatically.

import { TextoryClient } from './client.js';

const apiKey = process.env.TEXTORY_API_KEY;
const senderKey = process.env.TEXTORY_KAKAO_SENDER_KEY;
const templateCode = process.env.TEXTORY_KAKAO_TEMPLATE_CODE;
const to = process.argv[2];
if (!apiKey || !senderKey || !templateCode || !to) {
  console.error('Set TEXTORY_API_KEY, TEXTORY_KAKAO_SENDER_KEY, TEXTORY_KAKAO_TEMPLATE_CODE and pass a recipient number.');
  process.exit(1);
}

// Template body (as approved):
//   [Alice Shop]
//   주문 #{주문번호} 상품이 출고되었습니다.
//   택배사: #{택배사}
function fillTemplate(vars) {
  return `[Alice Shop]\n주문 ${vars.orderNo} 상품이 출고되었습니다.\n택배사: ${vars.carrier}`;
}

const tx = new TextoryClient(apiKey);
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

try {
  const accepted = await tx.sendKakao({
    senderKey,
    templateCode,
    recipients: [{ phoneNumber: to }],
    contents: fillTemplate({ orderNo: 'A-1234', carrier: 'CJ대한통운' }),
  });
  const messageId = accepted.data && accepted.data.messageId;
  console.log('Accepted:', JSON.stringify(accepted.data));

  // AlimTalk is delivered asynchronously: poll for up to ~3 minutes.
  for (let i = 0; i < 18; i++) {
    await sleep(10_000);
    const msg = await tx.getMessage(messageId);
    const r = msg.data.recipients[0];
    if (r.status === 'delivered' || r.status === 'failed') {
      console.log(`Result: ${r.status}${r.errorMessage ? ` (${r.errorMessage})` : ''}`);
      process.exit(r.status === 'delivered' ? 0 : 2);
    }
  }
  console.log('Still in progress — check again later with getMessage().');
} catch (err) {
  if (err.response) {
    console.error(`ERROR ${err.response.status}:`, JSON.stringify(err.response.data, null, 2));
  } else {
    console.error('Network error:', err.message);
  }
  process.exit(1);
}
