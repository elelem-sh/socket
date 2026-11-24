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
