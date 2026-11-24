# frozen_string_literal: true

require "elelem/openai"
require "json"
require "net/http"
require "socket"
require "uri"

# The code lives in Elelem::Node: an Elelem::Socket would hide ::Socket
# from code inside Elelem, such as elelem-skills.
require_relative "node/version"
require_relative "node/location"
require_relative "node/token"
require_relative "node/client"

Elelem.configure do |config|
  config.provider(:socket) do |model: nil, **|
    # A variable that is set but empty counts as unset.
    env = ->(name) { ENV[name].to_s.strip.then { |v| v.empty? ? nil : v } }
    location = Elelem::Node::Location.default
    client = Elelem::Node::Client.new(location)
    token = Elelem::Node::Token.new(location)
    model = env.call("ELELEM_NODE_MODEL") if model.to_s.strip.empty?

    Elelem::OpenAI::Provider.new(
      model: model || client.served_model(token.call),
      key_command: token,
      http: client,
      base_url: Elelem::Node::Client::BASE
    )
  end
end
