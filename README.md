# venera_profiler.rb

A Ruby profiling script that benchmarks a simulated audio signal processing pipeline using `ruby-prof`. Generates four reports — two plain text and two interactive HTML files — covering flat timing, call graphs, and a visual call stack.

---

## Requirements

- Ruby (any modern version)
- ruby-prof **2.0.4** or later

Install the gem if not already present:

```bash
gem install ruby-prof
```

---

## Usage

```bash
ruby venera_profiler.rb
```

No arguments required. The script runs automatically and saves all reports to a `profile_reports/` subdirectory created in the current working directory.

---

## What It Profiles

The script simulates a five-stage audio data processing pipeline, run 10 times to produce statistically stable measurements:

| Method | What It Does |
|---|---|
| `compute_frequencies(n)` | Generates 10,000 musical frequencies using equal temperament formula |
| `find_dominant(frequencies)` | Buckets frequencies and finds the most common 100 Hz band |
| `simulate_rms(samples)` | Computes RMS amplitude across 50,000 random audio samples |
| `string_processing(n)` | Performs upcase, reverse, and gsub on 5,000 probe label strings |
| `nested_sort(n)` | Sorts 5,000 hashes by amplitude descending, then frequency ascending |

---

## Output Files

All reports are written to `profile_reports/`:

```
profile_reports/
├── profile_flat.txt        — Self/total time per method, plain text
├── profile_graph.txt       — Caller and callee breakdown, plain text
├── profile_graph.html      — Sortable method graph, open in browser
└── profile_callstack.html  — Visual call stack flame view, open in browser
```

A flat profile summary is also printed to the console on completion.

---

## Report Types Explained

**profile_flat.txt** — Quickest way to spot the slowest methods. Shows `%self` (time spent in the method itself), `total` (including children), and call count.

**profile_graph.txt** — Shows each method alongside what called it and what it called. Useful for tracing where time flows through the pipeline.

**profile_graph.html** — The same graph data rendered as a sortable HTML table. Open in any browser and click column headers to re-sort by self time, total time, or call count.

**profile_callstack.html** — A collapsible flame-style visual of the full call tree. Best for understanding nested call relationships at a glance.

---

## Measure Mode

The profiler uses `RubyProf::WALL_TIME` — real elapsed clock time. Other available modes if needed:

| Mode | Measures |
|---|---|
| `RubyProf::WALL_TIME` | Real elapsed time (default here) |
| `RubyProf::PROCESS_TIME` | CPU time only, excludes I/O wait |
| `RubyProf::MEMORY` | Memory allocations |
| `RubyProf::ALLOCATIONS` | Object allocation count |

To change mode, update this line in the script:

```ruby
profiler = RubyProf::Profile.new(measure_mode: RubyProf::WALL_TIME)
```

---

## Version Note

This script targets **ruby-prof 2.0.4**, which removed the module-level convenience methods (`RubyProf.start`, `RubyProf.stop`, `RubyProf.profile`). Profiling is done via the `Profile` instance directly:

```ruby
profiler = RubyProf::Profile.new(measure_mode: RubyProf::WALL_TIME)
result   = profiler.profile { 10.times { run_pipeline } }
```

Earlier versions used `RubyProf.start` / `RubyProf.stop` — these will raise `NoMethodError` on 2.0.4+.
