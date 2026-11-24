# frozen_string_literal: true

# Talks to a real elelem-node. Set ELELEM_NODE_PATH to the binary and
# ELELEM_NODE_TEST_MODEL to a small GGUF file, such as stories260K.gguf;
# without them this is skipped.
RSpec.describe "elelem -p socket against elelem-node" do
  around do |example|
    binary = ENV.fetch("ELELEM_NODE_PATH", "")
    skip "set ELELEM_NODE_PATH and ELELEM_NODE_TEST_MODEL" if binary.empty? || model.empty?

    saved = ENV.to_h.slice("ELELEM_NODE_SOCKET", "ELELEM_NODE_MODEL")
    Dir.mktmpdir do |dir|
      socket = ENV["ELELEM_NODE_SOCKET"] = File.join(dir, "run/node.sock")
      ENV.delete("ELELEM_NODE_MODEL")
      log = File.join(dir, "node.log")
      pid = spawn(binary, "serve", "--temp", "0", "--ctx", "512", "-m", model, "--socket", socket, %i[out err] => log)
      wait_for(socket, pid, log)
      example.run
    ensure
      Process.kill("TERM", pid) if pid
      Process.wait(pid) if pid
    end
  ensure
    ENV.delete("ELELEM_NODE_SOCKET")
    ENV.update(saved || {})
  end

  def model = ENV.fetch("ELELEM_NODE_TEST_MODEL", "")

  def wait_for(socket, pid, log, seconds: 120)
    (seconds * 10).times do
      return if File.socket?(socket)
      raise "elelem-node exited: #{File.read(log)}" if Process.wait(pid, Process::WNOHANG)

      sleep 0.1
    end
    raise "elelem-node did not listen within #{seconds}s: #{File.read(log)}"
  end

  # A model as small as stories260K can run on until its context is full.
  it "streams a reply from the model the node serves" do
    provider = Elelem::Config.build_provider("socket")
    text = +""
    begin
      provider.fetch([{ role: "user", content: "Once upon a time" }], []) { |event| text << event[:text].to_s }
    rescue RuntimeError => e
      raise unless e.message.include?("output limit")
    end

    expect(provider.instance_variable_get(:@model)).to eq(File.basename(model, ".gguf"))
    expect(text).not_to be_empty
  end
end
