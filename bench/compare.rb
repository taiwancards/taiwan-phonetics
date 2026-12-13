# frozen_string_literal: true

require "json"
require "rubygems"

require_relative "../lib/taiwan_phonetics"

FUNCTIONS = {
  "z2p" => -> (text) { TaiwanPhonetics.to_pinyin(text) },
  "p2z" => -> (text) { TaiwanPhonetics.convert(text, to: :zhuyin, unmarked: :notation) }
}.freeze

def once(function, inputs)
  inputs.map do |text|
    function.call(text)
  rescue TaiwanPhonetics::Error
    nil
  end
end

def median(values)
  sorted = values.sort
  middle = sorted.length / 2
  sorted.length.odd? ? sorted[middle] : (sorted[middle - 1] + sorted[middle]) / 2.0
end

request = JSON.parse($stdin.read)
results = request.fetch("jobs").filter_map do |job|
  next unless job.fetch("tool") == "taiwan-phonetics"

  function = FUNCTIONS.fetch(job.fetch("direction").delete_prefix("e"))
  inputs = job.fetch("inputs")
  outputs = once(function, inputs)
  timings = Array.new(request.fetch("repeats")) do
    start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    once(function, inputs)
    Process.clock_gettime(Process::CLOCK_MONOTONIC) - start
  end

  {tool: job.fetch("tool"), direction: job.fetch("direction"), outputs: outputs, seconds: median(timings)}
end

yjit = defined?(RubyVM::YJIT) && RubyVM::YJIT.enabled? ? " +YJIT" : ""
tools = {
  "taiwan-phonetics" => {
    version: TaiwanPhonetics::VERSION,
    license: Gem::Specification.load(File.expand_path("../taiwan-phonetics.gemspec", __dir__)).license,
    runtime: "Ruby #{RUBY_VERSION}#{yjit}"
  }
}
$stdout.write(JSON.generate({tools: tools, results: results}))
