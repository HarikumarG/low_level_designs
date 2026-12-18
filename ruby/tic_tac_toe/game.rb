require_relative './player'
require_relative './board'
class Game

  def initialize(p1, p2)
    @board = Board.new
    @player_1 = Player.new(p1, :x)
    @player_2 = Player.new(p2, :y)
    @curr_player = @player_1
  end

  def start
    while true
      begin
        puts "Current player - #{@curr_player.name} :=: symbol #{@curr_player.symbol}"
        print "Enter row integer: "
        row = Integer(gets.chomp)

        print "Enter col integer: "
        col = Integer(gets.chomp)

        @board.update(row, col, @curr_player.symbol)
        @board.display

        if @board.win?(row, col, @curr_player.symbol)
          puts "#{@curr_player.name} is the winner, symbol #{@curr_player.symbol}"
          break
        elsif @board.full?
          puts "Game draw"
          break
        end
        switch
      rescue CustomError::InvalidMove => exception
        puts exception.message
      end
    end
  end

  private 

  def switch
    @curr_player = @player_1.name == @curr_player.name ? @player_2 : @player_1
  end
end
