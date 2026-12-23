package io.textory.examples;

import com.fasterxml.jackson.databind.ObjectMapper;
import okhttp3.*;

import java.util.List;
import java.util.Map;
import java.util.UUID;

/**
 * Send a KakaoTalk AlimTalk message (Korea only).
 *
 * <pre>
 *   export TEXTORY_API_KEY=sk_live_...
 *   export TEXTORY_KAKAO_SENDER_KEY=...       # registered in Textory (Settings -> Kakao Channel)
 *   export TEXTORY_KAKAO_TEMPLATE_CODE=...    # approved template code
 *   mvn exec:java -Dexec.mainClass=io.textory.examples.SendKakao -Dexec.args="01012345678"
 * </pre>
 *
 * <ul>
 *   <li>"contents" = the approved template body with every #{variable} filled in (must match exactly).</li>
 *   <li>Do not send "buttons": the template's registered buttons are attached automatically.</li>
 *   <li>200 = accepted. Check delivery later with GET /openapi/v1/messages/{messageId}.</li>
 * </ul>
 */
public class SendKakao {

  private static final String BASE_URL = "https://openapi.textory.io";
  private static final MediaType JSON = MediaType.get("application/json; charset=utf-8");

  public static void main(String[] args) throws Exception {
    String apiKey = System.getenv("TEXTORY_API_KEY");
    String senderKey = System.getenv("TEXTORY_KAKAO_SENDER_KEY");
    String templateCode = System.getenv("TEXTORY_KAKAO_TEMPLATE_CODE");
    if (isBlank(apiKey) || isBlank(senderKey) || isBlank(templateCode) || args.length < 1) {
      System.err.println("Set TEXTORY_API_KEY, TEXTORY_KAKAO_SENDER_KEY, TEXTORY_KAKAO_TEMPLATE_CODE and pass a recipient number.");
      System.exit(1);
    }

    // Template body (as approved):
    //   [Alice Shop]
    //   주문 #{주문번호} 상품이 출고되었습니다.
    //   택배사: #{택배사}
    String contents = String.format("[Alice Shop]\n주문 %s 상품이 출고되었습니다.\n택배사: %s", "A-1234", "CJ대한통운");

    ObjectMapper mapper = new ObjectMapper();
    String body = mapper.writeValueAsString(Map.of(
        "clientId", UUID.randomUUID().toString(),
        "senderKey", senderKey,
        "templateCode", templateCode,
        "contents", contents,
        "recipients", List.of(Map.of("phoneNumber", args[0]))
    ));

    OkHttpClient client = new OkHttpClient();
    Request request = new Request.Builder()
        .url(BASE_URL + "/openapi/v1/messages/kakao")
        .header("Authorization", "Bearer " + apiKey)
        .post(RequestBody.create(body, JSON))
        .build();

    try (Response response = client.newCall(request).execute()) {
      String responseBody = response.body() == null ? "" : response.body().string();
      if (!response.isSuccessful() && response.code() != 409) {
        System.err.println("HTTP " + response.code() + ": " + responseBody);
        System.exit(1);
      }
      System.out.println("accepted: " + responseBody);
    }
  }

  private static boolean isBlank(String s) {
    return s == null || s.isBlank();
  }
}
