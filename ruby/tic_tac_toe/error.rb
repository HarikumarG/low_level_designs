module CustomError

  class InvalidMove < StandardError

    attr_reader :message, :code

    def initialize(message)
      @message = message
      @code = :invalid_move
    end
  end
end
