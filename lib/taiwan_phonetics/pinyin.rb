# frozen_string_literal: true

module TaiwanPhonetics
  module Pinyin
    PLACEMENT = lambda do |spelling|
      spelling.index("a") || spelling.index(/[eê]/) || spelling.index("ou") || spelling.rindex(/[iouü]/)
    end

    REPLACEMENTS = {
      "u:" => "u\u0308",
      "v" => "u\u0308",
      "ŋ" => "ng",
      "e^" => "e\u0302",
      "z\u0302" => "zh",
      "c\u0302" => "ch",
      "s\u0302" => "sh",
      "\u0306" => "\u030C"
    }.freeze

    PASSPORT = {
      "lyu" => ["ㄌ", "ㄩ", nil],
      "nyu" => ["ㄋ", "ㄩ", nil],
      "lyue" => %w[ㄌ ㄩ ㄝ],
      "nyue" => %w[ㄋ ㄩ ㄝ],
      "lyuan" => %w[ㄌ ㄩ ㄢ],
      "lue" => %w[ㄌ ㄩ ㄝ],
      "nue" => %w[ㄋ ㄩ ㄝ]
    }.transform_values(&:freeze).freeze

    UNCONTRACTED = {%w[ㄧ ㄡ] => "iou", %w[ㄨ ㄟ] => "uei", %w[ㄨ ㄣ] => "uen"}.freeze

    module_function

    def aliases
      Inventory::LETTERS
        .keys
        .each_with_object(PASSPORT.dup) { |(initial, medial, final), found|
          rime = UNCONTRACTED[[medial, final]]
          found["#{Inventory::INITIALS[initial]}#{rime}"] = [initial, medial, final].freeze if initial && rime
        }
        .freeze
    end
  end
end
