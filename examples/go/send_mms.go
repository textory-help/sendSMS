// Send an MMS (image) via the Web channel — two steps: upload -> send.
//   export TEXTORY_API_KEY=sk_live_...
//   export TEXTORY_SENDER=+821098765432
//   go run send_mms.go ./photo.jpg
//
// JPG only, max 3 files, combined <= 1 MB. contentsType auto-detects to "mms".
package main

import (
	"bytes"
	"crypto/rand"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"io"
	"mime/multipart"
	"net/http"
	"os"
	"path/filepath"
	"time"
)

const mmsBaseURL = "https://openapi.textory.io"

func uuid4() string {
	b := make([]byte, 16)
	_, _ = rand.Read(b)
	b[6] = (b[6] & 0x0f) | 0x40
	b[8] = (b[8] & 0x3f) | 0x80
	s := hex.EncodeToString(b)
	return fmt.Sprintf("%s-%s-%s-%s-%s", s[0:8], s[8:12], s[12:16], s[16:20], s[20:32])
}

// uploadAttachment posts a JPG via multipart/form-data and returns its textory-hosted url.
func uploadAttachment(apiKey, path string) (string, error) {
	f, err := os.Open(path)
	if err != nil {
		return "", err
	}
	defer f.Close()

	var buf bytes.Buffer
	mw := multipart.NewWriter(&buf)
	part, err := mw.CreateFormFile("file", filepath.Base(path))
	if err != nil {
		return "", err
	}
	if _, err = io.Copy(part, f); err != nil {
		return "", err
	}
	mw.Close()

	req, _ := http.NewRequest("POST", mmsBaseURL+"/openapi/v1/attachments", &buf)
	req.Header.Set("Authorization", "Bearer "+apiKey)
	req.Header.Set("Content-Type", mw.FormDataContentType()) // sets the multipart boundary

	resp, err := (&http.Client{Timeout: 30 * time.Second}).Do(req)
	if err != nil {
		return "", err
	}
	defer resp.Body.Close()
	body, _ := io.ReadAll(resp.Body)
	if resp.StatusCode >= 400 {
		return "", fmt.Errorf("upload HTTP %d: %s", resp.StatusCode, body)
	}

	var parsed struct {
		Data struct {
			Attachments []struct {
				URL string `json:"url"`
			} `json:"attachments"`
		} `json:"data"`
	}
	if err = json.Unmarshal(body, &parsed); err != nil || len(parsed.Data.Attachments) == 0 {
		return "", fmt.Errorf("no url in response: %s", body)
	}
	return parsed.Data.Attachments[0].URL, nil
}

func main() {
	apiKey := os.Getenv("TEXTORY_API_KEY")
	sender := os.Getenv("TEXTORY_SENDER")
	if apiKey == "" || sender == "" {
		fmt.Fprintln(os.Stderr, "Set TEXTORY_API_KEY and TEXTORY_SENDER.")
		os.Exit(1)
	}
	image := "./photo.jpg"
	if len(os.Args) > 1 {
		image = os.Args[1]
	}

	url, err := uploadAttachment(apiKey, image)
	if err != nil {
		fmt.Fprintln(os.Stderr, "❌ upload:", err)
		os.Exit(1)
	}
	fmt.Println("📎 Uploaded:", url)

	payload := map[string]any{
		"clientId":    uuid4(),
		"sender":      sender,
		"title":       "배송 안내",
		"contents":    "주문하신 상품이 발송되었습니다. 이미지를 확인해 주세요.",
		"recipients":  []map[string]string{{"phoneNumber": "+821012345678"}},
		"attachments": []map[string]string{{"url": url}},
	}
	body, _ := json.Marshal(payload)

	req, _ := http.NewRequest("POST", mmsBaseURL+"/openapi/v1/messages/web", bytes.NewReader(body))
	req.Header.Set("Authorization", "Bearer "+apiKey)
	req.Header.Set("Content-Type", "application/json")

	resp, err := (&http.Client{Timeout: 30 * time.Second}).Do(req)
	if err != nil {
		fmt.Fprintln(os.Stderr, "❌ network:", err)
		os.Exit(1)
	}
	defer resp.Body.Close()
	respBody, _ := io.ReadAll(resp.Body)
	if resp.StatusCode >= 400 && resp.StatusCode != 409 {
		fmt.Fprintf(os.Stderr, "❌ HTTP %d\n%s\n", resp.StatusCode, respBody)
		os.Exit(1)
	}
	fmt.Println("✅", string(respBody))
}
