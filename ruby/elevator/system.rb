require_relative './constants'
require_relative './request'
require_relative './elevator'

class System

  attr_reader :elevators

  def initialize
    @mutex = Mutex.new
    @elevators = [Elevator.new(1), Elevator.new(2), Elevator.new(3)]
  end

  def request_elevator(floor, direction)
    return false unless Floors.valid?(floor)
    return false unless Directions.valid_hall_direction?(direction)
    return false if floor == Floors::MIN && direction == Directions::DOWN
    return false if floor == Floors::MAX && direction == Directions::UP

    request = Request.new(floor, RequestType.from_direction(direction))

    @mutex.synchronize do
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
  end

  def select_destination(elevator_id, floor)
    return false unless Floors.valid?(floor)

    @mutex.synchronize do
      elevator = @elevators.find { |e| e.id == elevator_id }
      return false unless elevator

      elevator.add_request(Request.new(floor, RequestType::DESTINATION))
    end
  end

  def step
    @mutex.synchronize do
      @elevators.each(&:step)
    end
  end

  def all_idle?
    @mutex.synchronize do
      @elevators.all?(&:idle?)
    end
  end

  def status
    @mutex.synchronize do
      @elevators.map do |e|
        "Elevator #{e.id}: floor=#{e.current_floor} dir=#{e.current_direction} pending=#{e.pending_requests_count}"
      end
    end
  end

end
