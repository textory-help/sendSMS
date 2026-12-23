# Changelog

All notable changes to the Textory Open API and its sample code are documented in this file.

Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). API versioning follows [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added
- Documentation for `/openapi/v1/messages/kakao` (Korea only).
- KakaoTalk AlimTalk examples for all languages: cURL (`send-kakao.sh`), Node.js (`send-kakao.js`, send → poll result), Python (`send_kakao.py`, send → poll result), Go, PHP, Ruby, Java (`SendKakao`).
- `GET /openapi/v1/messages/{id}`: a failed AlimTalk recipient now carries `errorMessage` = `알림톡 발송 실패 (코드 N)` (Kakao's result code; previously `null`).

### Changed
- AlimTalk: when `buttons` is omitted, the buttons registered on the template are attached automatically. Previously a template with buttons always failed when sent through the Open API without them.
- MMS attachment examples (upload → send) for all languages: cURL (`upload-attachment.sh`, `send-mms.sh`), Node.js (`send-mms.js` + `client.uploadAttachments()`), Python (`send_mms.py` + `upload_attachments()`), Go, PHP, Ruby, Java. Postman: `Upload MMS Attachment` + `Send MMS`.

### Fixed
- `docs/kakao-send.md`: documented the fields the server actually uses. `contents` must be the approved template body with every `#{variable}` filled in (Kakao uses `#{...}`, not `{{...}}`). Removed `recipients[].variables`, `fallbackType` and `fallbackSender`, which the server does not support. Also removed the "Phase 2 / not yet available" banner and added a section on checking the result.
- Attachment constraints corrected across docs: **JPG only, up to 3 files, combined ≤ 1 MB** (previously stated "3 × 300 KB, JPG/PNG").
- Attachment URL rules clarified per channel (verified against the live API): **web** send accepts only textory-hosted URLs from `POST /openapi/v1/attachments` (external URLs → `invalid_attachment`); **phone** send also accepts a public HTTPS image URL (the paired phone fetches it).
- `errors.md`: replaced the non-existent `attachment_too_large` row with the actual codes `unsupported_file_type`, `attachments_too_large`, `too_many_attachments`, `invalid_attachment`.

## [v1.0.0] — 2026-04-20

### Added
- `POST /openapi/v1/messages/phone` — send via paired Textory phone app (any region).
- `POST /openapi/v1/messages/web` — web gateway SMS/LMS/MMS (Korea only, credit-deducted).
- `GET  /openapi/v1/messages/{id}` — retrieve a message and its delivery state.
- `GET  /openapi/v1/senders` — list registered sender numbers.
- `GET  /openapi/v1/account/balance` — current credit balance and monthly usage.
- OpenAPI 3.0 spec (`openapi.yaml`) and Postman collection.
- Language samples: cURL, Node.js, Python, Java, PHP, Go, Ruby.
