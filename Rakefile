# frozen_string_literal: true

require "bundler/gem_tasks"
require "rspec/core/rake_task"

RSpec::Core::RakeTask.new(:spec)

desc "Validate the RBS signatures"
task :types do
  sh "rbs -I sig validate"
end

task default: %i[spec types]

desc "Write the shared data and cases for other implementations"
task :data do
  require_relative "lib/taiwan_phonetics"
  require_relative "spec/support/voice_index"
  require_relative "spec/support/shared_data"
  SharedData.write
  sh "python3", "python/scripts/generate_tables.py"
end
