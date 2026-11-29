require_relative "../lib/alice_a/app_a"

require_relative "support/doubles"
require_relative "support/app_a_helpers"

RSpec.configure do |config|
  config.include AppAHelpers

  # BookOverflow and AliceMessager run in this process, on fixed ports, for the whole run.
  config.before(:suite) { Doubles.start }
  config.after(:suite) { Doubles.stop }
  config.before(:each) { Doubles.clear }
end
