#!/Users/zoro/.rbenv/shims/ruby

# TODO!
# Should not PATCH on startup unless the timestamps have changed.

# Restart:
# kill $(ps aux | grep note_watcher -i | grep -v grep | awk '{print $2}')

# ruby /Users/zoro/code/games/websocket/note_watcher.rb allow
# unless ARGV.include?("allow")
#   sleep 60
#   exit
# end

require "websocket-client-simple"
require "uri"
require "json"
require "pry-rails"
require "rest-client"

puts "Note Watcher startup!"

@prod = true # comment out for local
BASE_HOST = @prod ? "ardesian.com" : "localhost:3141"

SECURE = BASE_HOST.include?("localhost") ? "" : "s"
BASE_URL = "http#{SECURE}://#{BASE_HOST}"
BASE_WS = "ws#{SECURE}://#{BASE_HOST}"
AUTH_TOKEN = ENV["NOTE_WATCH_API_KEY"] || abort("NOTE_WATCH_API_KEY env var is required")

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

class WatchedDirectory
  attr_accessor :local_match, :server_match, :files, :pulled

  def initialize(local_match, server_match)
    @local_match = local_match
    @server_match = server_match.parameterize
    @files = []
    @pulled = false
  end

  def checkall
    return unless @pulled # Don't push files until we've checked the server for what it has

    Dir[@local_match].each do |filepath|
      file = @files.find { |f| f.filepath.parameterize == filepath.parameterize }
      file.nil? ? create_server_file(filepath) : file.check
    end
  end

  def create_server_file(filepath)
    puts "\e[33m[PUSH NEW][#{filepath}]\e[0m"
    filename = Regexp.new("^" + @local_match.gsub("*", "(.*?)") + "$").match(filepath).to_a[1]
    if filename.nil?
      puts "\e[31m[ERROR] | No match found! local_match(#{@local_match}) filepath(#{filepath})\e[0m"
    end

    json = RestClient.post(
      "#{BASE_URL}/pages",
      {
        page: {
          folder_name: @server_match,
          name: filename.titleize,
          timestamp: File.mtime(filepath).to_i,
          content: File.read(filepath),
        }
      },
      { Authorization: "Bearer #{AUTH_TOKEN}", Accept: "application/json" }
    ).then { |res| JSON.parse(res.body, symbolize_names: true) }
    @files << WatchedFile.new(filepath, json[:id]) unless @files.find { |rfile| rfile.server_id == json[:id] }
  end

  # New files created by the sync use dashes to match the user's `todo`
  # shell alias (which derives filenames from ${PWD##*/} — i.e. the current
  # repo dir, which is dash-conventioned). Existing underscore-variant files
  # are still recognized in #check via `.parameterize` equivalence, so this
  # doesn't strand any legacy files.
  def filename_to_filepath(filename)
    @local_match.gsub("*", filename.parameterize)
  end

  def create_local_file(page_data)
    # {:id, :timestamp, :name, :folder}
    filepath = filename_to_filepath(page_data[:name])
    puts "\e[36m[PULL NEW][#{filepath}]\e[0m"
    File.write(filepath, "")
    file = WatchedFile.new(filepath, page_data[:id])
    file.pull
    @files << file unless @files.find { |rfile| rfile.server_id == file.server_id }
  end

  def check(page_data)
    filepath = filename_to_filepath(page_data[:name])
    existing_local = Dir[@local_match].find { |filename| filename.parameterize == filepath.parameterize }
    if existing_local.nil?
      create_local_file(page_data)
    else
      # Bind to the ACTUAL local path, not the computed dash form —
      # otherwise legacy underscore-named files fail File.mtime with ENOENT.
      file = WatchedFile.new(existing_local, page_data[:id])
      file.check(page_data[:timestamp].to_i)
      @files << file unless @files.find { |rfile| rfile.server_id == file.server_id }
    end
  end

  # Server deleted this page. Drop our tracked WatchedFile. Unlink the local
  # file ONLY if no other tracked page still points at the same filepath
  # (protects against collision pairs where a survivor still needs it).
  def remove_by_server_id(server_id)
    victim = @files.find { |f| f.server_id.to_i == server_id.to_i }
    return false if victim.nil?

    @files.delete(victim)
    still_used = @files.any? { |f| f.filepath == victim.filepath }
    if still_used
      puts "\e[35m[DROP TRACKING][id=#{server_id}] #{victim.filepath} (collision survivor keeps file)\e[0m"
    elsif File.exist?(victim.filepath)
      puts "\e[31m[DELETE LOCAL][id=#{server_id}] #{victim.filepath}\e[0m"
      File.delete(victim.filepath)
    else
      puts "\e[35m[DROP TRACKING][id=#{server_id}] #{victim.filepath} (already absent locally)\e[0m"
    end
    true
  end
end

class WatchedFile
  attr_accessor :filepath, :server_id, :current_timestamp

  def initialize(filepath, server_id)
    @filepath = filepath
    @server_id = server_id&.to_i
    @current_timestamp = local_timestamp
  end

  def local_timestamp
    File.mtime(@filepath).to_i
  end

  def pull
    puts "\e[33m[PULL][#{@filepath}](#{@current_timestamp})\e[0m"
    json = RestClient.get(
      "#{BASE_URL}/pages/#{@server_id}",
      { Authorization: "Bearer #{AUTH_TOKEN}", Accept: "application/json" }
    ).then { |res| JSON.parse(res.body, symbolize_names: true) }

    File.write(@filepath, json[:content])
    @current_timestamp = json[:timestamp]
    puts "\e[33m[UPDATED](#{@current_timestamp})\e[0m"
    File.utime(json[:timestamp], json[:timestamp], @filepath)
  end

  def push
    @current_timestamp = local_timestamp
    puts "\e[33m[PUSH][#{@filepath}](#{@current_timestamp})\e[0m"
    RestClient.patch(
      "#{BASE_URL}/pages/#{@server_id}",
      {
        page: {
          content: File.read(@filepath),
          timestamp: local_timestamp,
        }
      },
      { Authorization: "Bearer #{AUTH_TOKEN}", Accept: "application/json" },
    )
  end

  def check(check_timestamp=nil)
    check_timestamp ||= @current_timestamp
    push if check_timestamp.to_i < local_timestamp.to_i
    pull if check_timestamp.to_i > local_timestamp.to_i
  end
end

class Syncer
  attr_accessor :ws, :started, :connected, :last_ping, :files, :directories

  def self.run(uri:, auth_token:, file_mapping:)
    new(uri: uri, auth_token: auth_token, file_mapping: file_mapping).run
  end

  def initialize(uri:, auth_token:, file_mapping:)
    @uri = uri
    @auth_token = auth_token
    @file_mapping = file_mapping
    @directories = []
    @files = []
    # Serializes handle() (WS-callback thread) against the main-loop
    # sweep, so checkall never runs mid-batch and races into
    # POST-as-new-page for a local file whose server counterpart is
    # still queued in the changes array.
    @mutex = Mutex.new
    file_mapping.each do |filepath, server_id|
      if filepath.include?("*")
        next if @directories.find { |dir| dir.server_match == server_id }
        @directories << WatchedDirectory.new(filepath, server_id)
      else
        next if @files.find { |file| file.server_id == server_id }
        @files << WatchedFile.new(filepath, server_id)
      end
    end
  end

  def run
    loop do
      @last_ping = 0
      @started = false
      @connected = false
      begin
        @ws = WebSocket::Client::Simple.connect(
          @uri.to_s + "/cable",
          headers: { Authorization: "Bearer #{@auth_token}" },
        )
        syncer = self
        puts "Connecting"

        @ws.on(:message) do |msg|
          syncer.receive(JSON.parse(msg.data, symbolize_names: true))
        end

        @ws.on(:close) do |event|
          puts "Connection closed (code: #{event.code}, reason: #{event.reason})"
          syncer.connected = false
        end

        # This loop keeps the script running
        loop do
          if @started && (!@connected || Time.now.to_i - @last_ping > 5)
            print "."
            sleep 1
            break
          end
          @mutex.synchronize do
            @files.each(&:check)
            @directories.each(&:checkall)
          end
          sleep 1 # Just so we're not constantly checking the files
        end
      rescue StandardError => e
        # print "\e[31mx\e[0m"
        puts "\e[31mError: #{e.message}\e[0m"
        sleep 5 # Wait before attempting to reconnect
      end
    end
  end

  def broadcast(data={}, command: :message)
    @ws.send(JSON.generate({
      command: command,
      identifier: { channel: :PageChannel }.to_json,
      data: data.to_json
    }))
  end

  def receive(data)
    case data.dig(:type).to_s.to_sym
    when :ping
      @started = true
      @connected = true
      @last_ping = data[:message]
    when :welcome
      broadcast(command: :subscribe)
    when :confirm_subscription
      puts "Fully connected"
      broadcast({
        action: :request_timestamps,
        ids: @file_mapping.values,
      })
    when :disconnect
      @ws.close
      @connected = false
    else
      handle(data[:message]) if data[:message]
    end
  end

  def handle(data)
    puts "\e[33m[LOGIT] | #{data[:changes]}\e[0m"
    changes = data[:changes]
    unless changes
      puts "Message Received: #{data}"
      return
    end

    # Hold the mutex for the WHOLE batch: prevents the main sweep from
    # firing checkall (and POSTing local files as new pages) while we're
    # still processing the initial request_timestamps response.
    @mutex.synchronize do
      changes.each do |page_data|
        if page_data[:deleted]
          apply_delete(page_data)
          next
        end
        file = @files.find { |f| f.server_id.to_i == page_data[:id].to_i }
        if file
          file.check(page_data[:timestamp].to_i)
        else
          @directories.each { |dir|
            dir.check(page_data) if dir.server_match == page_data[:folder]
          }
        end
      end
      # Only after the whole batch is applied do we let checkall push
      # anything. Any local file still without a WatchedFile at this
      # point is genuinely local-only and can be POSTed.
      @directories.each { |dir| dir.pulled = true }
    end
  end

  def apply_delete(page_data)
    id = page_data[:id]
    removed = @directories.any? { |dir| dir.remove_by_server_id(id) }
    top_level = @files.find { |f| f.server_id.to_i == id.to_i }
    if top_level
      puts "\e[35m[DROP TRACKING][id=#{id}] #{top_level.filepath} (top-level mapping — local file left in place)\e[0m"
      @files.delete(top_level)
      removed = true
    end
    puts "\e[35m[DELETE][id=#{id}] not tracked locally\e[0m" unless removed
  end
end

Syncer.run(
  uri: URI.parse(BASE_WS),
  auth_token: AUTH_TOKEN,
  file_mapping: {
    "/Users/zoro/.zshrc" => 96,
    # Doesn't currently work with nested folders - assumes every folder name is unique
    "/Users/zoro/todo_*.txt" => "/todo",
    "/Users/zoro/code/prm/*" => "/prm",
  }
)

# =============================================================================
# OPERATIONS
# =============================================================================
#
# Requires: NOTE_WATCH_API_KEY env var (an ApiKey#key value for the user).
# Gems: websocket-client-simple, rest-client, pry-rails.
#
# ---- Start (foreground, for debugging the first sync) --------------------
#   ruby ~/code/games/websocket/note_watcher.rb
#
# ---- Start (background, ad-hoc) ------------------------------------------
#   nohup ruby ~/code/games/websocket/note_watcher.rb \
#     >> ~/code/games/websocket/log.log \
#     2>> ~/code/games/websocket/err.log &
#
# ---- Check running -------------------------------------------------------
#   ps aux | grep note_watcher | grep -v grep
#   tail -f ~/code/games/websocket/log.log
#
# ---- Stop / restart ------------------------------------------------------
#   kill $(ps aux | grep note_watcher -i | grep -v grep | awk '{print $2}')
#   # (LaunchAgent will auto-restart it; if running ad-hoc, restart manually.)
#
# ---- Install as a LaunchAgent (auto-start at login) ----------------------
#   # Uses an UNQUOTED heredoc so ${NOTE_WATCH_API_KEY} interpolates from the
#   # current shell. The preflight prints a loud, colored error and short-circuits
#   # the `&&` chain BEFORE `cat` opens the target — so a missing env var can never
#   # silently write an empty <string></string> into the plist. The inline `:?`
#   # inside the heredoc is a belt-and-suspenders backup that also aborts `cat`
#   # if the var somehow becomes unset between the check and the write.
#   { [ -n "$NOTE_WATCH_API_KEY" ] || { printf '\e[1;31m✗ NOTE_WATCH_API_KEY is not set — run `source ~/.zshenv` (or open a new terminal) first.\e[0m\n' >&2; false; }; } && \
#   cat > ~/Library/LaunchAgents/com.zoro.note-watcher.plist <<PLIST
#   <?xml version="1.0" encoding="UTF-8"?>
#   <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
#   <plist version="1.0">
#   <dict>
#     <key>Label</key><string>com.zoro.note-watcher</string>
#     <key>ProgramArguments</key>
#     <array>
#       <string>/Users/zoro/.rbenv/shims/ruby</string>
#       <string>/Users/zoro/code/games/websocket/note_watcher.rb</string>
#     </array>
#     <key>EnvironmentVariables</key>
#     <dict>
#       <key>NOTE_WATCH_API_KEY</key><string>${NOTE_WATCH_API_KEY:?NOTE_WATCH_API_KEY not set in current shell}</string>
#       <key>PATH</key><string>/Users/zoro/.rbenv/shims:/usr/local/bin:/usr/bin:/bin</string>
#     </dict>
#     <key>RunAtLoad</key><true/>
#     <key>KeepAlive</key><true/>
#     <key>StandardOutPath</key><string>/Users/zoro/code/games/websocket/log.log</string>
#     <key>StandardErrorPath</key><string>/Users/zoro/code/games/websocket/err.log</string>
#   </dict>
#   </plist>
#   PLIST
#   launchctl load ~/Library/LaunchAgents/com.zoro.note-watcher.plist
#
# ---- Reinstall / update the LaunchAgent ---------------------------------
#   launchctl unload ~/Library/LaunchAgents/com.zoro.note-watcher.plist
#   # ...edit the plist...
#   # nano ~/Library/LaunchAgents/com.zoro.note-watcher.plist
#   launchctl load   ~/Library/LaunchAgents/com.zoro.note-watcher.plist
#
# ---- Debug ---------------------------------------------------------------
#   # Live tail of both streams:
#   tail -f ~/code/games/websocket/log.log ~/code/games/websocket/err.log
#   # Syntax-only check after edits:
#   ruby -c ~/code/games/websocket/note_watcher.rb
#   # Confirm gems are present:
#   gem list websocket-client-simple rest-client
#   # Reset stale logs (they're append-only):
#   : > ~/code/games/websocket/log.log
#   : > ~/code/games/websocket/err.log
#
# ---- Notes on sync semantics ---------------------------------------------
# * Compares by mtime only. Never re-pushes on echoes because #pull calls
#   File.utime to force local mtime == server timestamp after a pull.
# * WatchedDirectory#checkall waits until @pulled = true before pushing new
#   local files, so a boot with an offline server won't spuriously POST
#   everything as new pages.
# * The file_mapping value can be either a numeric page id (single-file mode)
#   or "/folder-name" (directory mode via glob).
