# frozen_string_literal: true

# Speaks what elelem-node speaks on its socket: requests with a
# Content-Length body, replies that are either whole or a stream of
# server-sent events ending the connection. Each request takes the next
# scripted reply.
class FakeNode
  attr_reader :requests, :socket

  def initialize(dir)
    @socket = File.join(dir, "node.sock")
    @server = UNIXServer.new(@socket)
    @replies = Queue.new
    @requests = Queue.new
    @thread = Thread.new { loop { serve(@server.accept) } }
  end

  def reply(&block) = @replies << block

  def json(status, body) = reply { FakeNode.json(it, status, body) }

  def stream(*events)
    reply do |io|
      FakeNode.start_events(io)
      events.each { FakeNode.event(io, it) }
      FakeNode.event(io, "[DONE]")
    end
  end

  def self.json(io, status, body)
    text = JSON.generate(body)
    io.write("HTTP/1.1 #{status} Whatever\r\nContent-Type: application/json\r\n" \
             "Content-Length: #{text.bytesize}\r\nConnection: close\r\n\r\n#{text}")
  end

  def self.start_events(io)
    io.write("HTTP/1.1 200 OK\r\nContent-Type: text/event-stream\r\nCache-Control: no-cache\r\n" \
             "Connection: close\r\n\r\n")
  end

  def self.event(io, data)
    io.write("data: #{data.is_a?(String) ? data : JSON.generate(data)}\n\n")
    io.flush
  end

  def self.content(text) = { "choices" => [{ "delta" => { "content" => text } }] }

  def taken = Array.new(@requests.size) { @requests.pop }

  def stop
    @thread.kill.join
    @server.close
  end

  private

  def serve(io)
    @requests << read(io)
    @replies.pop(timeout: 5)&.call(io)
  ensure
    io.close
  end

  def read(io)
    method, path = io.gets.split
    headers = {}
    while (line = io.gets.chomp) != ""
      name, value = line.split(":", 2)
      headers[name.downcase] = value.strip
    end
    body = io.read(headers.fetch("content-length", "0").to_i)
    { method:, path:, headers:, body: body.empty? ? nil : JSON.parse(body) }
  end
end
