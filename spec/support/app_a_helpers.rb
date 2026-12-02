# Builds AliceA for an example. Both services are reached through the Deployagram Proxy, which forwards each call to
# the test double and records it.
module AppAHelpers
  # Proxy settings that route AliceA's calls to BookOverflow and AliceMessager through the Proxy. The names match the
  # Node AppA demo. The callee is namespaced, as AGENTS.md asks for AliceA's tests.
  PROXY_CONFIG = {
    "proxy.namesOfSourceApps.BookOverflow/suggestion" => "AliceA",
    "proxy.proxiedAppNames.BookOverflow/suggestion" => "ORG_ctm_01m1j08sx96792d2tysabvyadp:BookOverflow",
    "proxy.proxiedApps.BookOverflow/suggestion" =>
      "http://host.docker.internal:#{Doubles::BOOK_OVERFLOW_PORT}/BookOverflow/suggestion",
    "proxy.namesOfSourceApps.AliceMessager/config" => "AliceA",
    "proxy.proxiedAppNames.AliceMessager/config" => "AliceMessager",
    "proxy.proxiedApps.AliceMessager/config" =>
      "http://host.docker.internal:#{Doubles::ALICE_MESSAGER_PORT}/AliceMessager/config",
  }.freeze

  def app_a
    @app_a ||= AliceA::AppA.new(book_overflow_url: proxy_url, alice_messager_url: proxy_url)
  end

  # The Proxy's base URL, from the Deployagram environment that the suite started.
  def proxy_url
    Deployagram::RSpec.suite.environment.proxy.url
  end
end
