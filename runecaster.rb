# Runecaster

# A wizard casts spells by chanting a string of runes. Write cast(incantation, mana:,
# immune: nil) that returns the total damage as an integer.

# The runes

# ┌──────┬───────────┬──────────────┐
# │ Rune │  Element  │ Base damage  │
# ├──────┼───────────┼──────────────┤
# │ F    │ fire      │ 3            │
# ├──────┼───────────┼──────────────┤
# │ I    │ ice       │ 2            │
# ├──────┼───────────┼──────────────┤
# │ L    │ lightning │ 4            │
# ├──────┼───────────┼──────────────┤
# │ E    │ echo      │ (see rule 4) │
# └──────┴───────────┴──────────────┘

# The rules, applied in this order

# 1. Mana. Every rune costs 1 mana, except E, which costs 2. Mana is counted on the
#     incantation exactly as it was chanted. If the total cost is more than mana, the
#     spell fizzles and does 0 damage.
# 2. Annihilation. A F directly touching an I cancels out, and both are removed. Keep
#     going until no F touches an I, because removing a pair can push new runes together
#     (FIIF → IF → nothing). E and L sit between runes and stop them touching.
# 3. Chains. After annihilation, a run of the same element rune forms a chain. Each rune
#     in a chain hits 1 harder than the one before it: FFF = 3 + 4 + 5 = 12. Runes pushed
#     together by annihilation chain as well.
# 4. Echo. Each E repeats the damage of the closest chain to its left, as that chain
#     actually dealt it. Several Es in a row each repeat that same chain. An E with no
#     chain to its left does nothing.
# 5. Immunity. If the target is immune to an element, chains of that element deal 0.
#     Echoes of those chains deal 0 too.

# Specs

# ┌─────┬─────────────┬──────┬────────────┬────────┐
# │  #  │ Incantation │ mana │   immune   │ Damage │
# ├─────┼─────────────┼──────┼────────────┼────────┤
# │ 1   │ "F"         │ 10   │            │ 3      │
# ├─────┼─────────────┼──────┼────────────┼────────┤
# │ 2   │ "FFF"       │ 10   │            │ 12     │
# ├─────┼─────────────┼──────┼────────────┼────────┤
# │ 3   │ "LLI"       │ 10   │            │ 11     │
# ├─────┼─────────────┼──────┼────────────┼────────┤
# │ 4   │ "FI"        │ 10   │            │ 0      │
# ├─────┼─────────────┼──────┼────────────┼────────┤
# │ 5   │ "FIF"       │ 10   │            │ 3      │
# ├─────┼─────────────┼──────┼────────────┼────────┤
# │ 6   │ "FFIF"      │ 10   │            │ 7      │
# ├─────┼─────────────┼──────┼────────────┼────────┤
# │ 7   │ "FIIF"      │ 10   │            │ 0      │
# ├─────┼─────────────┼──────┼────────────┼────────┤
# │ 8   │ "LEE"       │ 10   │            │ 12     │
# ├─────┼─────────────┼──────┼────────────┼────────┤
# │ 9   │ "ELL"       │ 10   │            │ 9      │
# ├─────┼─────────────┼──────┼────────────┼────────┤
# │ 10  │ "FEI"       │ 10   │            │ 8      │
# ├─────┼─────────────┼──────┼────────────┼────────┤
# │ 11  │ "LLELL"     │ 10   │            │ 27     │
# ├─────┼─────────────┼──────┼────────────┼────────┤
# │ 12  │ "FFFF"      │ 3    │            │ 0      │
# ├─────┼─────────────┼──────┼────────────┼────────┤
# │ 13  │ "LEE"       │ 4    │            │ 0      │
# ├─────┼─────────────┼──────┼────────────┼────────┤
# │ 14  │ "LEE"       │ 5    │            │ 12     │
# ├─────┼─────────────┼──────┼────────────┼────────┤
# │ 15  │ "LLFFE"     │ 10   │ :fire      │ 9      │
# ├─────┼─────────────┼──────┼────────────┼────────┤
# │ 16  │ "LLFFE"     │ 10   │ :lightning │ 14     │
# ├─────┼─────────────┼──────┼────────────┼────────┤
# │ 17  │ "IIFLLEFI"  │ 20   │            │ 20     │
# ├─────┼─────────────┼──────┼────────────┼────────┤
# │ 18  │ "FIEFFFIL"  │ 20   │ :ice       │ 11     │
# ├─────┼─────────────┼──────┼────────────┼────────┤
# │ 19  │ ""          │ 0    │            │ 0      │
# └─────┴─────────────┴──────┴────────────┴────────┘

# I got these numbers from a reference solver in the scratchpad, then worked several of
# them out by hand: 3, 10, 11, 15, 16, 17 and 18.

# Things to watch for

# - Spec 6: annihilation pushes two Fs together, and they chain.
# - Spec 10: E stops F and I from cancelling.
# - Specs 13 and 14: echo costs 2 mana, not 1.
# - Spec 18: the ice immunity is a trap. Every I gets annihilated anyway, and the leading
#   E has nothing to its left to echo.

# Bonus round, if you want more: add D (dispel), which deletes the rune right before it
# before annihilation happens. Write your own specs for it first, then implement it.
# Getting the specs right is half the exercise.

# A wizard casts spells by chanting a string of runes. Write cast(incantation, mana:,
# immune: nil) that returns the total damage as an integer.

# --------------------------------------------------------------------------------------------------


# The runes

# ┌──────┬───────────┬──────────────┐
# │ Rune │  Element  │ Base damage  │
# ├──────┼───────────┼──────────────┤
# │ F    │ fire      │ 3            │
# ├──────┼───────────┼──────────────┤
# │ I    │ ice       │ 2            │
# ├──────┼───────────┼──────────────┤
# │ L    │ lightning │ 4            │
# ├──────┼───────────┼──────────────┤
# │ E    │ echo      │ (see rule 4) │
# └──────┴───────────┴──────────────┘

# The rules, applied in this order

# 1. Mana. Every rune costs 1 mana, except E, which costs 2. Mana is counted on the
#     incantation exactly as it was chanted. If the total cost is more than mana, the
#     spell fizzles and does 0 damage.
# 2. Annihilation. A F directly touching an I cancels out, and both are removed. Keep
#     going until no F touches an I, because removing a pair can push new runes together
#     (FIIF → IF → nothing). E and L sit between runes and stop them touching.
# 3. Chains. After annihilation, a run of the same element rune forms a chain. Each rune
#     in a chain hits 1 harder than the one before it: FFF = 3 + 4 + 5 = 12. Runes pushed
#     together by annihilation chain as well.
# 4. Echo. Each E repeats the damage of the closest chain to its left, as that chain
#     actually dealt it. Several Es in a row each repeat that same chain. An E with no
#     chain to its left does nothing.
# 5. Immunity. If the target is immune to an element, chains of that element deal 0.
#     Echoes of those chains deal 0 too.

RUNES = {
  F: { element: :fire, dmg: 3, mana: 1 },
  I: { element: :ice, dmg: 2, mana: 1 },
  L: { element: :lightning, dmg: 4, mana: 1 },
  E: { element: :echo, dmg: :echo, mana: 2 }
}.freeze

def cast(incantation, mana: 0, immune: nil)
  # Mana
  cost = incantation.length + incantation.count("E")
  # require("pry-rails").tap { binding.pry }
  return 0 if cost > mana

  # Annihilation
  loop { break if incantation.sub!(/FI|IF/, "").nil? }

  # Chains
  damage = { fire: 0, ice: 0, lightning: 0 }
  last = nil
  chain = []
  incantation.chars.each do |rune|
    spell = RUNES[rune.to_sym]

    if spell[:dmg] == :echo
      chain_dmg = chain.sum { |r| r[:dmg] }
      damage[last[:element]] += chain_dmg if last
      puts " >E> #{last[:element]} (#{chain_dmg})" if last
      # chain = [last] if last
    else
      dmg = spell[:dmg]
      if last && last[:element] == spell[:element]
        dmg = last[:dmg] + 1
      else
        chain = []
      end

      damage[spell[:element]] += dmg
      last = { dmg: dmg, element: spell[:element] }
      chain << last
      puts " + #{spell[:element]} (#{dmg})"
    end
  end

  # Immunity
  damage[immune] = 0 if immune

  damage.values.sum
end


require "minitest/autorun"

class RunecasterTest < Minitest::Test
  # def setup
  #   @ladder = [2, 5, 8, 12, 16, 23, 38, 56, 72, 91]
  # end

  def test_1_F
    assert_equal 3, cast("F", mana: 10)
  end

  def test_2_FFF
    assert_equal 12, cast("FFF", mana: 10)
  end

  def test_3_LLI
    assert_equal 11, cast("LLI", mana: 10)
  end

  def test_4_FI
    assert_equal 0, cast("FI", mana: 10)
  end

  def test_5_FIF
    assert_equal 3, cast("FIF", mana: 10)
  end

  def test_6_FFIF
    assert_equal 7, cast("FFIF", mana: 10)
  end

  def test_7_FIIF
    assert_equal 0, cast("FIIF", mana: 10)
  end

  def test_8_LEE
    assert_equal 12, cast("LEE", mana: 10)
  end

  def test_9_ELL
    assert_equal 9, cast("ELL", mana: 10)
  end

  def test_10_FEI
    assert_equal 8, cast("FEI", mana: 10)
  end

  def test_11_LLELL
    assert_equal 27, cast("LLELL", mana: 10)
  end

  def test_12_FFFF
    assert_equal 0, cast("FFFF", mana: 3)
  end

  def test_13_LEE
    assert_equal 0, cast("LEE", mana: 4)
  end

  def test_14_LEE
    assert_equal 12, cast("LEE", mana: 5)
  end

  def test_15_LLFFE
    assert_equal 9, cast("LLFFE", mana: 10, immune: :fire)
  end

  def test_16_LLFFE
    assert_equal 14, cast("LLFFE", mana: 10, immune: :lightning)
  end

  def test_17_IIFLLEFI
    assert_equal 20, cast("IIFLLEFI", mana: 20)
  end

  def test_18_FIEFFFIL
    assert_equal 11, cast("FIEFFFIL", mana: 20, immune: :ice)
  end

  def test_19_none
    assert_equal 0, cast("" , mana: 0)
  end
end
