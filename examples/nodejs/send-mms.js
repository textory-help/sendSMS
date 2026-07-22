// Send an MMS (image) through the Web channel — two steps: upload → send.
//   1) POST /openapi/v1/attachments  (multipart, JPG only, <=3 files, <=1 MB total)
//   2) POST /openapi/v1/messages/web (pass the returned url in attachments[])
//
//   export TEXTORY_API_KEY=sk_live_...
//   export TEXTORY_SENDER=+821098765432
//   node send-mms.js ./photo.jpg
//
// Notes:
//   - JPG (image/jpeg) only. PNG/GIF are rejected (unsupported_file_type).
//   - contentsType auto-detects to "mms" when attachments are present.
//   - Only URLs returned by /openapi/v1/attachments are accepted (external URLs are rejected).

import { TextoryClient } from './client.js';

const apiKey = process.env.TEXTORY_API_KEY;
const sender = process.env.TEXTORY_SENDER;
const imagePath = process.argv[2] || './photo.jpg';

if (!apiKey || !sender) {
  console.error('Set TEXTORY_API_KEY and TEXTORY_SENDER. Usage: node send-mms.js ./photo.jpg');
  process.exit(1);
}

const tx = new TextoryClient(apiKey);

try {
  // 1) Upload the image → get a textory-hosted url.
  const uploaded = await tx.uploadAttachments([imagePath]);
  const attachments = uploaded.data.attachments.map((a) => ({ url: a.url }));
  console.log('📎 Uploaded:', JSON.stringify(uploaded.data.attachments, null, 2));

  // 2) Send the MMS. `title` is recommended for MMS. contentsType auto → "mms".
  const result = await tx.sendWeb({
    sender,
    title: '배송 안내',
    recipients: [{ phoneNumber: '+821012345678' }],
    contents: '주문하신 상품이 발송되었습니다. 이미지를 확인해 주세요.',
    attachments,
  });

  console.log('✅ Sent MMS:', JSON.stringify(result, null, 2));
} catch (err) {
  if (err.response) {
    console.error(`❌ ${err.response.status}:`, JSON.stringify(err.response.data, null, 2));
  } else {
    console.error('❌ Error:', err.message);
  }
  process.exit(1);
}
