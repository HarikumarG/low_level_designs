require 'securerandom'

class AccessToken

    attr_reader :compartment

    def initialize(code, compartment, expiry = Time.now.utc + (7 * 24 * 60 * 60))
        @code = code
        @expiry = expiry
        @compartment = compartment
    end

    def get_code
        @code
    end

    def self.generate_code
        return SecureRandom.alphanumeric(7)
    end

    def expired?
        Time.now.utc > @expiry
    end
end
