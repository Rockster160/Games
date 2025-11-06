class ErrorShowingFormatter
  RSpec::Core::Formatters.register self, :example_passed, :example_pending, :example_failed, :close

  def initialize(output)
    @output = output
    @spec_files = Set.new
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

  def close(_notification)
    if @show_collected
      @output << "\nCollected spec files:\n"
      @spec_files.each { |file| @output << "  #{file}\n" }
    end
  end

  private

  def collect_file(notification, status)
    full_file = notification.example.location.gsub(/^\.\//, "")
    line = full_file[/(\[[\d:]+\]|:\d+)$/, 1]
    file = full_file.gsub(/#{line}$/, "")
    color = (
      case status
      when :passed  then 33
      when :pending then 32
      when :failure then 31
      end
    )
    @spec_files << "\e[#{color}m#{file}#{line if status == :failure}\e[0m"
  end
end
