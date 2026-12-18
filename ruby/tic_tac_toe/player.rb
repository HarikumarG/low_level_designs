class Player

  ALLOWED_SYMBOLS = [:x, :y]

  attr_reader :name, :symbol

  def initialize(name, symbol)
    raise Error.new("Invalid symbol") unless ALLOWED_SYMBOLS.include?(symbol)
    @name = name
    @symbol = symbol
  end
end
