# frozen_string_literal: true

require_relative "lib/taiwan_phonetics/version"

Gem::Specification.new do |spec|
  spec.name = "taiwan-phonetics"
  spec.version = TaiwanPhonetics::VERSION
  spec.authors = ["Den Patin 丁丹旭"]
  spec.email = "hi@dpat.in"

  spec.summary = "Mandarin as written and spoken in Taiwan: zhuyin, Hanyu Pinyin, Tongyong Pinyin, Wade–Giles, MPS II and tone sandhi"
  spec.description = <<~DESCRIPTION.tr("\n", " ").strip
    Converts readings of Taiwanese Mandarin between zhuyin, Hanyu Pinyin, Tongyong Pinyin,
    Wade–Giles and MPS II, in both directions, with tone marks, tone numbers or no tones. Reads the
    forms people actually type, validates syllables against the 418 syllables of the CNS 11643
    voice index, and applies the tone changes of 一, 不 and third tones. Taiwan conventions only.
    No dependencies.
  DESCRIPTION

  spec.homepage = "https://github.com/taiwancards/taiwan-phonetics"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.4"

  spec.files = Dir["lib/**/*.rb"] + Dir["sig/**/*.rbs"] + %w[README.md CHANGELOG.md LICENSE NOTICES.md]
  spec.require_paths = ["lib"]

  spec.add_development_dependency "rake", "~> 13.4"
  spec.add_development_dependency "rbs", "~> 4.1"
  spec.add_development_dependency "rspec", "~> 3.13"

  spec.metadata = {
    "source_code_uri" => spec.homepage,
    "changelog_uri" => "#{spec.homepage}/blob/main/CHANGELOG.md",
    "bug_tracker_uri" => "#{spec.homepage}/issues",
    "rubygems_mfa_required" => "true"
  }
end
