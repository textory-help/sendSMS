# Java example (OkHttp)

```bash
cd examples/java
mvn compile
export TEXTORY_API_KEY=sk_live_xxxxxxxxxxxxxxxxxxxxxx
mvn exec:java -Dexec.mainClass=io.textory.examples.SendPhone

# MMS (image): upload + send via web gateway
export TEXTORY_SENDER=+821098765432
mvn exec:java -Dexec.mainClass=io.textory.examples.SendMms -Dexec.args="./photo.jpg"
```

Or build a fat jar:

```bash
mvn package
java -jar target/textory-examples-1.0.jar
```

KakaoTalk AlimTalk (Korea only):

```bash
export TEXTORY_KAKAO_SENDER_KEY=...      # your Kakao channel's sender key (Textory → Settings → Kakao Channel)
export TEXTORY_KAKAO_TEMPLATE_CODE=...   # an approved template code
mvn exec:java -Dexec.mainClass=io.textory.examples.SendKakao -Dexec.args="01012345678"
```

KakaoTalk AlimTalk (Korea only) — `contents` must be the approved template body with every
`#{variable}` filled in. Do not send `buttons`; the template's buttons are attached automatically.
See [docs/kakao-send.md](../../docs/kakao-send.md).
