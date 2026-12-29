require_relative './constants'
require_relative './request'

class Elevator

  attr_reader :id, :current_floor, :current_direction

  def initialize(id, current_floor = Floors::MIN, current_direction = Directions::IDLE)
    @id = id
    @current_floor = current_floor
    @current_direction = current_direction
    @requests = Set.new
  end

  def add_request(request)
    return false unless request.is_a?(Request)
    return false unless Floors.valid?(request.floor) && RequestType.valid?(request.type)
    return true if request.floor == @current_floor

    @requests << request
    if idle?
      @current_direction = request.floor > @current_floor ? Directions::UP : Directions::DOWN
    end
    true
  end

  def idle?
    @current_direction == Directions::IDLE
  end

  def pending_requests_count
    @requests.size
  end

  def step
    if @requests.empty?
      @current_direction = Directions::IDLE
      return []
    end

    set_direction_for_next_request if idle?
    move
    served = serve_current_floor
    update_direction
    served
  end

  private

  def move
    if @current_direction == Directions::UP && @current_floor < Floors::MAX
      @current_floor += 1
    elsif @current_direction == Directions::DOWN && @current_floor > Floors::MIN
      @current_floor -= 1
    end
  end

  def serve_current_floor
    at_floor = @requests.select { |req| req.floor == @current_floor }
    return [] if at_floor.empty?

    has_further_in_direction = case @current_direction
                               when Directions::UP
                                 @requests.any? { |req| req.floor > @current_floor }
                               when Directions::DOWN
                                 @requests.any? { |req| req.floor < @current_floor }
                               else
                                 false
                               end

    served = at_floor.select do |req|
      req.destination? || req.direction == @current_direction || !has_further_in_direction
    end

    served.each { |req| @requests.delete(req) }
    served
  end

  def update_direction
    if @requests.empty?
      @current_direction = Directions::IDLE
      return
    end

    if @current_direction == Directions::UP
      unless @requests.any? { |req| req.floor > @current_floor }
        @current_direction = Directions::DOWN
      end
    elsif @current_direction == Directions::DOWN
      unless @requests.any? { |req| req.floor < @current_floor }
        @current_direction = Directions::UP
      end
    end
  end

  def set_direction_for_next_request
    nearest = @requests.min_by { |req| (req.floor - @current_floor).abs }
    @current_direction = nearest.floor > @current_floor ? Directions::UP : Directions::DOWN
  end
end
