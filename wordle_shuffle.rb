# [bread]
# dream-ygggb
# dread-bgggg (Black now despite the last letter being "d")

require "pry-rails"
require "/Users/zoro/code/games/dictionary.rb"
# ARGV[0]
# 🟩⬛🟨
class Word
  attr_accessor :green, :yellow, :black

  def initialize
    @green = Array.new(5) { "*" }
    @black = Array.new(5) { [] } # Each item is a list of letters NOT in that spot
    @yellow = Array.new(5) { [] } # Each item is a list of letters NOT in that spot
  end

  def filter(attempt_mind)
    if attempt_mind.include?("⬛") || attempt_mind.include?("🟨")
      attempt = attempt_mind[/^\w+/].upcase
      mind = attempt_mind[/\W+$/]
    else
      attempt, mind = attempt_mind.upcase.split("-")
    end

    attempt.split("").each_with_index do |letter, idx|
      case (mind || [])[idx] || "B"
      when "🟩", "G" then @green[idx] = letter
      when "⬛", "B" then @black[idx] << letter
      when "🟨", "Y" then @yellow[idx] << letter
      end
    end
  end

  def to_s
    @green.join
  end

  def expanded
    # require("pry-rails").tap { binding.pry }
    matrix.transpose.map(&:uniq).map { |row|
      if row.length == 1
        "\e[42m#{row.first} "
      else
        "\e[33m* \e[33m#{row.join}\e[0m - \e[31m#{(("A".."Z").to_a - row).join}"
      end
    }.join("\e[0m\n") + "\e[0m"
    # 5.times.map { |idx|
    #   char = possibles_at_char(idx)
    #   if char.length == 1
    #     "\e[42m#{char.first} "
    #   elsif char.length < 15
    #     "\e[33m* \e[33m#{char.join}"
    #   else
    #     "\e[33m* \e[31m#{(("A".."Z").to_a - char).join}"
    #   end
    # }.join("\e[0m\n") + "\e[0m"
    # [].tap { |lines|
    #   lines << @green.map { |c| c == "*" ? "\e[33m*" : "\e[42m#{c}" }.join("\e[0m")
    # }.join("\e[0m\n") + "\e[0m"
  end

  def possibles
    5.times.map { |idx| possibles_at_char(idx) }
  end

  def matrix
    possibles.then { |mx|
      yellows = @yellow.flatten.uniq
      x = mx.dup
      f = mx.shift.product(*mx)
      # $done || ($done ||= true) && require("pry-rails").tap { binding.pry }
      f.select { |chars|
        # Either there are no yellows, or all the yellows are included in the chars
        yellows.none? || yellows.all? { |char| chars.include?(char) }
      }
    }
  end

  def possibilities
    matrix.map(&:join).sort_by { |word|
      word.split("").each_cons(2).map(&:join).sum { |str| Dictionary.frequency(str) }
      # 5.times.sum { |n|
      #   word.split("").each_cons(n+1).map(&:join).sum { |str| Dictionary.frequency(str) }
      # }
    }
    # matrix.map(&:join).sort_by { |word|
      # -(Dictionary.bigrams.index(word) || 0)
    # }.sort_by { |word|
    #   -(Dictionary.trigrams.index(word) || 0)
    # }.sort_by { |word|
    #   -(Dictionary.quadgrams.index(word) || 0)
    # }.sort_by { |word|
    #   -(Dictionary.quintgrams.index(word) || 0)
    # }
    # Sort by quint, quad, tri, bi, freq
  end

  def possibles_at_char(idx)
    return [@green[idx]] unless @green[idx] == "*"
    # Letter will be black if there is the SAME letter as a yellow elsewhere
    ("A".."Z").to_a - @black[idx] - @yellow[idx] - (@black.flatten - @yellow.flatten)
  end
end

word = Word.new

if ARGV == 0
  puts "🟩⬛🟨"
else
  ARGV.each do |arg|
    next if arg.downcase == "-c"
    word.filter(arg)
  end
end

# float⬛⬛⬛⬛⬛ miner⬛🟨🟨🟨🟨 chest⬛⬛🟨⬛⬛ reign🟨🟨🟩⬛🟨
if ARGV.include?("-d")
  puts word.expanded
else
  puts word
end
if ARGV.include?("-c")
  print "\e[33m"
  puts word.possibilities
  print "\e[0m"
  puts "Possibilities: #{word.possibilities.length}"
end
if ARGV.include?("-C")
  print "\e[32m"
  puts File.read("/Users/zoro/code/games/test.wordle.words").split("\n") & word.possibilities.map(&:downcase)
  print "\e[0m"
end
if ARGV.include?("-D")
  print "\e[94m"
  # emoji
  puts Dictionary.words_at_length(5).map(&:downcase) & word.possibilities.map(&:downcase)
  print "\e[0m"
end
