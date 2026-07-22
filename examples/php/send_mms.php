<?php
// Send an MMS (image) via the Web channel — two steps: upload -> send.
//   TEXTORY_API_KEY=sk_live_... TEXTORY_SENDER=+821098765432 php send_mms.php ./photo.jpg
//
// JPG only, max 3 files, combined <= 1 MB. contentsType auto-detects to "mms".

declare(strict_types=1);

$apiKey = getenv('TEXTORY_API_KEY');
$sender = getenv('TEXTORY_SENDER');
if (!$apiKey || !$sender) {
    fwrite(STDERR, "Set TEXTORY_API_KEY and TEXTORY_SENDER.\n");
    exit(1);
}
$image = $argv[1] ?? './photo.jpg';

// 1) Upload the JPG via multipart/form-data -> textory-hosted url.
$ch = curl_init('https://openapi.textory.io/openapi/v1/attachments');
curl_setopt_array($ch, [
    CURLOPT_POST           => true,
    CURLOPT_POSTFIELDS     => ['file' => new CURLFile($image, 'image/jpeg', basename($image))],
    CURLOPT_RETURNTRANSFER => true,
    CURLOPT_HTTPHEADER     => ['Authorization: Bearer ' . $apiKey], // curl sets multipart boundary
    CURLOPT_TIMEOUT        => 30,
]);
$uploadRes = curl_exec($ch);
$uploadStatus = curl_getinfo($ch, CURLINFO_HTTP_CODE);
curl_close($ch);

if ($uploadStatus >= 400) {
    fwrite(STDERR, "❌ upload HTTP $uploadStatus\n$uploadRes\n");
    exit(1);
}
$url = json_decode($uploadRes, true)['data']['attachments'][0]['url'] ?? null;
if (!$url) {
    fwrite(STDERR, "❌ no url in response: $uploadRes\n");
    exit(1);
}
echo "📎 Uploaded: $url\n";

// 2) Send the MMS. `title` is recommended for MMS. contentsType auto -> "mms".
$payload = [
    'clientId'    => vsprintf('%s%s-%s-%s-%s-%s%s%s', str_split(bin2hex(random_bytes(16)), 4)),
    'sender'      => $sender,
    'title'       => '배송 안내',
    'contents'    => '주문하신 상품이 발송되었습니다. 이미지를 확인해 주세요.',
    'recipients'  => [['phoneNumber' => '+821012345678']],
    'attachments' => [['url' => $url]],
];

$ch = curl_init('https://openapi.textory.io/openapi/v1/messages/web');
curl_setopt_array($ch, [
    CURLOPT_POST           => true,
    CURLOPT_POSTFIELDS     => json_encode($payload, JSON_UNESCAPED_UNICODE),
    CURLOPT_RETURNTRANSFER => true,
    CURLOPT_HTTPHEADER     => [
        'Authorization: Bearer ' . $apiKey,
        'Content-Type: application/json',
    ],
    CURLOPT_TIMEOUT        => 30,
]);
$response = curl_exec($ch);
$status   = curl_getinfo($ch, CURLINFO_HTTP_CODE);
curl_close($ch);

if ($status >= 400 && $status !== 409) {
    fwrite(STDERR, "❌ HTTP $status\n$response\n");
    exit(1);
}
echo "✅ $response\n";
