require_relative './error'

class Board

  include CustomError

  def initialize
    @store = Array.new(3) { Array.new(3, 0) }
    @free = 9
  end

  def update(row, col, val)
    raise CustomError::InvalidMove.new("Invalid position") unless row >= 0 && row < 3 && col >= 0 && col < 3
    raise CustomError::InvalidMove.new("Place already filled") if used?(row, col)
    @store[row][col] = val
    @free -= 1
  end

  def display
    puts "-------------"
    (0...3).each do |row|
      puts @store[row].inspect
    end
    puts "-------------"
  end

  def full?
    @free == 0
  end

  def win?(row, col, val)
    
    # row check
    return true if row?(row, val)

    # col check
    return true if col?(col, val)

    if row == 1 && col == 1
      return true if left_diag?(val)
      return true if right_diag?(val)
    elsif row == col
      return true if left_diag?(val)
    elsif (row-col).abs == 2
      return true if right_diag?(val)
    end

    return false
  end

  private

  def used?(row, col)
    @store[row][col] != 0
  end

  def row?(row, val)
    count = 0
    (0...3).each do |i|
      break if @store[row][i] != val
      count += 1 
    end
    return count == 3
  end

  def col?(col, val)
    count = 0
    (0...3).each do |i|
      break if @store[i][col] != val
      count += 1
    end
    return count == 3
  end

  def left_diag?(val)
    count = 0
    (0...3).each do |i|
      break if @store[i][i] != val
      count += 1
    end
    return count == 3
  end

  def right_diag?(val)
    count = 0
    col = 2
    (0...3).each do |row|
      break if @store[row][col] != val
      count += 1
      col -= 1
    end
    return count == 3
  end
end
