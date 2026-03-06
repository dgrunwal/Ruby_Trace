# venera_profiler.rb
require 'ruby-prof'

# ── Workload Methods ──────────────────────────────────────────────────────────

def compute_frequencies(n)
  (1..n).map { |i| 440.0 * (2.0 ** (i / 12.0)) }
end

def find_dominant(frequencies)
  frequencies.each_with_object(Hash.new(0)) do |freq, counts|
    bucket = (freq / 100).floor * 100
    counts[bucket] += 1
  end.max_by { |_, v| v }
end

def simulate_rms(samples)
  Math.sqrt(samples.sum { |s| s ** 2 } / samples.size.to_f)
end

def string_processing(n)
  n.times.map { |i| "probe_reading_#{i}".upcase.reverse.gsub('_', '-') }
end

def nested_sort(n)
  data = Array.new(n) { { freq: rand(20_000), amp: rand(100) } }
  data.sort_by { |d| [-d[:amp], d[:freq]] }
end

def run_pipeline
  freqs    = compute_frequencies(10_000)
  dominant = find_dominant(freqs)
  samples  = Array.new(50_000) { rand(-32768..32767) }
  rms      = simulate_rms(samples)
  strings  = string_processing(5_000)
  sorted   = nested_sort(5_000)

  { dominant: dominant, rms: rms,
    string_count: strings.size, sorted_count: sorted.size }
end

# ── Profile ───────────────────────────────────────────────────────────────────
puts "Running profiler — please wait..."
puts "ruby-prof version: #{RubyProf::VERSION}"

profiler = RubyProf::Profile.new(measure_mode: RubyProf::WALL_TIME)
result   = profiler.profile { 10.times { run_pipeline } }

# ── Output Directory ──────────────────────────────────────────────────────────
OUT_DIR = "profile_reports"
Dir.mkdir(OUT_DIR) unless Dir.exist?(OUT_DIR)

# ── 1. Flat Report ────────────────────────────────────────────────────────────
flat_path = "#{OUT_DIR}/profile_flat.txt"
File.open(flat_path, "w") do |f|
  RubyProf::FlatPrinter.new(result).print(f, min_percent: 0.5)
end
puts "✅ Flat report      → #{flat_path}"

# ── 2. Graph Text Report ──────────────────────────────────────────────────────
graph_path = "#{OUT_DIR}/profile_graph.txt"
File.open(graph_path, "w") do |f|
  RubyProf::GraphPrinter.new(result).print(f, min_percent: 0.5)
end
puts "✅ Graph report     → #{graph_path}"

# ── 3. Graph HTML Report ──────────────────────────────────────────────────────
graph_html_path = "#{OUT_DIR}/profile_graph.html"
File.open(graph_html_path, "w") do |f|
  RubyProf::GraphHtmlPrinter.new(result).print(f, min_percent: 0.5)
end
puts "✅ Graph HTML       → #{graph_html_path}"

# ── 4. Call Stack HTML Report ─────────────────────────────────────────────────
callstack_path = "#{OUT_DIR}/profile_callstack.html"
File.open(callstack_path, "w") do |f|
  RubyProf::CallStackPrinter.new(result).print(f, min_percent: 0.5)
end
puts "✅ Call stack HTML  → #{callstack_path}"

# ── 5. Console Summary ────────────────────────────────────────────────────────
puts "\n#{'=' * 55}"
puts "  FLAT PROFILE SUMMARY (>= 0.5% self time)"
puts "=" * 55
RubyProf::FlatPrinter.new(result).print(STDOUT, min_percent: 0.5)

puts "\n#{'=' * 55}"
puts "  All reports saved to → ./#{OUT_DIR}/"
puts "  Open the HTML files in a browser for full detail."
puts "=" * 55