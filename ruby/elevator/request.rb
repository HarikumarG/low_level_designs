require_relative './constants'

class Request

  attr_reader :floor, :type

  def initialize(floor, type)
    @floor = floor
    @type = type
  end

  def direction
    case @type
    when RequestType::PICK_UP then Directions::UP
    when RequestType::PICK_DOWN then Directions::DOWN
    end
  end

  def destination?
    @type == RequestType::DESTINATION
  end

  def hall_call?
    @type == RequestType::PICK_UP || @type == RequestType::PICK_DOWN
  end

  def hash
    [@floor, @type].hash
  end

  def eql?(other)
    other.is_a?(Request) && other.floor == @floor && other.type == @type
  end
  alias == eql?
end
