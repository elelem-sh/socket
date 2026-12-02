# frozen_string_literal: true

require_relative "../lib/elelem/socket"
require "elelem/cli"
require "tmpdir"

Encoding.default_external = Encoding::UTF_8

Dir[File.join(__dir__, "support", "*.rb")].each { require it }

RSpec.configure do |config|
  config.disable_monkey_patching!

  config.expect_with :rspec do |c|
    c.syntax = :expect
  end
end
