// Send a KakaoTalk AlimTalk message (Korea only).
//   export TEXTORY_API_KEY=sk_live_...
//   export TEXTORY_KAKAO_SENDER_KEY=...       # registered in Textory (Settings -> Kakao Channel)
//   export TEXTORY_KAKAO_TEMPLATE_CODE=...    # approved template code
//   go run send_kakao.go 01012345678
//
// - "contents" = the approved template body with every #{variable} filled in (must match exactly).
// - Do not send "buttons": the template's registered buttons are attached automatically.
// - 200 = accepted. Check delivery later with GET /openapi/v1/messages/{messageId}.
package main

import (
	"bytes"
	"crypto/rand"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"os"
	"time"
)

const baseURL = "https://openapi.textory.io"

func uuidV4() string {
	b := make([]byte, 16)
	_, _ = rand.Read(b)
	b[6] = (b[6] & 0x0f) | 0x40
	b[8] = (b[8] & 0x3f) | 0x80
	s := hex.EncodeToString(b)
	return fmt.Sprintf("%s-%s-%s-%s-%s", s[0:8], s[8:12], s[12:16], s[16:20], s[20:32])
}

func main() {
	apiKey := os.Getenv("TEXTORY_API_KEY")
	senderKey := os.Getenv("TEXTORY_KAKAO_SENDER_KEY")
	templateCode := os.Getenv("TEXTORY_KAKAO_TEMPLATE_CODE")
	if apiKey == "" || senderKey == "" || templateCode == "" || len(os.Args) < 2 {
		fmt.Fprintln(os.Stderr, "set TEXTORY_API_KEY, TEXTORY_KAKAO_SENDER_KEY, TEXTORY_KAKAO_TEMPLATE_CODE and pass a recipient number")
		os.Exit(1)
	}

	// Template body (as approved):
	//   [Alice Shop]
	//   주문 #{주문번호} 상품이 출고되었습니다.
	//   택배사: #{택배사}
	contents := fmt.Sprintf("[Alice Shop]\n주문 %s 상품이 출고되었습니다.\n택배사: %s", "A-1234", "CJ대한통운")

	payload := map[string]any{
		"clientId":     uuidV4(),
		"senderKey":    senderKey,
		"templateCode": templateCode,
		"contents":     contents,
		"recipients":   []map[string]string{{"phoneNumber": os.Args[1]}},
	}
	body, _ := json.Marshal(payload)

	req, _ := http.NewRequest("POST", baseURL+"/openapi/v1/messages/kakao", bytes.NewReader(body))
	req.Header.Set("Authorization", "Bearer "+apiKey)
	req.Header.Set("Content-Type", "application/json")

	client := &http.Client{Timeout: 30 * time.Second}
	resp, err := client.Do(req)
	if err != nil {
		fmt.Fprintln(os.Stderr, "network:", err)
		os.Exit(1)
	}
	defer resp.Body.Close()

	respBody, _ := io.ReadAll(resp.Body)
	if resp.StatusCode >= 400 && resp.StatusCode != 409 {
		fmt.Fprintf(os.Stderr, "HTTP %d\n%s\n", resp.StatusCode, respBody)
		os.Exit(1)
	}
	fmt.Printf("accepted: %s\n", respBody)
}
