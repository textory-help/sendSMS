<?php
// Send a KakaoTalk AlimTalk message (Korea only).
//   export TEXTORY_API_KEY=sk_live_...
//   export TEXTORY_KAKAO_SENDER_KEY=...       # registered in Textory (Settings -> Kakao Channel)
//   export TEXTORY_KAKAO_TEMPLATE_CODE=...    # approved template code
//   php send_kakao.php 01012345678
//
// - "contents" = the approved template body with every #{variable} filled in (must match exactly).
// - Do not send "buttons": the template's registered buttons are attached automatically.
// - 200 = accepted. Check delivery later with GET /openapi/v1/messages/{messageId}.

declare(strict_types=1);

$apiKey       = getenv('TEXTORY_API_KEY');
$senderKey    = getenv('TEXTORY_KAKAO_SENDER_KEY');
$templateCode = getenv('TEXTORY_KAKAO_TEMPLATE_CODE');
$to           = $argv[1] ?? '';
if (!$apiKey || !$senderKey || !$templateCode || $to === '') {
    fwrite(STDERR, "Set TEXTORY_API_KEY, TEXTORY_KAKAO_SENDER_KEY, TEXTORY_KAKAO_TEMPLATE_CODE and pass a recipient number.\n");
    exit(1);
}

// Template body (as approved):
//   [Alice Shop]
//   주문 #{주문번호} 상품이 출고되었습니다.
//   택배사: #{택배사}
$contents = sprintf("[Alice Shop]\n주문 %s 상품이 출고되었습니다.\n택배사: %s", 'A-1234', 'CJ대한통운');

$payload = [
    'clientId'     => vsprintf('%s%s-%s-%s-%s-%s%s%s', str_split(bin2hex(random_bytes(16)), 4)),
    'senderKey'    => $senderKey,
    'templateCode' => $templateCode,
    'contents'     => $contents,
    'recipients'   => [['phoneNumber' => $to]],
];

$ch = curl_init('https://openapi.textory.io/openapi/v1/messages/kakao');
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
    fwrite(STDERR, "HTTP $status\n$response\n");
    exit(1);
}

echo "accepted: $response\n";
