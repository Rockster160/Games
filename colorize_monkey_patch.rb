# require("/Users/rocco/code/games/colorize_monkey_patch.rb") && String.prepend(Colorizer)

# TODO: Background colors
# TODO: Support adding custom colors/aliases
# TODO: Maybe? Have things like bold/underline/modes assigned as an ivar so they stack
# * Maybe also assign color and bg as ivars so they can stack as well

# Color arg types:
# * Symbol (name)
# * Array (rgb)
# * Integer (code)
# * String (hex) -- Detect if hex - optional #, then either 3 or 6 b16 chars
# * String (raw escape code) -- Need to detect, basically just check "\e["
# * String (name) -- Fallback from hex/escape codes

# TODO:
# String.register_color(
#   orange: [250, 135, 20],
#   rocco: [1, 96, 255],
#   offgreen: [50, 150, 50],
#   offred: [150, 50, 50],
#   grey: 90, # Single codes
#   blue: :rocco, # Can overwrite color names
#   silver: "#C0C0C0", # Hex colors
#   # Should support any/all of the regular color arg types
# )

# TODO:
# "".red.background(:blue)
# "".rgb(250, 135, 20)
# "".background(250, 135, 20)
# "".color(:red)
# "".color("#FF0000") -- Need to detect hex vs escape codes
# "".color(250, 135, 20)

# @@mode_codes ||= {
#   default:          0, # Turn off all attributes
#   bold:             1,
#   dim:              2,   -- Other modes?
#   italic:           3,   -- Other modes?
#   underline:        4,   -- Other modes?
#   blink:            5,   -- Other modes?
#   blink_slow:       5,   -- Other modes?
#   blink_fast:       6,   -- Other modes?
#   invert:           7,   -- Other modes?
#   hide:             8,   -- Other modes?
#   strike:           9,   -- Other modes?
#   double_underline: 20,  -- Other modes?
#   reveal:           28,  -- Other modes?
#   overlined:        53   -- Other modes?
# }

# module ColorizerRefinement
#   refine String do
#     include Colorizer
#   end
# end
# using ColorizerRefinement



  # def hex_to_rgb(hex)
  #   clean_hex = hex.to_s[/^#?([0-9a-f]{3}[0-9a-f]{3}?)$/i, 1]
  #   return if clean_hex.nil?

  #   parts = clean_hex.length == 3 ? clean_hex.split("").map { |c| c*2 } : clean_hex.scan(/.{2}/)
  #   parts.map { |rgb| rgb.to_i(16) }
  # end

  # def rgb_to_esc(r, g, b)
  # end

module Colorizer
  attr_accessor :color, :bg_color, :mode

  COLOR_CODES = {
    rocco:      "\e[38;2;1;96;255m",
    orange:     "\e[38;2;250;135;20m",
    offgreen:   "\e[38;2;50;150;50m",
    offred:     "\e[38;2;150;50;50m",
    grey:       90,
    black:       0,
    red:         1,
    green:       2,
    yellow:      3,
    blue:        4,
    light_blue: 94,
    dark_blue:   4,
    magenta:     5,
    purple:      5,
    cyan:        6,
    white:       7,
  }.tap { |h| h[:blue] = h[:rocco] }

  # def register(new_colors)
  #   new_colors.each do |name, color|

  #   end
  # end

  def colorize!(*args)
    color = args[0] if args.length == 1

    mod = color if color.is_a?(String)
    mod ||= if color.is_a?(Symbol)
      if COLOR_CODES.key?(color)
        COLOR_CODES[color]
      else
        COLOR_CODES[color.to_s.delete(/^light_/, "")]&.then { |n| n.is_a?(Integer) ? n+60 : n }
      end
    end
    mod += 30 if mod < 10
    "#{mod}#{self}\e[0m"
  end

  def bold = self.sub(/\e\[([\d;]+)m/, "\e[\\1;1m")
  def underline = self.sub(/\e\[([\d;]+)m/, "\e[\\1;4m")
  def uncolorize(soft=nil)
    if soft
      self.sub(/^\e\[([\d;]+)m/, "")
    else
      self.gsub(/\e\[([\d;]+)m/, "")
    end
  end

  COLOR_CODES.each { |code, modifier|
    if modifier.is_a?(Integer) && modifier < 10
      define_method("light_#{code}") { "\e[#{modifier+90}m#{self.uncolorize(:soft)}\e[0m" }
    end
    define_method(code) {
      mod = modifier < 10 ? modifier+30 : modifier if modifier.is_a?(Integer)
      mod = mod ? "\e[#{mod}m" : modifier
      "#{mod}#{self.uncolorize(:soft)}\e[0m"
    }
  }
end
