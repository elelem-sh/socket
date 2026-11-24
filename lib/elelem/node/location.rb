# frozen_string_literal: true

module Elelem
  module Node
    class Error < StandardError; end

    class NotRunning < Error
      def initialize(socket) = super("no elelem-node is listening on #{socket}. Start one with: elelem-node serve")
    end

    # Where the node listens, found the way elelem-node finds it.
    class Location
      attr_reader :socket

      def self.default(env = ENV)
        set = ->(name) { env[name].to_s.empty? ? nil : env[name] }
        socket = set.call("ELELEM_NODE_SOCKET")
        return new(socket) if socket

        runtime = set.call("XDG_RUNTIME_DIR")
        return new(File.join(runtime, "elelem/node.sock")) if runtime

        new(File.join(set.call("XDG_STATE_HOME") || File.join(Dir.home, ".local/state"), "elelem/node.sock"))
      end

      def initialize(socket)
        @socket = socket
      end

      def dir = File.dirname(@socket)
      def token = File.join(dir, "node.token")

      def check!
        refuse(dir, File.lstat(dir), "a directory", "0700", &:directory?)
      rescue Errno::ENOENT
        raise NotRunning, @socket
      end

      def refuse(path, stat, kind, mode)
        return if yield(stat) && stat.owned? && stat.mode.nobits?(0o077)

        raise Error, "refusing #{path}: it must be #{kind} of your own with mode #{mode}, " \
                     "not one owned by uid #{stat.uid} with mode #{format("%04o", stat.mode & 0o7777)}"
      end
    end
  end
end
