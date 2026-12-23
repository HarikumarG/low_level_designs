require_relative './error'
require_relative './compartment'
require_relative './access_token'

class Locker
    def initialize(compartments)

        raise CustomError::InvalidCompartment.new if !compartments.is_a?(Array) || !compartments.all? { |c| c.is_a?(Compartment) }

        @mutex = Mutex.new
        @compartments = compartments
        @code_access_tokens_map = Hash.new
    end

    def deposit_package(size)
        raise CustomError::InvalidSize.new unless Sizes.valid?(size)

        @mutex.synchronize do
            compartment = fetch_compartment(size)
            code = AccessToken.generate_code
            access_token = AccessToken.new(code, compartment)
            compartment.mark_occupied
            @code_access_tokens_map[code] = access_token
            return access_token.get_code
        end
    end

    def pickup_package(code)
        access_token = fetch_access_token(code)

        raise CustomError::TokenExpired.new if access_token.expired?

        access_token.compartment.open
        access_token.compartment.mark_free
    end


    private

    def fetch_compartment(size)
        @compartments.each do |c|
            if !c.occupied? && c.size == size
                return c
            end
        end

        raise CompartmentNotAvailable.new
    end

    def fetch_access_token(code)
        raise CustomError::InvalidCode.new unless @code_access_tokens_map.include?(code)

        @code_access_tokens_map[code]
    end
end
