# frozen_string_literal: true

require "elelem"
require_relative "sock/version"
require_relative "sock"

Elelem.configure do |config|
  config.option("--sock PATH", "Serve the session on a unix socket; with a prompt, ask the one there",
                &Elelem::Sock.method(:run))
end
