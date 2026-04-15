dir = "/Users/zoro/imessage_export"
filenames = Dir.entries(dir).select { |file| file.include?("Hype in the Chat") || file.include?("Villagers") }
if ENV["USE_CACHE"].nil? || filenames.none? { |filename| !File.file?(filename) }
  puts "\e[33mResetting cache!\e[0m"
  puts `rm -rf /Users/zoro/imessage_export; imessage-exporter -f txt`
else
  puts "\e[33mUsing cache!\e[0m"
end

# ==================== Helpers ====================
require "/Users/zoro/code/games/message_parser.rb" # adds the Message class
require "/Users/zoro/code/games/imessage_table.rb" # adds helper method module
include IMessageTable # adds helper methods
# Extend message class to have wordle attrs
class Message
  attr_accessor :wordle_score, :wordle_day
end
def number_with_delimiter(number, delimiter = ",")
  number.to_s.reverse.gsub(/(\d{3})(?=\d)/, "\\1#{delimiter}").reverse
end
def first_wordle_date = @first_wordle_date ||= DateTime.new(2021, 6, 19)
def wordle_date(wordle_day) = first_wordle_date + wordle_day
def date_wordle(date) = (date - first_wordle_date).to_i
# / ==================== Helpers ====================

Message.from_file(*filenames.map { |filename| "#{dir}/#{filename}" })
messages = Message.messages

wordles = messages.select { |m|
  match = m.body.match(/Wordle (?<day>[\d,]*).*?(?<score>[\dX])\/6/)
  next if match.nil? || match[:score].nil?

  m.wordle_score = match[:score] == "X" ? 7 : match[:score].to_i
  m.wordle_day = match[:day].gsub(/[^\d]/, "").to_i
  true
}

def points(wordles)
  now = DateTime.now
  this_month = DateTime.new(now.year, now.month, 1).then { |m| m..((m >> 1) - 1) }
  this_month_days = this_month.then { |d| date_wordle(d.first)..date_wordle(d.last) }
  last_month = (this_month.first << 1).then { |m| m..((m >> 1) - 1) }
  last_month_days = last_month.then { |d| date_wordle(d.first)..date_wordle(d.last) }

  alltime_scores = { Rocco: 0, Saya: 0, Brendan: 0, Chelsea: 0 }
  month_scores = { Rocco: 0, Saya: 0, Brendan: 0, Chelsea: 0 }
  last_month_scores = { Rocco: 0, Saya: 0, Brendan: 0, Chelsea: 0 }
  author_wordles = { Rocco: [], Saya: [], Brendan: [], Chelsea: [] }

  wordles.each do |m|
    next if author_wordles[m.author].include?(m.wordle_day)
    author_wordles[m.author] << m.wordle_day
    next if m.wordle_score > 6

    alltime_scores[m.author] += 7 - m.wordle_score

    if last_month_days.cover?(m.wordle_day)
      last_month_scores[m.author] += 7 - m.wordle_score
    end

    if this_month_days.cover?(m.wordle_day)
      month_scores[m.author] += 7 - m.wordle_score
    end
  end

  puts " #{now.strftime("%B")} ".center(17, "-")
  month_scores.sort_by { |k,v| -v }.each do |name, score|
    puts pad_right("#{name}:", 8) + pad_left(number_with_delimiter(score), 6)
  end

  puts " #{last_month.first.strftime("%B")} ".center(17, "-")
  last_month_scores.sort_by { |k,v| -v }.each do |name, score|
    puts pad_right("#{name}:", 8) + pad_left(number_with_delimiter(score), 6)
  end

  puts " All Time ".center(17, "-")
  alltime_scores.sort_by { |k,v| -v }.each do |name, score|
    puts pad_right("#{name}:", 8) + pad_left(number_with_delimiter(score), 6)
  end
  puts "Last day: #{wordles.max_by { |m| m.wordle_day }.wordle_day}"
end
points(wordles)

def victories(messages)
  wordles = messages.select { |m| m.body.match?(/Wordle [\d,]*.*?[\dX]\/6/) }
  author_wordles = { Rocco: [], Saya: [], Brendan: [], Chelsea: [] }
  author_scores = { Rocco: [], Saya: [], Brendan: [], Chelsea: [] }
  grouped_scores = wordles.each_with_object({}) do |m, data|
    match = m.body.match(/Wordle (?<day>[\d,]*).*?(?<score>[\dX])\/6/)
    score = match[:score] == "X" ? 7 : match[:score].to_i
    author_wordles[m.author] << m
    author_scores[m.author] << score
    data[match[:day]] ||= {}
    data[match[:day]][m.author] = score
  end
  # {"219"=>{"Saya"=>4},
  #  "221"=>{"Saya"=>4},
  #  "247"=>{"Saya"=>4, "Rocco"=>5, "Brendan"=>6}}

  wins = {
    Rocco:   0,
    Brendan: 0,
    Saya:    0,
    Chelsea: 0,
    BRStie:  0,
    BRSCtie: 0,
    BStie:   0,
    RStie:   0,
    BRtie:   0,
    BSCtie:  0,
    RSCtie:  0,
    BRCtie:  0,
    BCtie:   0,
    RCtie:   0,
    SCtie:   0,
  }

  grouped_scores.each do |_day, scores|
    next unless (scores.keys & [:Rocco, :Saya]).length >= 2

    winning_score = scores.values.min
    winners = scores.select { |k,v| v == winning_score }
    if winners.length == 1
      wins[winners.keys.first] += 1
    else
      initials = winners.keys.map { |n| n.to_s[0] }
      wins["#{initials.sort.join("")}tie".to_sym] += 1
    end
  end

  is = {
    "R" => "Rocco",
    "S" => "Saya",
    "B" => "Brendan",
    "C" => "Chelsea",
  }
  wins.sort_by { |k,v| -v }.each do |win, count|
    if win.to_s.include?("tie")
      initials = win.to_s.sub(/tie/, "")
      names = initials.split("").map { |i| is[i] }
      puts "#{names.join(", ")} tied #{count} times"
    else
      puts "#{win} won #{count} times"
    end
  end
  puts "Last day: #{grouped_scores.keys.max { |day| day.gsub(/[^\d]/, "").to_i }}"
end
# victories(wordles)

def missed_days(wordles)
  days = wordles.map(&:wordle_day).uniq
  range = days.minmax.then {|n,x| n..x }
  author_days = { Rocco: [], Saya: [] }

  wordles.each do |m|
    author_days[m.author] << m.wordle_day if author_days.key?(m.author)
  end

  missed_days = {}
  range.each do |day|
    missed = []
    missed << "Rocco" unless author_days[:Rocco].include?(day)
    missed << "Saya" unless author_days[:Saya].include?(day)
    missed_days[day] = missed unless missed.empty?
  end

  missed_days.sort.each do |day, authors|
    puts "[#{wordle_date(day).strftime("%b %d")}] Wordle #{day}: #{authors.join(", ")} missed"
  end
end
# missed_days(wordles)

# require "pry-rails"; binding.pry
# Rocco won 136 times
# Brendan won 34 times
# Saya won 135 times
# Brendan, Rocco, Saya tied 19 times
# Brendan, Saya tied 18 times
# Rocco, Saya tied 130 times
# Brendan, Rocco tied 15 times

# puts grouped_scores.to_a.sort_by { |day_str, data| -day_str.gsub(/[^\d]/, "").to_i }.first(20).map { |day_str, data| "#{day_str} | Saya: #{data[:Saya] || "-"} | Rocco: #{data[:Rocco] || "-"}" }


# class String
#   def with_delim
#     self.gsub(/\B(?=(...)*\b)/, ',')
#   end
# end
# (219..1026).each




# failed_wordles = messages.select { |m| m.body.match?(/Wordle \d{1,3} X\/6/) }
# p (failed_wordles.each_with_object({}) do |m, data|
#   data[m.author] ||= 0
#   data[m.author] += 1
# end)

# author_wordles
# author_scores
# grouped_scores
# require "pry-rails"; binding.pry

# def table(array)
#   column_widths = array.map { |layer| layer.map { |cell| cell.to_s.length }.max }
#   array.each do |row|
#     row.each_with_index do |cell, col_index|
#       print cell.to_s.rjust(column_widths[col_index] + 2)  # Add 2 for padding
#     end
#     puts # Move to the next line after each row
#   end
# end

# ==== Averages
# d = author_scores.transform_values { |vs| { count: vs.length, avg: vs.sum / vs.length.to_f } }
# array = [[nil, :Count, :AVG], *d.map {|a,hash| [a, hash[:count], hash[:avg].round(3).to_s.ljust(5, "0")]}]
# table(array)
