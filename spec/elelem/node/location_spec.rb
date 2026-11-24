# frozen_string_literal: true

RSpec.describe Elelem::Node::Location do
  def socket(env) = described_class.default(env).socket

  it "takes ELELEM_NODE_SOCKET first" do
    env = { "ELELEM_NODE_SOCKET" => "/s/n.sock", "XDG_RUNTIME_DIR" => "/run/user/1" }

    expect(socket(env)).to eq("/s/n.sock")
  end

  it "listens in XDG_RUNTIME_DIR when there is one" do
    env = { "XDG_RUNTIME_DIR" => "/run/user/1", "XDG_STATE_HOME" => "/state" }

    expect(socket(env)).to eq("/run/user/1/elelem/node.sock")
  end

  it "falls back to XDG_STATE_HOME, then ~/.local/state" do
    expect(socket("XDG_STATE_HOME" => "/state")).to eq("/state/elelem/node.sock")
    expect(socket({})).to eq(File.join(Dir.home, ".local/state/elelem/node.sock"))
  end

  it "treats an empty variable as unset" do
    env = { "ELELEM_NODE_SOCKET" => "", "XDG_RUNTIME_DIR" => "", "XDG_STATE_HOME" => "/state" }

    expect(socket(env)).to eq("/state/elelem/node.sock")
  end

  it "keeps the token beside the socket" do
    expect(described_class.new("/run/user/1/elelem/node.sock").token).to eq("/run/user/1/elelem/node.token")
  end

  describe "#check!" do
    it "trusts a directory of the user's own that only they can use" do
      Dir.mktmpdir do |dir|
        expect { described_class.new(File.join(dir, "node.sock")).check! }.not_to raise_error
      end
    end

    it "refuses a directory others can use" do
      Dir.mktmpdir do |dir|
        File.chmod(0o755, dir)

        expect { described_class.new(File.join(dir, "node.sock")).check! }
          .to raise_error(Elelem::Node::Error, /refusing #{dir}: .* mode 0700, .* mode 0755/)
      end
    end

    it "refuses a directory that belongs to someone else" do
      skip "needs root to give a directory away" unless Process.uid.zero?

      Dir.mktmpdir do |dir|
        File.chown(65_534, nil, dir)

        expect { described_class.new(File.join(dir, "node.sock")).check! }
          .to raise_error(Elelem::Node::Error, /owned by uid 65534/)
      end
    end

    it "says no node is listening when the directory does not exist" do
      expect { described_class.new("/nonexistent/elelem/node.sock").check! }
        .to raise_error(Elelem::Node::NotRunning, %r{/nonexistent/elelem/node.sock})
    end
  end
end
