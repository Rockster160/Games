# THE KEYMASTER'S LABYRINTH (4 kyu)
#
# A hero is trapped in a cursed labyrinth. Write `escape_labyrinth(map)` that returns the
# FEWEST steps needed to reach an exit, or `nil` if escape is impossible.
#
# THE MAP is a multi-line string:
#
#   @      the hero's starting position (exactly one)
#   >      an exit (there may be several; reaching any one counts)
#   .      open floor
#   #      wall
#   a-z    a key, picked up by stepping on it
#   A-Z    a door, passable only while holding the matching lowercase key
#
# RULES
#
#   - One step moves up, down, left or right. No diagonals.
#   - A key is never used up: key `a` opens every `A` door in the labyrinth.
#   - Picking up a key costs nothing beyond the step onto its tile.
#   - Anything outside the map is wall, including past the end of a short row.
#   - Raise ArgumentError if the map has no `@`, or more than one.
#   - It must be fast: a 60x60 dungeon with 10 keys is solved in under a second.
#
# EXAMPLE
#
#   a@A>
#
#   Step left to grab `a` (1), then walk right through `A` to `>` (3). Answer: 4.
#
# HINT (scroll down only if stuck)
#
#
#
#
#
#
#
#
#   A plain BFS over grid positions won't do: the same tile is effectively a different
#   place depending on which keys you hold. What is a "state", really?
#
# RUN
#
#   ruby labyrinth.rb      (or: rspec labyrinth.rb)

require "rspec/autorun"

def escape_labyrinth(map)
  # your code here
end

RSpec.describe "#escape_labyrinth" do
  def map(text) = text.gsub(/^\s*\|/, "")

  context "with no keys or doors" do
    it "walks a straight corridor" do
      expect(escape_labyrinth("@..>")).to eq(3)
    end

    it "steps straight onto an adjacent exit" do
      expect(escape_labyrinth("@>")).to eq(1)
    end

    it "routes around walls" do
      labyrinth = map(<<~MAP)
        |@#>
        |.#.
        |...
      MAP
      expect(escape_labyrinth(labyrinth)).to eq(6)
    end

    it "does not move diagonally" do
      labyrinth = map(<<~MAP)
        |@#
        |#>
      MAP
      expect(escape_labyrinth(labyrinth)).to be_nil
    end

    it "takes the nearest of several exits" do
      labyrinth = map(<<~MAP)
        |>....@.>
      MAP
      expect(escape_labyrinth(labyrinth)).to eq(2)
    end

    it "returns nil when walls seal the exit away" do
      expect(escape_labyrinth("@#>")).to be_nil
    end
  end

  context "with keys and doors" do
    it "picks up a key that lies on the way" do
      expect(escape_labyrinth("@aA>")).to eq(3)
    end

    it "backtracks to fetch a key behind the hero" do
      expect(escape_labyrinth("a@A>")).to eq(4)
    end

    it "returns nil when the key does not exist" do
      expect(escape_labyrinth("@A>")).to be_nil
    end

    it "returns nil when the key is locked behind its own door" do
      expect(escape_labyrinth("@Aa>")).to be_nil
    end

    it "lets one key open every door of its letter" do
      expect(escape_labyrinth("a@A.A.A>")).to eq(8)
    end

    it "does not let a key open a different letter's door" do
      expect(escape_labyrinth("a@B>")).to be_nil
    end

    it "treats doors as walls until opened, not as dead ends forever" do
      labyrinth = map(<<~MAP)
        |#####
        |#@.A>
        |#.###
        |#a###
      MAP
      expect(escape_labyrinth(labyrinth)).to eq(7)
    end

    it "chains keys that sit behind other doors" do
      labyrinth = map(<<~MAP)
        |b.A@aB>
      MAP
      # a (1), back through A to b (4), then all the way to > (6)
      expect(escape_labyrinth(labyrinth)).to eq(11)
    end

    it "collects keys on both sides before going down" do
      labyrinth = map(<<~MAP)
        |.......
        |.#####.
        |a..@..b
        |###A###
        |###B###
        |###>###
      MAP
      expect(escape_labyrinth(labyrinth)).to eq(15)
    end

    it "ignores a door it can simply walk around" do
      labyrinth = map(<<~MAP)
        |@A>
        |...
      MAP
      expect(escape_labyrinth(labyrinth)).to eq(4)
    end

    it "prefers a longer key-free route over a detour for a key" do
      labyrinth = map(<<~MAP)
        |a....
        |#####
        |@C..>
        |.###.
        |.....
      MAP
      expect(escape_labyrinth(labyrinth)).to eq(8)
    end
  end

  context "with an irregular map" do
    it "treats anything beyond a short row as wall" do
      labyrinth = map(<<~MAP)
        |@..
        |.
        |....>
      MAP
      expect(escape_labyrinth(labyrinth)).to eq(6)
    end
  end

  context "with an invalid map" do
    it "raises when there is no hero" do
      expect { escape_labyrinth("..>") }.to raise_error(ArgumentError)
    end

    it "raises when there are two heroes" do
      expect { escape_labyrinth("@.@>") }.to raise_error(ArgumentError)
    end
  end

  context "with a large dungeon" do
    it "solves a 60x60 maze with 10 keys in under a second" do
      size = 60
      grid = Array.new(size) { "." * size }
      ("a".."j").each_with_index do |key, i|
        row = 5 + (i * 5)
        grid[row] = (key.upcase * size)
        grid[row - 2][i.even? ? 0 : size - 1] = key
      end
      grid[0][size / 2] = "@"
      grid[size - 1][size / 2] = ">"
      started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      result = escape_labyrinth(grid.join("\n"))
      elapsed = Process.clock_gettime(Process::CLOCK_MONOTONIC) - started
      expect(result).to be_a(Integer)
      expect(elapsed).to be < 1.0
    end
  end
end
