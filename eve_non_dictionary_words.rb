# ruby /Users/zoro/code/games/eve_non_dictionary_words.rb
DAYS = 30
# ls /Users/zoro/imessage_export/ | grep 755
CONVERSATIONS = [
  # Add phone numbers here with a no-commit
]

raise "No conversations specified! Add phone numbers to the CONVERSATIONS array in #{__FILE__}." if CONVERSATIONS.empty?

require "date"
require "set"
require "/Users/zoro/code/games/message_parser.rb"
require "/Users/zoro/code/games/dictionary.rb"

dir = "/Users/zoro/imessage_export"

# Refresh the export unless USE_CACHE is set
if ENV["USE_CACHE"].nil?
  puts "\e[33mResetting cache!\e[0m"
  puts `rm -rf #{dir}; imessage-exporter -f txt`
else
  puts "\e[33mUsing cache!\e[0m"
end

Message.from_file(*CONVERSATIONS.map { |f| "#{dir}/#{f}" })

# Date range — override via CLI args or env, default to the last 30 days
start_date = (ARGV[0] || ENV["START_DATE"] || (Date.today - DAYS).to_s)
end_date   = (ARGV[1] || ENV["END_DATE"]   || Date.today.to_s)
start_date = Date.parse(start_date)
end_date   = Date.parse(end_date)

puts "\e[36mDate range: #{start_date} → #{end_date}\e[0m"

eve_messages = Message.messages.select do |m|
  next unless (start_date..end_date).cover?(m.timestamp.to_date)

  m.from.match?(/mom|eve|755/i)
end

puts "\e[36mEve messages in range: #{eve_messages.length}\e[0m"

unique_words = eve_messages.each_with_object(Set.new) { |m, set|
  m.body.downcase.scan(/[a-z']+/).each { |w| set << w.gsub(/\A'+|'+\z/, "") }
}.reject(&:empty?)

dict = Set.new(Dictionary.words)
non_dictionary = unique_words.reject { |w| dict.include?(w) }.sort

puts "\e[36mUnique words: #{unique_words.length} | Not in dictionary: #{non_dictionary.length}\e[0m"
puts non_dictionary

non_dictionary
