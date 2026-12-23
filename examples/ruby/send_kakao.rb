#!/usr/bin/env ruby
# Send a KakaoTalk AlimTalk message (Korea only).
#   export TEXTORY_API_KEY=sk_live_...
#   export TEXTORY_KAKAO_SENDER_KEY=...       # registered in Textory (Settings -> Kakao Channel)
#   export TEXTORY_KAKAO_TEMPLATE_CODE=...    # approved template code
#   ruby send_kakao.rb 01012345678
#
# - "contents" = the approved template body with every #{variable} filled in (must match exactly).
# - Do not send "buttons": the template's registered buttons are attached automatically.
# - 200 = accepted. Check delivery later with GET /openapi/v1/messages/{messageId}.

require 'json'
require 'net/http'
require 'securerandom'
require 'uri'

api_key = ENV['TEXTORY_API_KEY']
sender_key = ENV['TEXTORY_KAKAO_SENDER_KEY']
template_code = ENV['TEXTORY_KAKAO_TEMPLATE_CODE']
to = ARGV[0]
if [api_key, sender_key, template_code, to].any? { |v| v.nil? || v.empty? }
  abort 'Set TEXTORY_API_KEY, TEXTORY_KAKAO_SENDER_KEY, TEXTORY_KAKAO_TEMPLATE_CODE and pass a recipient number.'
end

# Template body (as approved):
#   [Alice Shop]
#   주문 #{주문번호} 상품이 출고되었습니다.
#   택배사: #{택배사}
contents = format("[Alice Shop]\n주문 %s 상품이 출고되었습니다.\n택배사: %s", 'A-1234', 'CJ대한통운')

uri = URI('https://openapi.textory.io/openapi/v1/messages/kakao')
req = Net::HTTP::Post.new(uri, 'Content-Type' => 'application/json',
                               'Authorization' => "Bearer #{api_key}")
req.body = {
  clientId: SecureRandom.uuid,
  senderKey: sender_key,
  templateCode: template_code,
  contents: contents,
  recipients: [{ phoneNumber: to }]
}.to_json

resp = Net::HTTP.start(uri.host, uri.port, use_ssl: true, read_timeout: 30) { |http| http.request(req) }

if resp.code.to_i >= 400 && resp.code.to_i != 409
  warn "HTTP #{resp.code}\n#{resp.body}"
  exit 1
end

puts "accepted: #{resp.body}"
