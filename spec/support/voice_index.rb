# frozen_string_literal: true

module VoiceIndex
  PATH = File.expand_path("../fixtures/cns11643_voice.txt", __dir__)
  HEADER = "bopomofo\t漢拼"

  Entry = Data.define(:zhuyin, :file) do
    def numbered
      body = file.sub(/[2-5]\z/, "").sub("eh", "ê").tr("v", "ü")
      "#{body}#{file[/[2-5]\z/] || 1}"
    end

    def toneless = zhuyin.delete("ˊˇˋ˙")
  end

  module_function

  def entries
    @entries ||= begin
      lines = File.readlines(PATH, chomp: true)
      lines.drop(lines.index(HEADER) + 2).reject(&:empty?).map { |line| Entry.new(*line.split("\t")) }.freeze
    end
  end
end
