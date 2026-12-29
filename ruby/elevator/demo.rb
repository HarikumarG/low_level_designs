# Requirements:
# 1. System manages 3 elevators serving 10 floors (0-9)
# 2. Users can request an elevator from any floor (hall call). System decides which elevator to dispatch.
# 3. Once inside, users can select one or more destination floors
# 4. Simulation runs in discrete time steps (e.g., a `step()` or `tick()` call advances time)
# 5. Elevator stops come in two types:
#     - Hall calls: Request from a floor with direction (UP or DOWN)
#     - Destination: Request from inside elevator (no direction specified)
# 6. System handles multiple concurrent pickup requests across floors
# 7. Invalid requests should be rejected (return false)
#     - Non-existent floor numbers
# 8. Requests for the current floor are treated as a no-op / already served (doors out of scope)

# Out of scope:
# - Weight capacity and passenger limits
# - Door open/close mechanics
# - Emergency stop functionality
# - Dynamic floor/elevator configuration
# - UI/rendering layer

require_relative './system'

system = System.new

puts "=== Invalid Request Checks ==="
puts "Floor -1 UP: #{system.request_elevator(-1, Directions::UP)}"
puts "Floor 10 DOWN: #{system.request_elevator(10, Directions::DOWN)}"
puts "Floor 0 DOWN: #{system.request_elevator(0, Directions::DOWN)}"
puts "Floor 9 UP: #{system.request_elevator(9, Directions::UP)}"
puts "Invalid direction: #{system.request_elevator(3, :sideways)}"
puts "Invalid destination floor: #{system.select_destination(1, 15)}"
puts "Invalid elevator id: #{system.select_destination(99, 5)}"

puts "\n=== Current Floor No-Op Check ==="
puts "Floor 0 UP (already at 0): #{system.request_elevator(0, Directions::UP)}"
puts "All idle after no-op? #{system.all_idle?}"

puts "\n=== Concurrent Hall Calls ==="
puts "Request floor 3 UP: #{system.request_elevator(3, Directions::UP)}"
puts "Request floor 7 DOWN: #{system.request_elevator(7, Directions::DOWN)}"
puts "Request floor 5 UP: #{system.request_elevator(5, Directions::UP)}"

tick = 0
until system.all_idle?
  tick += 1
  system.step
  puts "\n--- Tick #{tick} ---"
  puts system.status

  # Simulate passengers boarding and selecting multiple destinations
  if tick == 3
    e1 = system.elevators.find { |e| e.current_floor == 3 }
    if e1
      puts "Passenger enters Elevator #{e1.id} at floor 3 -> selects floors 6 and 8"
      system.select_destination(e1.id, 6)
      system.select_destination(e1.id, 8)
    end
  end

  if tick == 7
    e2 = system.elevators.find { |e| e.current_floor == 7 && e.idle? }
    if e2
      puts "Passenger enters Elevator #{e2.id} at floor 7 -> selects floors 2 and 0"
      system.select_destination(e2.id, 2)
      system.select_destination(e2.id, 0)
    end
  end
end

puts "\nSimulation complete in #{tick} ticks."

puts "\n=== Multi-Threaded Concurrency Test ==="
mt_system = System.new
threads = []

# Multiple threads submitting hall calls concurrently
[[2, Directions::UP], [8, Directions::DOWN], [4, Directions::UP], [6, Directions::DOWN], [1, Directions::UP]].each do |floor, dir|
  threads << Thread.new { mt_system.request_elevator(floor, dir) }
end

# Concurrent destination selections and simulation steps
threads << Thread.new { mt_system.select_destination(1, 9) }
threads << Thread.new { mt_system.select_destination(2, 3) }
threads << Thread.new { 5.times { mt_system.step } }

threads.each(&:join)

mt_ticks = 5
until mt_system.all_idle?
  mt_ticks += 1
  mt_system.step
end

puts "Multi-threaded run completed cleanly in #{mt_ticks} ticks:"
puts mt_system.status



