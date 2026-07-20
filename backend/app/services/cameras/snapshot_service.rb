require "net/http"
require "uri"

module Cameras
  class SnapshotService
    class Unavailable < StandardError; end

    def self.call(rtsp_url:)
      new(rtsp_url: rtsp_url).call
    end

    def initialize(rtsp_url:)
      @rtsp_url = rtsp_url
      @base_url = ENV.fetch("DETECTION_SNAPSHOT_URL", "http://localhost:5050")
      @api_key = ENV.fetch("DETECTION_API_KEY", "dev-detection-key")
    end

    def call
      uri = URI("#{@base_url}/snapshot")
      uri.query = URI.encode_www_form(rtsp_url: @rtsp_url)

      request = Net::HTTP::Get.new(uri)
      request["X-Detection-Api-Key"] = @api_key

      response = Net::HTTP.start(uri.hostname, uri.port, open_timeout: 5, read_timeout: 15) do |http|
        http.request(request)
      end

      if response.is_a?(Net::HTTPSuccess)
        return [response.body, response.content_type || "image/jpeg"]
      end

      raise Unavailable, error_message(response)
    rescue Errno::ECONNREFUSED, Net::OpenTimeout, Net::ReadTimeout, SocketError => e
      raise Unavailable, "Detection service unavailable (#{e.message})"
    end

    private

    def error_message(response)
      body = JSON.parse(response.body)
      body["error"] || "Snapshot unavailable"
    rescue JSON::ParserError
      "Snapshot unavailable (HTTP #{response.code})"
    end
  end
end
