require "dotenv"
require "deployagram/rspec"
require_relative "../lib/alice_a/app_a"
require_relative "support/doubles"
require_relative "support/app_a_helpers"

Dotenv.load(File.expand_path("../.env", __dir__))

RSpec.configure do |config|
  config.include AppAHelpers

  # BookOverflow and AliceMessager run in this process, on fixed ports, for the whole run.
  config.before(:suite) { Doubles.start }
  config.after(:suite) { Doubles.stop }
  config.before(:each) { Doubles.clear }

  # Deployagram: finds or starts the Collector and Proxy once, posts the Proxy configuration before each example, and
  # ends each example's sequence diagram. It must run after the hooks above.
  Deployagram::RSpec.install(config, proxy_config: AppAHelpers::PROXY_CONFIG)
end
