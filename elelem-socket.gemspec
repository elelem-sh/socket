# frozen_string_literal: true

require_relative "lib/elelem/sock/version"

Gem::Specification.new do |spec|
  spec.name = "elelem-socket"
  spec.version = Elelem::Sock::VERSION
  spec.authors = ["mo khan"]
  spec.email = ["mo@mokhan.ca"]

  spec.summary = "Serve an elelem session on a Unix socket."
  spec.description = "An elelem plugin that adds elelem --sock PATH: serve a session on a Unix socket, or ask one."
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

  spec.add_dependency "elelem", ">= 0.20", "< 1"
end
