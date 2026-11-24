# frozen_string_literal: true

RSpec.shared_context "with a fake node" do
  around do |example|
    variables = %w[ELELEM_NODE_SOCKET ELELEM_NODE_MODEL XDG_RUNTIME_DIR XDG_STATE_HOME]
    saved = ENV.to_h.slice(*variables)
    variables.each { ENV.delete(it) }
    Dir.mktmpdir do |dir|
      @dir = dir
      example.run
    ensure
      @node&.stop
    end
  ensure
    variables.each { ENV.delete(it) }
    ENV.update(saved)
  end

  let(:dir) { @dir }
  let(:node) { @node ||= FakeNode.new(dir).tap { ENV["ELELEM_NODE_SOCKET"] = it.socket } }
  let(:location) { Elelem::Node::Location.new(node.socket) }
  let(:token_file) { File.join(dir, "node.token") }

  def write_token(text, mode: 0o600)
    File.write(token_file, "#{text}\n")
    File.chmod(mode, token_file)
  end
end
