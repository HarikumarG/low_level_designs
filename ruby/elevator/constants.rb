module Floors
  MIN = 0
  MAX = 9

  def self.valid?(floor)
    floor.is_a?(Integer) && floor.between?(MIN, MAX)
  end
end

module Directions
  UP = :up
  DOWN = :down
  IDLE = :idle

  def self.valid_hall_direction?(direction)
    direction == UP || direction == DOWN
  end
end

module RequestType
  PICK_UP = :pickup
  PICK_DOWN = :pickdown
  DESTINATION = :destination

  def self.valid?(type)
    type == PICK_UP || type == PICK_DOWN || type == DESTINATION
  end

  def self.from_direction(direction)
    case direction
    when Directions::UP then PICK_UP
    when Directions::DOWN then PICK_DOWN
    end
  end
end
