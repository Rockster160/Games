require 'pry'

# Renders a scatter chart from 2D points produced by one or more algorithms.
# Mirrors the style of svg_builder.rb: build, auto-scale, write file, open in Safari.

DEFAULT_PALETTE = %w[steelblue crimson #2BAE66 darkorange #8E44AD #16A085 #E67E22 #34495E].freeze

# Build a series hash from a raw array of [x, y] points.
#   series([[0,0], [1,2], [2,1]], name: 'a', connect: true)
def series(points, name: nil, connect: false, color: nil, radius: nil)
  { name: (name || 'series'), points: points, connect: connect,
    color: color, radius: radius }
end

# Build a series hash from an algorithm.
#   series_from_algo(2000, :lissajous, a: 5, b: 4)
#   series_from_algo(1500, :spiral, name: 'spiral A', connect: true, color: 'crimson')
def series_from_algo(total_points, method, *args, name: nil, connect: false,
                     color: nil, radius: nil, **kwargs)
  points = total_points.times.map { |i| send(method, i, *args, **kwargs) }
  { name: (name || method.to_s), points: points, connect: connect,
    color: color, radius: radius }
end

# Convenience: run one algorithm and chart it.
def chart_from_algo(total_points, method, *args, **kwargs)
  draw_chart([series_from_algo(total_points, method, *args, **kwargs)])
end

# Draw one or more series on the same auto-scaled chart.
#   draw_chart([series_a, series_b], title: 'compare')
def draw_chart(series, width: 1000, height: 700, margin: 40,
               default_radius: 1.5, title: nil, grid: true,
               legend: true, file: 'point_chart.svg')
  raise ArgumentError, "no series" if series.empty?
  series.each_with_index do |s, idx|
    s[:color]  ||= DEFAULT_PALETTE[idx % DEFAULT_PALETTE.size]
    s[:radius] ||= default_radius
    raise ArgumentError, "series #{idx} has no points" if s[:points].nil? || s[:points].empty?
  end

  all_points = series.flat_map { |s| s[:points] }
  xs = all_points.map { |p| p[0].to_f }
  ys = all_points.map { |p| p[1].to_f }

  min_x, max_x = xs.min, xs.max
  min_y, max_y = ys.min, ys.max

  span_x = (max_x - min_x).to_f
  span_y = (max_y - min_y).to_f
  span_x = 1.0 if span_x.zero?
  span_y = 1.0 if span_y.zero?

  # Pad the data range a little so points don't sit on the edge.
  pad_x = span_x * 0.05
  pad_y = span_y * 0.05
  data_min_x = min_x - pad_x
  data_max_x = max_x + pad_x
  data_min_y = min_y - pad_y
  data_max_y = max_y + pad_y

  inner_w = width  - 2 * margin
  inner_h = height - 2 * margin

  # Uniform scale (square pixels) so shapes don't get squashed.
  scale = [inner_w / (data_max_x - data_min_x),
           inner_h / (data_max_y - data_min_y)].min

  used_w = (data_max_x - data_min_x) * scale
  used_h = (data_max_y - data_min_y) * scale
  off_x = margin + (inner_w - used_w) / 2.0
  off_y = margin + (inner_h - used_h) / 2.0

  to_px = lambda do |x, y|
    px = off_x + (x - data_min_x) * scale
    # Flip Y so positive points up.
    py = height - (off_y + (y - data_min_y) * scale)
    [px, py]
  end

  puts "Series: #{series.size}  Total points: #{all_points.size}  X:[#{min_x.round(3)}, #{max_x.round(3)}]  Y:[#{min_y.round(3)}, #{max_y.round(3)}]  scale=#{scale.round(3)}"
  series.each { |s| puts "  - #{s[:name]}: #{s[:points].size} pts, color=#{s[:color]}, connect=#{s[:connect]}" }

  svg = +%(<svg xmlns="http://www.w3.org/2000/svg" width="#{width}" height="#{height}" viewBox="0 0 #{width} #{height}" style="background:#FAFAFA;">\n)

  if grid
    svg << grid_svg(data_min_x, data_max_x, data_min_y, data_max_y, to_px, width, height, margin)
  end

  if title
    svg << %(<text x="#{width / 2}" y="#{margin / 2 + 4}" text-anchor="middle" font-size="14" fill="#333" font-family="Helvetica,Arial,sans-serif">#{title}</text>\n)
  end

  series.each do |s|
    points = s[:points]
    color  = s[:color]
    radius = s[:radius]
    if s[:connect] && points.size > 1
      d = points.each_with_index.map do |(x, y), i|
        px, py = to_px.call(x, y)
        "#{i.zero? ? 'M' : 'L'}#{px.round(2)},#{py.round(2)}"
      end.join(' ')
      svg << %(<path d="#{d}" fill="none" stroke="#{color}" stroke-width="1.2"><title>#{s[:name]}</title></path>\n)
    end

    next if s[:connect] && radius <= 0
    points.each do |x, y|
      px, py = to_px.call(x, y)
      svg << %(<circle cx="#{px.round(2)}" cy="#{py.round(2)}" r="#{radius}" fill="#{color}"><title>#{s[:name]} (#{x.round(3)}, #{y.round(3)})</title></circle>\n)
    end
  end

  svg << legend_svg(series, width, margin) if legend && series.size > 1

  svg << "</svg>\n"

  File.write(file, svg)
  `open -a Safari #{file}`
end

def grid_svg(min_x, max_x, min_y, max_y, to_px, width, height, margin)
  out = +''
  # Axes at zero if visible, otherwise at the chart edge.
  axis_x = (min_x..max_x).include?(0) ? 0 : min_x
  axis_y = (min_y..max_y).include?(0) ? 0 : min_y

  # Tick marks: ~10 across each axis.
  x_step = nice_step((max_x - min_x) / 10.0)
  y_step = nice_step((max_y - min_y) / 10.0)

  x = (min_x / x_step).ceil * x_step
  while x <= max_x
    px, _ = to_px.call(x, axis_y)
    out << %(<line x1="#{px.round(2)}" y1="#{margin}" x2="#{px.round(2)}" y2="#{height - margin}" stroke="#EEE" stroke-width="1" />\n)
    out << %(<text x="#{px.round(2)}" y="#{height - margin + 12}" font-size="9" text-anchor="middle" fill="#888" font-family="Helvetica,Arial,sans-serif">#{fmt(x)}</text>\n)
    x += x_step
  end

  y = (min_y / y_step).ceil * y_step
  while y <= max_y
    _, py = to_px.call(axis_x, y)
    out << %(<line x1="#{margin}" y1="#{py.round(2)}" x2="#{width - margin}" y2="#{py.round(2)}" stroke="#EEE" stroke-width="1" />\n)
    out << %(<text x="#{margin - 4}" y="#{py.round(2) + 3}" font-size="9" text-anchor="end" fill="#888" font-family="Helvetica,Arial,sans-serif">#{fmt(y)}</text>\n)
    y += y_step
  end

  # Heavier axis lines through zero if shown.
  if (min_x..max_x).include?(0)
    px, _ = to_px.call(0, axis_y)
    out << %(<line x1="#{px.round(2)}" y1="#{margin}" x2="#{px.round(2)}" y2="#{height - margin}" stroke="#CCC" stroke-width="1" />\n)
  end
  if (min_y..max_y).include?(0)
    _, py = to_px.call(axis_x, 0)
    out << %(<line x1="#{margin}" y1="#{py.round(2)}" x2="#{width - margin}" y2="#{py.round(2)}" stroke="#CCC" stroke-width="1" />\n)
  end
  out
end

def legend_svg(series, width, margin)
  row_h = 16
  box_w = 150
  x = width - margin - box_w
  y = margin + 4
  out = +%(<g font-family="Helvetica,Arial,sans-serif" font-size="11">\n)
  out << %(<rect x="#{x - 8}" y="#{y - 12}" width="#{box_w}" height="#{series.size * row_h + 8}" fill="white" fill-opacity="0.85" stroke="#DDD" />\n)
  series.each_with_index do |s, i|
    cy = y + i * row_h
    out << %(<circle cx="#{x + 4}" cy="#{cy - 4}" r="5" fill="#{s[:color]}" />\n)
    out << %(<text x="#{x + 16}" y="#{cy}" fill="#333">#{s[:name]}</text>\n)
  end
  out << "</g>\n"
  out
end

def nice_step(raw)
  return 1.0 if raw <= 0
  exp = Math.log10(raw).floor
  base = 10.0**exp
  frac = raw / base
  nice = if frac < 1.5 then 1
         elsif frac < 3 then 2
         elsif frac < 7 then 5
         else 10
         end
  nice * base
end

def fmt(n)
  if n == n.to_i && n.abs < 1e6
    n.to_i.to_s
  else
    ("%.3g" % n)
  end
end

# ---------------------------------------------------------------------------
# Example algorithms — each returns [x, y]. Plug new ones in the same shape.
# ---------------------------------------------------------------------------

def lissajous(i, a: 3, b: 2, delta: Math::PI / 2, n: 1000)
  t = (i.to_f / n) * 2 * Math::PI
  [Math.sin(a * t + delta), Math.sin(b * t)]
end

def rose(i, k: 5, n: 2000)
  t = (i.to_f / n) * 2 * Math::PI
  r = Math.cos(k * t)
  [r * Math.cos(t), r * Math.sin(t)]
end

def spiral(i, turns: 6, n: 1500)
  t = (i.to_f / n) * turns * 2 * Math::PI
  r = t / (turns * 2 * Math::PI)
  [r * Math.cos(t), r * Math.sin(t)]
end

# Clifford attractor — deterministic chaos.
@clifford_state = nil
def clifford(i, a: -1.4, b: 1.6, c: 1.0, d: 0.7)
  @clifford_state = [0.1, 0.1] if i.zero? || @clifford_state.nil?
  x, y = @clifford_state
  nx = Math.sin(a * y) + c * Math.cos(a * x)
  ny = Math.sin(b * x) + d * Math.cos(b * y)
  @clifford_state = [nx, ny]
  [nx, ny]
end

# Random walk in 2D.
@walk_state = nil
def random_walk(i, step: 1.0)
  @walk_state = [0.0, 0.0] if i.zero? || @walk_state.nil?
  angle = rand * 2 * Math::PI
  @walk_state[0] += step * Math.cos(angle)
  @walk_state[1] += step * Math.sin(angle)
  @walk_state.dup
end

# ---------------------------------------------------------------------------
# Pick what to run (comment / uncomment).
# ---------------------------------------------------------------------------

# Single algorithm:
# chart_from_algo(2000, :lissajous, a: 5, b: 4, delta: Math::PI / 3, n: 2000)
# chart_from_algo(20_000, :clifford)

# Multiple algorithms on the same chart:
# draw_chart([
#   series_from_algo(2000, :lissajous, a: 5, b: 4, name: 'lissajous 5:4', connect: true),
#   series_from_algo(2000, :rose,      k: 7,       name: 'rose k=7',      connect: true),
#   series_from_algo(1500, :spiral,    turns: 6,   name: 'spiral',        connect: true),
# ], title: 'Parametric curves')

def exact(c)
  (c * 9.0 / 5.0) + 32.0
end

def approx(c)
  (c * 2.0) + 30.0
end



draw_chart([
  series((-10..40).map { |c| [c, exact(c)] }, name: "Exact", color: "steelblue", connect: true),
  series((-10..40).map { |c| [c, approx(c)] }, name: "Approx", color: "orange", connect: true),
  # series([[0,1], [1,2], [2,1]], name: "", connect: true),
  # series([[0,4], [3,2], [6,1]], name: "", connect: true),
])
