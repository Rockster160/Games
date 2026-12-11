#!/usr/bin/env ruby
Encoding.default_external = Encoding::UTF_8
Encoding.default_internal = Encoding::UTF_8

# !!! NOTE !!! This is now fully disabled in favor of Agenda-Calendar syncing.

# Because this is run from ~/Applications, it doesn't source the env vars correctly
raw_env = `env -i sh -c 'set -a; source /Users/zoro/.zshenv && ruby -e "p ENV"'`
new_env_hash = eval(raw_env)
["SHLVL", "PWD", "_"].each { |blacklist| new_env_hash.delete(blacklist) }
new_env_hash.each { |k, v| ENV[k] = v }

# Run via launchd: dashboard_automations/launchd_runner.plist
# Useful commands for managing it:
# - launchctl stop com.zoro.refresh-dashboard-data # stop the current run
# - launchctl unload ~/Library/LaunchAgents/com.zoro.refresh-dashboard-data.plist # disable it
# - launchctl load ... # re-enable it
# - cat /tmp/refresh-dashboard-data.log # check logs

require "date"
require "json"
require "open3"
require "rest-client"

class DataManager
  def self.update
    new(self.name.to_s.downcase.to_sym).update
  end

  def self.get
    new(self.name.to_s.downcase.to_sym).get
  end

  def initialize(type)
    @type = type
    @filename = File.join(__dir__, "#{@type}.json")
    begin
      @old_data = JSON.parse(File.read(@filename), symbolize_names: true) if File.exist?(@filename)
      @old_data ||= {}
    rescue JSON::ParserError
      @old_data = {}
    end
    @new_data = @old_data.dup
  end

  def data
    @new_data
  end

  def update
    puts "\e[33m[LOGIT] | Updating: #{@type}\e[0m"
    @new_data = get
    if @new_data.to_json != @old_data.to_json
      formatted_data = data
      failed = false
      [
        "https://ardesian.com/arcana/invoke/local_data",
        "http://localhost:3141/arcana/invoke/local_data",
      ].each do |url|
        next if formatted_data.nil? || formatted_data.length == 0

        headers = { "Authorization": "Basic #{ENV['PORTFOLIO_AUTH']}" }
        RestClient.post(url, { local_data: { @type => formatted_data } }, headers)
      rescue StandardError => e
        puts "\e[31mFailed: #{e.message}\e[0m"
        failed = true unless url.include?("localhost")
        # no-op - don't fail if servers fail to connect
      end
      File.write(@filename, @new_data.to_json) unless failed
    end
    puts "\e[32m[LOGIT] | Done: #{@type}\e[0m"
  rescue StandardError => e
    puts "\e[31m[LOGIT] | ERROR: #{@type}\e[0m"
    puts "\e[31m[LOGIT] | #{e}\e[0m"
    # No op. Don't care if stuff breaks
  end

  def get
    raise NotImplementedError, "Should be implemented in sub classes"
  end
end

class Contacts < DataManager
  def get
    _stdout, stderr, _status = Open3.capture3("osascript -l JavaScript /Users/zoro/code/games/dashboard_automations/contacts_data.jxa")

    JSON.parse(stderr) # console.log outputs to stderr for some reason
  end
end

class Notes < DataManager
  def get
    _stdout, stderr, _status = Open3.capture3("osascript -l JavaScript /Users/zoro/code/games/dashboard_automations/notes_data.jxa")
    raw_notes = stderr
    date, _title, *items = raw_notes.split("\n")

    {
      timestamp: date,
      items: items,
    }
  end
end

class Reminders < DataManager
  def get
    _stdout, stderr, _status = Open3.capture3("osascript -l JavaScript /Users/zoro/code/games/dashboard_automations/reminders_data.jxa")

    JSON.parse(stderr)
  end
end

class Calendar < DataManager
  def get
    swift_script = File.join(__dir__, "calendar_data.swift")
    stdout, stderr, status = Open3.capture3("swift", swift_script)

    unless status.success?
      puts "\e[31mSwift script failed: #{stderr}\e[0m"
      return {}
    end

    raw = JSON.parse(stdout)

    # Add unix:TIMESTAMP:UID composite key to each event
    raw.each do |date_key, events|
      events.each do |event|
        begin
          timestamp = DateTime.parse(event["start_date"]).to_time.to_i
        rescue
          timestamp = event["start_time"]
        end
        event["unix"] = "unix:#{timestamp}:#{event["uid"]}"
      end
    end

    raw
  end
end

now = Time.now
# Only refresh at 3am each day -- this can take a long time to run.
# Contacts.update if now.hour == 3 && now.min === 0
Calendar.update

lastfile = File.join(__dir__, "lastrun.json") # json just hides the file
File.write(lastfile, DateTime.now)

### Reminders.update
### Notes.update
# puts Calendar.get

# Just a regular ping to update ip addresses
# This is now taken care of on the Desktop itself via a cron job.
# if now.min % 5 == 0
#   ["https://ardesian.com/webhooks/local_ping", "http://localhost:3141/webhooks/local_ping"].each do |url|
#     headers = { "Authorization": "Basic #{ENV['PORTFOLIO_AUTH']}" }
#     ::RestClient.post(url, {}, headers)
#   rescue StandardError => e
#   end
# end
