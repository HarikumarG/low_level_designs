require_relative './error'
require_relative './constants'

class Compartment
    attr_reader :id, :size

    def initialize(size)

        raise CustomError::InvalidSize.new unless Sizes.valid?(size)

        @id = rand(1..10000)
        @size = size
        @occupied = false
    end

    def occupied?
        @occupied == true
    end

    def mark_occupied
        @occupied = true
    end

    def mark_free
        @occupied = false
    end

    def open
    end
end
