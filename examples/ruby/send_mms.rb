#!/usr/bin/env ruby
# Send an MMS (image) via the Web channel — two steps: upload -> send.
#   TEXTORY_API_KEY=sk_live_... TEXTORY_SENDER=+821098765432 ruby send_mms.rb ./photo.jpg
#
# JPG only, max 3 files, combined <= 1 MB. contentsType auto-detects to "mms".

require 'json'
require 'net/http'
require 'securerandom'
require 'uri'

api_key = ENV['TEXTORY_API_KEY']
sender  = ENV['TEXTORY_SENDER']
abort 'Set TEXTORY_API_KEY and TEXTORY_SENDER.' if api_key.to_s.empty? || sender.to_s.empty?
image = ARGV[0] || './photo.jpg'

# 1) Upload the JPG via multipart/form-data -> textory-hosted url.
upload_uri = URI('https://openapi.textory.io/openapi/v1/attachments')
upload_req = Net::HTTP::Post.new(upload_uri, 'Authorization' => "Bearer #{api_key}")
form = [['file', File.open(image), { filename: File.basename(image), content_type: 'image/jpeg' }]]
upload_req.set_form(form, 'multipart/form-data')

upload_resp = Net::HTTP.start(upload_uri.host, upload_uri.port, use_ssl: true, read_timeout: 30) do |http|
  http.request(upload_req)
end
if upload_resp.code.to_i >= 400
  warn "❌ upload HTTP #{upload_resp.code}\n#{upload_resp.body}"
  exit 1
end
url = JSON.parse(upload_resp.body).dig('data', 'attachments', 0, 'url')
if url.nil? || url.empty?
  warn "❌ no url in response: #{upload_resp.body}"
  exit 1
end
puts "📎 Uploaded: #{url}"

# 2) Send the MMS. `title` is recommended for MMS. contentsType auto -> "mms".
uri = URI('https://openapi.textory.io/openapi/v1/messages/web')
req = Net::HTTP::Post.new(uri, 'Content-Type' => 'application/json',
                               'Authorization' => "Bearer #{api_key}")
req.body = {
  clientId: SecureRandom.uuid,
  sender: sender,
  title: '배송 안내',
  contents: '주문하신 상품이 발송되었습니다. 이미지를 확인해 주세요.',
  recipients: [{ phoneNumber: '+821012345678' }],
  attachments: [{ url: url }]
}.to_json

resp = Net::HTTP.start(uri.host, uri.port, use_ssl: true, read_timeout: 30) { |http| http.request(req) }
if resp.code.to_i >= 400 && resp.code.to_i != 409
  warn "❌ HTTP #{resp.code}\n#{resp.body}"
  exit 1
end
puts "✅ #{resp.body}"
