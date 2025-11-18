class ErrorShowingFormatter
  RSpec::Core::Formatters.register self, :example_passed, :example_pending, :example_failed, :start_dump, :dump_summary, :close

  def initialize(output)
    @output = output
    @spec_files = {}
    @show_collected = true # ARGV.include?('-c')
  end

  def example_passed(notification)
    collect_file(notification, :passed)
  end

  def example_pending(notification)
    collect_file(notification, :pending)
  end

  def example_failed(notification)
    collect_file(notification, :failure)
    @output << RSpec::Core::Formatters::ConsoleCodes.wrap(" \a#{notification.example.location.gsub(/^\.\//, "")} ", :failure)
  end

  def start_dump(_notification)
    if @show_collected
      @output << "\nCollected spec files:\n"
      @spec_files.each do |file, lines|
        if lines.any? { |_, status| status == :failure }
          lines.each do |line, status|
            next unless status == :failure
            @output << RSpec::Core::Formatters::ConsoleCodes.wrap("  #{file}#{line}\n", :failure)
          end
        else
          @output << RSpec::Core::Formatters::ConsoleCodes.wrap("  #{file}\n", :success)
        end
      end
    end
  end

  def dump_summary(_summary)
  end

  def close(_notification)
  end

  private

  def collect_file(notification, status)
    full_file = notification.example.location.gsub(/^\.\//, "")
    line = full_file[/(\[[\d:]+\]|:\d+)$/, 1]
    file = full_file.gsub(/#{line}$/, "")
    @spec_files[file] ||= {}
    @spec_files[file][line] = status
  end
end
