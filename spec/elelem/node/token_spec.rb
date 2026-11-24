# frozen_string_literal: true

RSpec.describe Elelem::Node::Token do
  include_context "with a fake node"

  subject(:token) { described_class.new(location) }

  it "reads node.token each time it is called" do
    write_token("first")
    expect(token.call).to eq("first")

    write_token("second")
    expect(token.call).to eq("second")
  end

  it "is empty when the node wrote no token" do
    expect(token.call).to eq("")
  end

  it "refuses a token others can read" do
    write_token("secret", mode: 0o644)

    expect { token.call }.to raise_error(Elelem::Node::Error, /refusing #{token_file}: .* mode 0600, .* mode 0644/)
  end

  it "refuses a token behind a symbolic link" do
    other = File.join(dir, "elsewhere")
    File.write(other, "secret")
    File.chmod(0o600, other)
    File.symlink(other, token_file)

    expect { token.call }.to raise_error(Elelem::Node::Error, /symbolic link/)
  end

  it "refuses a token that belongs to someone else" do
    skip "needs root to give a file away" unless Process.uid.zero?

    write_token("secret")
    File.chown(65_534, nil, token_file)

    expect { token.call }.to raise_error(Elelem::Node::Error, /owned by uid 65534/)
  end

  it "refuses a token in a directory others can use" do
    write_token("secret")
    File.chmod(0o755, dir)

    expect { token.call }.to raise_error(Elelem::Node::Error, /mode 0700/)
  end
end
