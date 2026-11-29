# Builds AliceA for an example. The services are the test doubles, reached directly for now.
module AppAHelpers
  def app_a
    @app_a ||= AliceA::AppA.new(book_overflow_url: Doubles::BOOK_OVERFLOW_URL,
                                alice_messager_url: Doubles::ALICE_MESSAGER_URL)
  end
end
