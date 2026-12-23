module Sizes
    SMALL = :small
    MEDIUM = :medium
    LARGE = :large

    def self.valid?(size)
        [SMALL, MEDIUM, LARGE].include?(size)
    end
end
