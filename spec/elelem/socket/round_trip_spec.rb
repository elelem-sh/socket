# frozen_string_literal: true

RSpec.describe "a tool call round trip through Elelem::Agent" do
  include_context "with a fake node"

  def delta(call) = { "choices" => [{ "delta" => { "tool_calls" => [{ "index" => 0, **call }] } }] }

  it "streams a tool call in pieces, runs the tool, sends its result back, and gets the reply" do
    node.stream(delta("id" => "c1", "function" => { "name" => "now", "arguments" => "{\"zone\":" }),
                delta("function" => { "arguments" => "\"utc\"}" }),
                { "choices" => [{ "delta" => {}, "finish_reason" => "tool_calls" }] })
    node.stream(FakeNode.content("It is "), FakeNode.content("noon."))
    zones = []
    toolbox = Elelem::Toolbox.new
    toolbox.add("now", description: "Time", params: { zone: { type: "string" } }) do |args|
      zones << args["zone"]
      { time: "noon" }
    end
    provider = Elelem::Config.build_provider("socket", model: "m")

    reply = Elelem::Agent.new(provider, toolbox:, output: Elelem::NullOutput.new).turn("What time is it?")

    expect(reply).to eq("It is noon.")
    expect(zones).to eq(["utc"])
    second = node.taken.last[:body]["messages"]
    expect(second.find { it["role"] == "assistant" }["tool_calls"].first)
      .to include("type" => "function", "function" => { "name" => "now", "arguments" => "{\"zone\":\"utc\"}" })
    expect(second.last).to include("role" => "tool", "tool_call_id" => "c1")
  end
end
