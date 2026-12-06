# frozen_string_literal: true

module PassportTable
  PATH = File.expand_path("../fixtures/boca_romanization.tsv", __dir__)
  COLUMNS = {wade_giles: 1, mps2: 2, tongyong: 3, pinyin: 4}.freeze

  Row = Data.define(:zhuyin, :wade_giles, :mps2, :tongyong, :pinyin)

  module_function

  def rows
    @rows ||= File.readlines(PATH, chomp: true).drop(1).map { |line| Row.new(*line.split("\t")) }.freeze
  end
end
