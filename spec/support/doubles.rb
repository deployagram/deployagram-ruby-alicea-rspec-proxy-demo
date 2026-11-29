require "json"
require "puma"
require "puma/events"
require "rack"

# BookOverflow and AliceMessager, as test doubles. They listen on fixed ports on all interfaces, so the Proxy in Docker
# can reach them as host.docker.internal. Each one records what it was sent, for the examples to check.
module Doubles
  BOOK_OVERFLOW_PORT = 9101
  ALICE_MESSAGER_PORT = 9102
  BOOK_OVERFLOW_URL = "http://localhost:#{BOOK_OVERFLOW_PORT}".freeze
  ALICE_MESSAGER_URL = "http://localhost:#{ALICE_MESSAGER_PORT}".freeze

  # A book, as BookOverflow returns it.
  BOOK = {
    "name" => "Refactoring",
    "edition" => "1st",
    "format" => "paperback",
    "authors" => ["Fowler Martin", "Beck Kent"],
  }.freeze

  class << self
    # What the two services were sent, in order. Each example clears it.
    def received
      @received ||= { book_overflow_queries: [], alice_messager_bodies: [] }
    end

    def clear
      received.each_value(&:clear)
    end

    def start
      return if @servers

      @servers = [serve(BookOverflowApp.new, BOOK_OVERFLOW_PORT), serve(AliceMessagerApp.new, ALICE_MESSAGER_PORT)]
    end

    def stop
      @servers&.each(&:stop)
      @servers = nil
    end

    def json_response(status, body)
      [status, { "Content-Type" => "application/json" }, [JSON.generate(body)]]
    end

    private

    def serve(app, port)
      server = Puma::Server.new(app, Puma::Events.new, { min_threads: 1, max_threads: 4 })
      server.add_tcp_listener("0.0.0.0", port)
      server.run
      server
    end
  end

  # BookOverflow: GET /BookOverflow/suggestion?email=... returns a book.
  class BookOverflowApp
    def call(env)
      request = Rack::Request.new(env)
      if request.get? && request.path == "/BookOverflow/suggestion"
        Doubles.received[:book_overflow_queries] << request.fullpath
        Doubles.json_response(200, BOOK)
      else
        Doubles.json_response(404, { "message" => "Not found" })
      end
    end
  end

  # AliceMessager: POST /AliceMessager/config answers 200 "World" to a "Hello" message, and 400 to anything else,
  # including an empty body.
  class AliceMessagerApp
    def call(env)
      request = Rack::Request.new(env)
      unless request.post? && request.path == "/AliceMessager/config"
        return Doubles.json_response(404, { "message" => "Not found" })
      end

      body = request.body.read
      parsed = body.empty? ? "" : JSON.parse(body)
      Doubles.received[:alice_messager_bodies] << parsed
      return Doubles.json_response(200, { "message" => "World" }) if hello?(parsed)

      Doubles.json_response(400, { "message" => "Is someone there?" })
    end

    private

    def hello?(parsed)
      parsed.is_a?(Hash) && parsed["message"] == "Hello"
    end
  end
end
