Dir.chdir(Dir.pwd)

puts(
  # dirpwd: Dir.pwd,
  pwd: ENV["PWD"],
  # file: __FILE__,
  # dir: __dir__,
  argv: ARGV,
)
