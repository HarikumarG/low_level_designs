module CustomError

    class InvalidSize < StandardError

        attr_reader :message, :code

        def initialize(message = nil)
            @message = message || "Given Size is Invalid"
            @code = :invalid_size
        end
    end

    class InvalidCompartment < StandardError

        attr_reader :message, :code

        def initialize(message = nil)
            @message = message || "Invalid compartment"
            @code = :invalid_compartment
        end
    end

    class CompartmentNotAvailable < StandardError

        attr_reader :message, :code

        def initialize(message = nil)
            @message = message || "No available compartment"
            @code = :no_available_compartment
        end
    end

    class InvalidCode < StandardError

        attr_reader :message, :code

        def initialize(message = nil)
            @message = message || "Invalid code"
            @code = :invalid_code
        end
    end

    class TokenExpired < StandardError
        attr_reader :message, :code

        def initialize(message = nil)
            @message = message || "Token got expired"
            @code = :expired_token
        end
    end
end
