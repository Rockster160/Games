puts "\r\e[K\e[32mLoaded!\e[0m"
load("/Users/rocco/.pryrc")

options = {}
ARGV.reject! do |arg|
  if arg.start_with?("-")
    key, value = arg.gsub(/^-{1,2}/, "").split("=", 2)
    options[key.to_sym] = value
    true
  else
    false
  end
end
ARG_FLAGS = options
ENV["RAILS_CONSOLE"] = "true" if ENV["RAILS_CONSOLE"].nil?

begin
  $local = true
  if File.file?(ARGV[0])
    script_file = ARGV.shift

    script_dir = script_file[/.*?\/code\/[^\/]*?/].presence
    script_dir ||= script_file[/(.*?)\/app(?:\/|$)/, 1].presence
    script_dir = "#{script_dir}/" unless script_dir.nil?
    pryrc_path = "#{script_dir}.pryrc"
    load(pryrc_path) if File.file?(pryrc_path)

    script_code = File.read(script_file)
    eval(script_code, TOPLEVEL_BINDING, script_file)
  else
    script_code = ARGV.shift
    eval(script_code, TOPLEVEL_BINDING)
  end
rescue StandardError => e
  puts "\e[31m[#{e.class}] #{e.message}\e[0m"
  lines = e.backtrace.select { |line| line.include?("app/") }.map { |line|
    rails_root = ::Object.const_defined?("Rails") ? "#{Rails.root}/" : "root/"
    line.gsub(/^.*?#{rails_root}\/?/, "").gsub(/(app)?\/app\//, "app/").gsub(":in `", " '")
  }
  puts "\e[90m  #{lines.join("\n  ")}\e[0m"
end
