# frozen_string_literal: true

module Elelem
  module Node
    # Elelem::HTTP's post, over the node's Unix socket: one connection per
    # request, the reply handed over as it streams, and "HTTP <code>: <body>"
    # raised for any reply that is not a success.
    class Client
      BASE = "http://localhost/v1/"

      class Connection < Net::HTTP
        attr_accessor :socket_path

        private

        def connect
          @socket = Net::BufferedIO.new(UNIXSocket.new(socket_path), read_timeout: @read_timeout,
                                                                     write_timeout: @write_timeout,
                                                                     continue_timeout: @continue_timeout,
                                                                     debug_output: @debug_output)
          on_connect
        rescue Errno::ENOENT, Errno::ECONNREFUSED
          raise NotRunning, socket_path
        end
      end

      def initialize(location, read_timeout: 3600)
        @location = location
        @read_timeout = read_timeout
      end

      def post(uri, body:, headers: {}, &)
        request = Net::HTTP::Post.new(uri, { "content-type" => "application/json", **headers })
        request.body = JSON.generate(body)
        exchange(request, &)
      end

      def served_model(key)
        headers = key.empty? ? {} : { "authorization" => "Bearer #{key}" }
        request = Net::HTTP::Get.new(URI.join(BASE, "models"), headers)
        id = exchange(request) { |reply| JSON.parse(reply.body).dig("data", 0, "id") }
        id || raise(Error, "elelem-node on #{@location.socket} serves no model")
      end

      private

      def exchange(request)
        result = nil
        connection.start do |http|
          http.request(request) do |reply|
            raise "HTTP #{reply.code}: #{reply.body}" unless reply.is_a?(Net::HTTPSuccess)

            result = yield reply
          end
        end
        result
      end

      def connection
        @location.check!
        Connection.new("localhost", nil, nil).tap do |http|
          http.socket_path = @location.socket
          http.read_timeout = @read_timeout
        end
      end
    end
  end
end
