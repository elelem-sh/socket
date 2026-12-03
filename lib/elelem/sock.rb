# frozen_string_literal: true

require "socket"

module Elelem
  class Sock
    OWNER_ONLY = 0o177
    private_constant :OWNER_ONLY

    def self.run(path, args, **) = args.empty? ? serve(path, **) : tell(path, args.join(" "))

    def self.serve(path, provider: "default", provider_options: {}, **)
      sock = new(path)
      stream = Config.wrap(sock)
      session = Elelem.build(input: SockInput.new(stream:), output: Output.new(stream:),
                             provider:, provider_options:, **)
      repl = Repl.new(session, provider:, model: provider_options[:model])
      sock.each_client { repl.run }
    end

    def self.tell(path, prompt)
      UNIXSocket.open(path) do |socket|
        socket.puts prompt
        socket.close_write
        IO.copy_stream(socket, $stdout)
      end
    end

    def initialize(path)
      @path = path
      @server = listen
      @clients = Queue.new
    end

    def gets = connected { @client.gets }
    def print(text) = connected { @client.print(text) }
    def redraw; end

    def each_client(&)
      Thread.new { loop { admit(@server.accept) } }
      loop { serve(@clients.pop, &) }
    ensure
      File.delete(@path)
    end

    private

    def listen
      UNIXSocket.new(@path).close
      raise "#{@path}: already running"
    rescue Errno::ENOENT, Errno::ECONNREFUSED
      File.delete(@path) if File.socket?(@path)
      File.umask(OWNER_ONLY).then { |umask| UNIXServer.new(@path).tap { File.umask(umask) } }
    end

    def admit(client)
      return @clients << client unless busy?

      client.puts "busy"
      client.close
    rescue SystemCallError
      nil
    end

    def busy? = !(@client.nil? || @client.closed?) || !@clients.empty?

    def serve(client)
      @client = client
      yield
    ensure
      client.close
    end

    def connected
      yield unless @client.closed?
    rescue SystemCallError, IOError
      @client.close
    end
  end

  class SockInput < Input
    def ask(prompt)
      @stream.print(prompt)
      @stream.gets&.strip.tap { |line| @stream.redraw if line == "" }
    end

    def interactive? = true
  end
end
