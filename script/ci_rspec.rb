require "json"
require "tmpdir"

# Run the full suite and reject successful runs with no executed examples.
Dir.mktmpdir("chouju-rspec") do |dir|
  report = File.join(dir, "results.json")
  abort "RSpec failed" unless system("bundle", "exec", "rspec", "--format", "progress", "--format", "json", "--out", report)

  summary = JSON.parse(File.read(report)).fetch("summary")
  executed = summary.fetch("example_count") - summary.fetch("pending_count")
  abort "No RSpec examples executed" unless executed.positive?
end
