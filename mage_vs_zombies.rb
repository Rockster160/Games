require "colorize"
#    2   5
#  1   4   7
#    3   6
#
# A mage casts Chain Fireball on Zombie #1
# Chain Fireball has a 50% per adjacent target to shoot an additional Chain Fireball at them.
# What is the probability that every zombie gets hit?
# Zombies can only get hit once.

@links = {
  1 => [2, 4, 3],
  2 => [1, 4, 5],
  3 => [1, 4, 6],
  4 => [1, 2, 3, 5, 6, 7],
  5 => [2, 4, 7],
  6 => [3, 4, 7],
  7 => [5, 4, 6],
}

@hit = []

class Zombie
  @@zombies = {}

  attr_accessor :idx, :chain, :alive

  def self.all = @@zombies.values
  def self.raise_dead! = all.each { |z| z.alive = true }
  def self.clear? = all.all? { |z| z.dead? }

  def self.spawn(n)
    @@zombies[n] ||= new(n)
  end

  def initialize(n)
    @idx = n
    @chain = []
    @alive = true
  end

  def to_s = "Z##{@idx}".send(@alive ? :green : :grey)
  def dead? = !@alive
  def burn!
    @alive = false
  end
end

class Fireball
  def self.shoot(zombie)
    return if zombie.dead?
    # puts "Burning #{zombie}!".red
    # puts " → #{zombie.chain.join(", ")}"

    zombie.burn!

    zombie.chain.each do |z|
      next if z.dead?

      if rand(2) == 0
        shoot(z)
      else
        # puts "  missed #{z}".grey
      end
    end
  end
end

@links.each do |idx, down|
  z = Zombie.spawn(idx)

  down.each do |d|
    z.chain << Zombie.spawn(d)
  end
end

iterations = 100000
t = iterations.times.count {
  Zombie.raise_dead!
  Fireball.shoot(Zombie.spawn(1))
  # puts "Remaining: [#{Zombie.all.join(", ")}]"
  Zombie.clear?
}

puts "#{t} / #{iterations}"
puts "#{((t / iterations.to_f) * 100).round(2)}%"


# require("pry-rails").tap { binding.pry }

# def fire(n)
#   @hit << n
#   puts "hit #{n}"
#   down = @links[n]
#   split = down.select { rand(2) == 0 }.select { |d| !@hit.include?(d) }
#   puts "Spreading to: #{split.join(", ")}"
#   split.each { fire(n) }
# end

# fire(1)

# paths = []
# down = links[1]
# down.each do |line|
#   links[line]
# end

# links.each { |src, down|

# }
