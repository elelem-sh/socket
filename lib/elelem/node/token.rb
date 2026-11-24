# frozen_string_literal: true

module Elelem
  module Node
    # The node's bearer token, read from node.token beside the socket each
    # time the provider asks. A node that writes no token is sent none.
    class Token
      def initialize(location)
        @location = location
      end

      def call
        @location.check!
        File.open(@location.token, File::RDONLY | File::NOFOLLOW) do |file|
          @location.refuse(@location.token, file.stat, "a file", "0600", &:file?)
          file.read.strip
        end
      rescue Errno::ENOENT
        ""
      rescue Errno::ELOOP
        raise Error, "refusing #{@location.token}: it is a symbolic link"
      end
    end
  end
end
