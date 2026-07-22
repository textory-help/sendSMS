# Changelog

All notable changes to the Textory Open API and its sample code are documented in this file.

Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). API versioning follows [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added
- Documentation for `/openapi/v1/messages/kakao` (Phase 2, Korea only).
- MMS attachment examples (upload → send) for all languages: cURL (`upload-attachment.sh`, `send-mms.sh`), Node.js (`send-mms.js` + `client.uploadAttachments()`), Python (`send_mms.py` + `upload_attachments()`), Go, PHP, Ruby, Java. Postman: `Upload MMS Attachment` + `Send MMS`.

### Fixed
- Attachment constraints corrected across docs: **JPG only, up to 3 files, combined ≤ 1 MB** (previously stated "3 × 300 KB, JPG/PNG").
- `phone-send.md` / `web-send.md`: `attachments[]` must be uploaded via `POST /openapi/v1/attachments` first — external URLs are rejected (previously implied arbitrary public HTTPS URLs).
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
