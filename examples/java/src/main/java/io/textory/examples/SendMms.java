package io.textory.examples;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import okhttp3.*;

import java.io.File;
import java.util.List;
import java.util.Map;
import java.util.UUID;

/**
 * Send an MMS (image) via the Web channel — two steps: upload -> send.
 *   export TEXTORY_API_KEY=sk_live_...
 *   export TEXTORY_SENDER=+821098765432
 *   ... run with an image path arg, e.g. photo.jpg
 *
 * JPG only, max 3 files, combined <= 1 MB. contentsType auto-detects to "mms".
 */
public class SendMms {

  private static final String BASE_URL = "https://openapi.textory.io";
  private static final MediaType JSON = MediaType.get("application/json; charset=utf-8");
  private static final MediaType JPEG = MediaType.get("image/jpeg");

  public static void main(String[] args) throws Exception {
    String apiKey = System.getenv("TEXTORY_API_KEY");
    String sender = System.getenv("TEXTORY_SENDER");
    if (apiKey == null || apiKey.isBlank() || sender == null || sender.isBlank()) {
      System.err.println("Set TEXTORY_API_KEY and TEXTORY_SENDER.");
      System.exit(1);
    }
    String imagePath = args.length > 0 ? args[0] : "./photo.jpg";

    ObjectMapper mapper = new ObjectMapper();
    OkHttpClient client = new OkHttpClient();

    // 1) Upload the JPG via multipart/form-data -> textory-hosted url.
    File image = new File(imagePath);
    RequestBody multipart = new MultipartBody.Builder()
        .setType(MultipartBody.FORM)
        .addFormDataPart("file", image.getName(), RequestBody.create(image, JPEG))
        .build();
    Request uploadReq = new Request.Builder()
        .url(BASE_URL + "/openapi/v1/attachments")
        .header("Authorization", "Bearer " + apiKey)
        .post(multipart)
        .build();

    String url;
    try (Response resp = client.newCall(uploadReq).execute()) {
      String respBody = resp.body() == null ? "" : resp.body().string();
      if (!resp.isSuccessful()) {
        System.err.println("❌ upload " + resp.code() + ": " + respBody);
        System.exit(1);
      }
      JsonNode node = mapper.readTree(respBody).path("data").path("attachments").path(0).path("url");
      if (node.isMissingNode() || node.asText().isEmpty()) {
        System.err.println("❌ no url in response: " + respBody);
        System.exit(1);
      }
      url = node.asText();
    }
    System.out.println("📎 Uploaded: " + url);

    // 2) Send the MMS. `title` is recommended for MMS. contentsType auto -> "mms".
    String body = mapper.writeValueAsString(Map.of(
        "clientId", UUID.randomUUID().toString(),
        "sender", sender,
        "title", "배송 안내",
        "contents", "주문하신 상품이 발송되었습니다. 이미지를 확인해 주세요.",
        "recipients", List.of(Map.of("phoneNumber", "+821012345678")),
        "attachments", List.of(Map.of("url", url))
    ));
    Request request = new Request.Builder()
        .url(BASE_URL + "/openapi/v1/messages/web")
        .header("Authorization", "Bearer " + apiKey)
        .post(RequestBody.create(body, JSON))
        .build();

    try (Response response = client.newCall(request).execute()) {
      String responseBody = response.body() == null ? "" : response.body().string();
      if (!response.isSuccessful() && response.code() != 409) {
        System.err.println("❌ " + response.code() + ": " + responseBody);
        System.exit(1);
      }
      System.out.println("✅ " + responseBody);
    }
  }
}
