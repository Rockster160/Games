# ---------------------------------------------------------------------------
# THE ORACLE'S LADDER
#
# The Oracle keeps her prophecies on an infinite stone staircase, each step
# carved with a single rune-number. The runes ascend as you climb — the array
# is sorted ascending, no duplicates.
#
# A seeker arrives speaking a target rune. Descend upon the staircase and
# return the STEP NUMBER (0-based index) bearing that rune. If no step carries
# it, the Oracle falls silent — return nil.
#
# The staircase is vast; the Oracle does not suffer those who check every step.
#
#   divine_step([3, 9, 14, 27, 31], 27)  # => 3
#   divine_step([3, 9, 14], 8)           # => nil
# ---------------------------------------------------------------------------
# Now find the next lowest step
# ---------------------------------------------------------------------------

class DivineTree
  def self.find(runes, target)
    stairs = new(runes, target)

    return if stairs.out_of_range?

    stairs.tree
  end

  def initialize(runes, target)
    @runes = runes
    @first = runes.first
    @last = runes.last
    @count = runes.length
    @target = target

    @i = 0
  end

  def out_of_range?
    # No runes, or the target is before the first one
    @count == 0 || @target < @first
  end

  def tree(from_idx=0, to_idx=@count-1)
    @i += 1
    min = @runes[from_idx]
    max = @runes[to_idx]
    puts "Searching from #{min}[#{from_idx}] → #{max}[#{to_idx}] for #{@target}"

    return to_idx if @target >= max
    require("pry-rails").tap { binding.pry } if @target < min
    raise "Target is less than min." if @target < min
    #  || @target < min # FIXME - catch the prior stair
    return from_idx if @target == min

    mid_idx = from_idx + ((to_idx - from_idx) / 2)
    mid_val = @runes[mid_idx]


    return mid_idx if mid_val == @target
    return mid_idx if mid_idx == from_idx
    # mid_idx == to_idx # FIXME - at this point, get the next lowest idx

    if mid_val > @target
      tree(from_idx, mid_idx)
    else # mid_val < @target
      tree(mid_idx, to_idx)
    end
  end
  # def tree(from_idx=0, to_idx=@count-1)
  #   return if @count == 0

  #   @i += 1
  #   min = @runes[from_idx]
  #   max = @runes[to_idx]
  #   puts "Searching from #{min}[#{from_idx}] → #{max}[#{to_idx}] for #{@target}"

  #   return if @target > max || @target < min
  #   return from_idx if @target == min
  #   return to_idx if @target == max

  #   mid_idx = from_idx + ((to_idx - from_idx) / 2)
  #   mid_val = @runes[mid_idx]

  #   return mid_idx if mid_val == @target
  #   return if mid_idx == from_idx || mid_idx == to_idx

  #   if mid_val > @target
  #     tree(from_idx, mid_idx)
  #   else # mid_val < @target
  #     tree(mid_idx, to_idx)
  #   end
  # end
end

def greatest_step_within(runes, target)
  DivineTree.find(runes, target)
end
# def divine_step(runes, target)
#   DivineTree.find(runes, target)
# end




# ===========================================================================
# Trials of the Oracle — run with:  ruby oracle_ladder.rb
# ===========================================================================
require "minitest/autorun"

# class OracleLadderTest < Minitest::Test
#   def setup
#     @ladder = [2, 5, 8, 12, 16, 23, 38, 56, 72, 91]
#   end

#   def test_finds_a_rune_in_the_middle
#     assert_equal 5, divine_step(@ladder, 23)
#   end

#   def test_finds_the_first_step
#     assert_equal 0, divine_step(@ladder, 2)
#   end

#   def test_finds_the_last_step
#     assert_equal 9, divine_step(@ladder, 91)
#   end

#   def test_silent_when_rune_absent
#     assert_nil divine_step(@ladder, 50)
#   end

#   def test_silent_below_the_staircase
#     assert_nil divine_step(@ladder, -4)
#   end

#   def test_silent_above_the_staircase
#     assert_nil divine_step(@ladder, 999)
#   end

#   def test_empty_staircase
#     assert_nil divine_step([], 7)
#   end

#   def test_single_step_present
#     assert_equal 0, divine_step([42], 42)
#   end

#   def test_single_step_absent
#     assert_nil divine_step([42], 7)
#   end

#   def test_vast_staircase
#     runes = (0...1_000_000).map { |i| i * 2 }   # even numbers, sorted
#     assert_equal 500_000, divine_step(runes, 1_000_000)
#     assert_nil divine_step(runes, 999_999)      # odd — not present
#   end
# end

class OracleLandingTest < Minitest::Test
  def setup
    @ladder = [2, 5, 8, 12, 16, 23, 38, 56, 72, 91]
  end

  def test_exact_rune_returns_its_own_step
    assert_equal 5, greatest_step_within(@ladder, 23)
  end

  def test_between_steps_drops_to_the_lower
    assert_equal 4, greatest_step_within(@ladder, 20)   # 16 @ 4, below 23
  end

  def test_just_below_a_step_takes_the_one_before
    assert_equal 6, greatest_step_within(@ladder, 55)   # 38 @ 6, below 56
  end

  def test_just_after_a_step_takes_the_one_before
    assert_equal 7, greatest_step_within(@ladder, 57)
  end

  def test_exact_first_step
    assert_equal 0, greatest_step_within(@ladder, 2)
  end

  def test_below_the_whole_staircase_is_silence
    assert_nil greatest_step_within(@ladder, 1)
  end

  def test_exact_last_step
    assert_equal 9, greatest_step_within(@ladder, 91)
  end

  def test_above_the_whole_staircase_takes_the_top
    assert_equal 9, greatest_step_within(@ladder, 999)
  end

  def test_empty_staircase
    assert_nil greatest_step_within([], 7)
  end

  def test_single_step_target_above
    assert_equal 0, greatest_step_within([42], 100)
  end

  def test_single_step_target_exact
    assert_equal 0, greatest_step_within([42], 42)
  end

  def test_single_step_target_below
    assert_nil greatest_step_within([42], 7)
  end

  def test_vast_staircase
    runes = (0...1_000_000).map { |i| i * 2 }   # evens, sorted
    assert_equal 500_000, greatest_step_within(runes, 1_000_001) # floor = 1_000_000
    assert_equal 499_999, greatest_step_within(runes, 999_999)   # floor = 999_998
    assert_nil greatest_step_within(runes, -1)
  end
end
