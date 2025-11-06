require("/Users/rocco/code/games/tools.rb")
require("/Users/rocco/code/games/colorize_monkey_patch.rb") && String.prepend(Colorizer)

# Usage:
# ruby convert_colors.rb hex 255 0 0
# ruby convert_colors.rb rgb "#FF0000"

UsageError = Class.new(StandardError)
InputError = Class.new(StandardError)

def _BAD!(msg)
  raise UsageError, msg
end

def usage
  puts "Usage:".grey
  puts "  ruby /Users/rocco/code/games/convert_colors.rb hex 255 0 0".grey
  puts "  ruby /Users/rocco/code/games/convert_colors.rb rgb #FF0000".grey
  puts "  hex 255 0 0".grey
  puts "  rgb #FF0000".grey
end

begin
  form = ARGV[0]&.to_sym
  vals = ARGV[1..-1].map { |s| s.to_s.strip.gsub(/,$/, "") }
  _BAD!("First input must be `rgb` to `hex`") unless [:hex, :rgb].include?(form)

  if form == :hex
    _BAD!("Must provide 3 RGB values") unless vals.length == 3
    _BAD!("RGB values must be integers") unless vals.join(",") == vals.map(&:to_i).join(",")
    vals.map!(&:to_i)
    _BAD!("RGB values must be between 0 and 255") unless vals.all? { |c| c.between?(0, 255) }
  elsif form == :rgb
    _BAD!("Must provide a single hex value\n(Note: \"#\" will comment out the rest of your input if not quoted or escaped.)") unless ARGV.length == 2
    hex = ARGV[1]
    _BAD!("Hex value must match #{"/#?[0-9a-f]{3,6}/i".orange}") unless hex.match?(/\A#?\h{3}(\h{3})?\z/)
  end

  if form == :hex
    hex = Tools.rgb_to_hex(*vals)
    puts Tools.pigment(hex, hex)
  elsif form == :rgb
    hex = vals.first
    r, g, b = Tools.hex_to_rgb(hex)
    puts Tools.pigment(hex, "rgb(#{r}, #{g}, #{b})")
  end
rescue InputError => e
  puts "args:#{ARGV.inspect}".grey
  puts "Input Error: #{e.message}".red
rescue UsageError => e
  puts "args:#{ARGV.inspect}".grey
  puts "Usage: #{e.message}".yellow
rescue StandardError => e
  puts "args:#{ARGV.inspect}".grey
  puts "Error: [#{e.class}] #{e.message}".red
  usage
end
