#!/Users/zoro/.rbenv/shims/ruby
# READ-ONLY dry-run: shows what note_watcher.rb would do on startup.
# Uses prod DB snapshot (fed in via ARGV) — never opens the WebSocket,
# never PATCHes, never writes any local file.

require "json"
require "time"

class String
  def titleize
    self
    .gsub(/[-_]+/, " ")
    .gsub(/([A-Z])/, ' \1')
    .gsub(/^ | $/, "")
    .gsub(/\b(?<!\w['])[a-z]/, &:capitalize)
  end

  def parameterize
    self.titleize.downcase
      .gsub(/[^\d\w]/, "-")
      .gsub(/-{2,}/, "-")
      .gsub(/^-|-$/, "")
  end
end

MAPPING = {
  "/Users/zoro/.zshrc"          => 96,
  "/Users/zoro/todo_*.txt"      => "/todo",
  "/Users/zoro/code/prm/*"      => "/prm",
}

server_pages = JSON.parse(File.read(ARGV[0]), symbolize_names: true)

folder_pages = server_pages.group_by { |p| p[:folder] }

def color(code, text) = "\e[#{code}m#{text}\e[0m"
def push_c(t)   = color(31, t)  # red   = local newer  -> would PUSH
def pull_c(t)   = color(36, t)  # cyan  = server newer -> would PULL
def new_c(t)    = color(33, t)  # yello = create
def skip_c(t)   = color(90, t)  # gray  = equal
def warn_c(t)   = color(35, t)  # magen = collision/warning

def summarize(action, local_path, server_id, local_ts, server_ts)
  ldiff = local_ts && server_ts ? (local_ts - server_ts) : nil
  ts_note = ldiff ? "(#{ldiff > 0 ? '+' : ''}#{ldiff}s)" : ""
  puts "  #{action}  id=#{server_id.to_s.ljust(6)} local=#{local_ts || '-'} server=#{server_ts || '-'} #{ts_note}  #{local_path}"
end

MAPPING.each do |local_glob, target|
  puts
  puts color(1, "==> #{local_glob}  ->  #{target}")

  if local_glob.include?("*")
    server_folder = target.to_s.parameterize
    server_files = folder_pages[server_folder] || []
    local_files = Dir[local_glob]

    # Map server files to their equivalent local paths, applying note_watcher's
    # filename_to_filepath rule: page name -> parameterize (dashes preserved)
    server_to_local = server_files.map { |sf|
      local_name = sf[:name].parameterize
      local_path = local_glob.gsub("*", local_name)
      [sf, local_path]
    }

    # Detect server-side name collisions (multiple server pages -> same local path)
    server_to_local.group_by { |_, lp| lp }.each do |lp, entries|
      next unless entries.length > 1
      puts warn_c("  COLLISION: server pages #{entries.map { |sf, _| sf[:id] }.inspect} all map to #{lp}")
    end

    # Match by parameterized filepath (the same rule WatchedFile uses)
    local_by_param = local_files.each_with_object({}) { |lp, h| h[lp.parameterize] = lp }
    server_by_param = server_to_local.each_with_object({}) { |(sf, lp), h| h[lp.parameterize] = [sf, lp] }

    server_by_param.each do |param, (sf, canonical_lp)|
      existing_local = local_by_param[param]
      server_ts = sf[:timestamp]

      if existing_local.nil?
        summarize(new_c("PULL_NEW  "), canonical_lp, sf[:id], nil, server_ts)
      else
        local_ts = File.mtime(existing_local).to_i
        if server_ts > local_ts
          summarize(pull_c("PULL      "), existing_local, sf[:id], local_ts, server_ts)
        elsif server_ts < local_ts
          summarize(push_c("PUSH      "), existing_local, sf[:id], local_ts, server_ts)
        else
          summarize(skip_c("SKIP      "), existing_local, sf[:id], local_ts, server_ts)
        end
      end
    end

    # Local files not on server -> would POST as new page
    local_files.each do |lp|
      next if server_by_param.key?(lp.parameterize)
      summarize(new_c("PUSH_NEW  "), lp, "-", File.mtime(lp).to_i, nil)
    end
  else
    # Single file mapping (like .zshrc)
    sf = server_pages.find { |p| p[:id] == target }
    if sf.nil?
      puts warn_c("  Server page id=#{target} not found in snapshot")
      next
    end
    server_ts = sf[:timestamp]
    if !File.exist?(local_glob)
      summarize(new_c("PULL_NEW  "), local_glob, target, nil, server_ts)
    else
      local_ts = File.mtime(local_glob).to_i
      if server_ts > local_ts
        summarize(pull_c("PULL      "), local_glob, target, local_ts, server_ts)
      elsif server_ts < local_ts
        summarize(push_c("PUSH      "), local_glob, target, local_ts, server_ts)
      else
        summarize(skip_c("SKIP      "), local_glob, target, local_ts, server_ts)
      end
    end
  end
end

puts
puts color(1, "Legend:") + " PUSH=local newer, PULL=server newer, PULL_NEW=create local, PUSH_NEW=create server, SKIP=equal"
