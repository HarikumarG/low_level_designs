require_relative './constants'
require_relative './request'
require_relative './elevator'

class System

  attr_reader :elevators

  def initialize
    @elevators = [Elevator.new(1), Elevator.new(2), Elevator.new(3)]
  end

  def request_elevator(floor, direction)
    return false unless Floors.valid?(floor)
    return false unless Directions.valid_hall_direction?(direction)
    return false if floor == Floors::MIN && direction == Directions::DOWN
    return false if floor == Floors::MAX && direction == Directions::UP

    request = Request.new(floor, RequestType.from_direction(direction))

    eligible = @elevators.select do |elevator|
      case elevator.current_direction
      when Directions::IDLE
        true
      when Directions::UP
        direction == Directions::UP && elevator.current_floor <= floor
      when Directions::DOWN
        direction == Directions::DOWN && elevator.current_floor >= floor
      end
    end

    pool = eligible.empty? ? @elevators : eligible
    closest_elevator = pool.min_by { |e| [(e.current_floor - floor).abs, e.pending_requests_count] }

    closest_elevator.add_request(request)
  end

  def select_destination(elevator_id, floor)
    return false unless Floors.valid?(floor)

    elevator = @elevators.find { |e| e.id == elevator_id }
    return false unless elevator

    elevator.add_request(Request.new(floor, RequestType::DESTINATION))
  end

  def step
    @elevators.each(&:step)
  end

  def all_idle?
    @elevators.all?(&:idle?)
  end

  def status
    @elevators.map do |e|
      "Elevator #{e.id}: floor=#{e.current_floor} dir=#{e.current_direction} pending=#{e.pending_requests_count}"
    end
  end

end
