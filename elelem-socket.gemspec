# frozen_string_literal: true

require_relative "lib/elelem/node/version"

Gem::Specification.new do |spec|
  spec.name = "elelem-socket"
  spec.version = Elelem::Node::VERSION
  spec.authors = ["mo khan"]
  spec.email = ["mo@mokhan.ca"]

  spec.summary = "An elelem provider plugin for a local elelem-node."
  spec.description = "An elelem provider plugin that talks to a local elelem-node over its Unix socket."
  spec.homepage = "https://elelem.sh"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 4.0.0"
  spec.metadata["allowed_push_host"] = "https://rubygems.org"
  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/elelem-sh/socket"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir["LICENSE.txt", "lib/**/*.rb", "exe/*"]
  spec.bindir = "exe"
  spec.executables = ["elelem-socket"]
  spec.require_paths = ["lib"]

  spec.add_dependency "elelem-openai", ">= 0.5", "< 1"
  spec.add_dependency "json", ">= 2.18"
  spec.add_dependency "net-http", "~> 0.9"
end
