require "json"
require "net/http"
require "uri"

module AliceA
  # AliceA, an HTTP client. It calls BookOverflow to recommend a book, and AliceMessager to load its config.
  class AppA
    # The reply from AliceMessager: its status, and the message in its body.
    ConfigReply = Struct.new(:status, :message)

    def initialize(book_overflow_url:, alice_messager_url:)
      @book_overflow_url = book_overflow_url
      @alice_messager_url = alice_messager_url
    end

    # Asks BookOverflow for a book for the reader's email, and returns the book as a hash.
    def recommend_book(email)
      uri = URI("#{@book_overflow_url}/BookOverflow/suggestion")
      uri.query = URI.encode_www_form(email: email)
      response = Net::HTTP.get_response(uri, "Accept" => "application/json")
      raise "BookOverflow responded #{response.code}" unless response.is_a?(Net::HTTPSuccess)

      JSON.parse(response.body)
    end

    # Asks AliceMessager for its config. After a recommendation, AliceA sends "Hello". Otherwise it sends no body.
    def load_config(after_recommendation:)
      uri = URI("#{@alice_messager_url}/AliceMessager/config")
      response = after_recommendation ? post_hello(uri) : post_without_body(uri)
      ConfigReply.new(response.code.to_i, JSON.parse(response.body)["message"])
    end

    private

    def post_hello(uri)
      request = Net::HTTP::Post.new(uri, "Accept" => "application/json", "Content-Type" => "application/json")
      request.body = JSON.generate({ "message" => "Hello" })
      send_request(uri, request)
    end

    def post_without_body(uri)
      send_request(uri, Net::HTTP::Post.new(uri, "Accept" => "application/json"))
    end

    def send_request(uri, request)
      Net::HTTP.start(uri.host, uri.port) { |http| http.request(request) }
    end
  end
end
