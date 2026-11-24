# frozen_string_literal: true

RSpec.describe "the socket provider" do
  include_context "with a fake node"

  def build(**) = Elelem::Config.build_provider("socket", **)

  def say(provider)
    text = +""
    provider.fetch([{ role: "user", content: "hi" }], []) { |event| text << event[:text].to_s }
    text
  end

  it "registers provider socket as an unchanged Elelem::OpenAI::Provider" do
    expect(build(model: "m")).to be_a(Elelem::OpenAI::Provider)
    expect(Elelem::Config.names).to include("socket")
  end

  it "streams a reply from the node on ELELEM_NODE_SOCKET" do
    node.stream(FakeNode.content("Hel"), FakeNode.content("lo"))

    expect(say(build(model: "m"))).to eq("Hello")
    expect(node.taken.first).to include(path: "/v1/chat/completions")
  end

  it "asks the node which model it serves when none is given, and sends that one" do
    node.json(200, data: [{ id: "qwen3-4b" }])
    node.stream

    say(build)

    models, chat = node.taken
    expect([models[:path], chat[:path]]).to eq(%w[/v1/models /v1/chat/completions])
    expect(chat[:body]["model"]).to eq("qwen3-4b")
  end

  it "takes the model from ELELEM_NODE_MODEL, and prefers --model, without asking the node" do
    ENV["ELELEM_NODE_MODEL"] = "env-model"
    node.stream
    node.stream

    say(build)
    say(build(model: "flag-model"))

    expect(node.taken.map { it[:body]["model"] }).to eq(%w[env-model flag-model])
  end

  it "treats an empty ELELEM_NODE_MODEL as unset" do
    ENV["ELELEM_NODE_MODEL"] = " "
    node.json(200, data: [{ id: "served" }])

    expect(build.instance_variable_get(:@model)).to eq("served")
  end

  it "sends the token from node.token, and none while the node writes none" do
    node.stream
    node.stream

    say(build(model: "m"))
    write_token("t1")
    say(build(model: "m"))

    expect(node.taken.map { it[:headers]["authorization"] }).to eq([nil, "Bearer t1"])
  end

  it "reads node.token again after a 401 and tries once more" do
    write_token("old")
    node.reply do |io|
      write_token("new")
      FakeNode.json(io, 401, error: { message: "bad token" })
    end
    node.stream(FakeNode.content("ok"))

    expect(say(build(model: "m"))).to eq("ok")
    expect(node.taken.map { it[:headers]["authorization"] }).to eq(["Bearer old", "Bearer new"])
  end

  it "gives up with the 401 when the token is still refused" do
    node.json(401, error: { message: "bad token" })
    node.json(401, error: { message: "bad token" })

    expect { say(build(model: "m")) }.to raise_error(RuntimeError, /\AHTTP 401: /)
  end

  it "says no node is listening when it needs to ask for the model" do
    ENV["ELELEM_NODE_SOCKET"] = File.join(dir, "missing.sock")

    expect { build }.to raise_error(Elelem::Node::NotRunning, /missing.sock/)
  end
end
