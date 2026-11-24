# frozen_string_literal: true

RSpec.describe Elelem::Node::Client do
  include_context "with a fake node"

  subject(:client) { described_class.new(location) }

  let(:uri) { URI.join(described_class::BASE, "chat/completions") }

  def data(headers: {}, &)
    client.post(uri, body: { "model" => "m" }, headers:) { |reply| Elelem::HTTP.events(reply, &) }
  end

  it "posts JSON over the socket with the headers it is given" do
    node.stream
    data(headers: { "authorization" => "Bearer t" }) {}

    request = node.taken.first
    expect(request).to include(method: "POST", path: "/v1/chat/completions", body: { "model" => "m" })
    expect(request[:headers]).to include("content-type" => "application/json", "authorization" => "Bearer t")
  end

  it "hands over each event as it arrives, before the reply ends" do
    gate = Queue.new
    released = nil
    node.reply do |io|
      FakeNode.start_events(io)
      FakeNode.event(io, FakeNode.content("a"))
      released = gate.pop(timeout: 5)
      FakeNode.event(io, FakeNode.content("b"))
    end

    seen = []
    data do |event|
      seen << JSON.parse(event).dig("choices", 0, "delta", "content")
      gate << :early
    end

    expect(seen).to eq(%w[a b])
    expect(released).to eq(:early)
  end

  it "raises HTTP <code>: <body> for a reply that is not a success" do
    node.json(400, error: { message: "bad" })

    expect { data {} }.to raise_error(RuntimeError, 'HTTP 400: {"error":{"message":"bad"}}')
  end

  it "says no node is listening when nothing answers on the socket" do
    node.stop
    File.delete(node.socket)

    expect { data {} }
      .to raise_error(Elelem::Node::NotRunning, "no elelem-node is listening on #{node.socket}. " \
                                                "Start one with: elelem-node serve")
  end

  it "says no node is listening when a socket is left behind by one that died" do
    node.stop

    expect { data {} }.to raise_error(Elelem::Node::NotRunning)
  end

  it "refuses a socket in a directory others can use" do
    node
    File.chmod(0o755, dir)

    expect { data {} }.to raise_error(Elelem::Node::Error, /mode 0700/)
  end

  it "asks the node which model it serves" do
    node.json(200, object: "list", data: [{ id: "qwen3-4b", object: "model" }])

    expect(client.served_model("t")).to eq("qwen3-4b")
    expect(node.taken.first).to include(method: "GET", path: "/v1/models")
  end
end
