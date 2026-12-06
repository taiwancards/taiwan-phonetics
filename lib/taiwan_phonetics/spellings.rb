# frozen_string_literal: true

module TaiwanPhonetics
  module Spellings
    TONGYONG = {
      initials: {
        "ㄅ" => "b", "ㄆ" => "p", "ㄇ" => "m", "ㄈ" => "f", "ㄉ" => "d", "ㄊ" => "t", "ㄋ" => "n",
        "ㄌ" => "l", "ㄍ" => "g", "ㄎ" => "k", "ㄏ" => "h", "ㄐ" => "j", "ㄑ" => "c", "ㄒ" => "s",
        "ㄓ" => "jh", "ㄔ" => "ch", "ㄕ" => "sh", "ㄖ" => "r", "ㄗ" => "z", "ㄘ" => "c", "ㄙ" => "s"
      },
      rimes: {
        nil => {
          nil => "ih", "ㄚ" => "a", "ㄛ" => "o", "ㄜ" => "e", "ㄝ" => "ê", "ㄞ" => "ai", "ㄟ" => "ei",
          "ㄠ" => "ao", "ㄡ" => "ou", "ㄢ" => "an", "ㄣ" => "en", "ㄤ" => "ang", "ㄥ" => "eng", "ㄦ" => "er"
        },
        "ㄧ" => {
          nil => "i", "ㄚ" => "ia", "ㄛ" => "io", "ㄝ" => "ie", "ㄞ" => "iai", "ㄠ" => "iao",
          "ㄡ" => "iou", "ㄢ" => "ian", "ㄣ" => "in", "ㄤ" => "iang", "ㄥ" => "ing"
        },
        "ㄨ" => {
          nil => "u", "ㄚ" => "ua", "ㄛ" => "uo", "ㄞ" => "uai", "ㄟ" => "uei",
          "ㄢ" => "uan", "ㄣ" => "un", "ㄤ" => "uang", "ㄥ" => "ong"
        },
        "ㄩ" => {nil => "yu", "ㄝ" => "yue", "ㄢ" => "yuan", "ㄣ" => "yun", "ㄥ" => "yong"}
      },
      zero: {
        "ㄧ" => {
          nil => "yi", "ㄚ" => "ya", "ㄛ" => "yo", "ㄝ" => "ye", "ㄞ" => "yai", "ㄠ" => "yao",
          "ㄡ" => "you", "ㄢ" => "yan", "ㄣ" => "yin", "ㄤ" => "yang", "ㄥ" => "ying"
        },
        "ㄨ" => {
          nil => "wu", "ㄚ" => "wa", "ㄛ" => "wo", "ㄞ" => "wai", "ㄟ" => "wei",
          "ㄢ" => "wan", "ㄣ" => "wun", "ㄤ" => "wang", "ㄥ" => "wong"
        },
        "ㄩ" => {nil => "yu", "ㄝ" => "yue", "ㄢ" => "yuan", "ㄣ" => "yun", "ㄥ" => "yong"}
      },
      overrides: {%w[ㄈ] + [nil, "ㄥ"] => "fong"}
    }.freeze

    MPS2 = {
      initials: {
        "ㄅ" => "b", "ㄆ" => "p", "ㄇ" => "m", "ㄈ" => "f", "ㄉ" => "d", "ㄊ" => "t", "ㄋ" => "n",
        "ㄌ" => "l", "ㄍ" => "g", "ㄎ" => "k", "ㄏ" => "h", "ㄐ" => "j", "ㄑ" => "ch", "ㄒ" => "sh",
        "ㄓ" => "j", "ㄔ" => "ch", "ㄕ" => "sh", "ㄖ" => "r", "ㄗ" => "tz", "ㄘ" => "ts", "ㄙ" => "s"
      },
      rimes: {
        nil => {
          nil => "", "ㄚ" => "a", "ㄛ" => "o", "ㄜ" => "e", "ㄞ" => "ai", "ㄟ" => "ei",
          "ㄠ" => "au", "ㄡ" => "ou", "ㄢ" => "an", "ㄣ" => "en", "ㄤ" => "ang", "ㄥ" => "eng", "ㄦ" => "er"
        },
        "ㄧ" => {
          nil => "i", "ㄚ" => "ia", "ㄛ" => "io", "ㄝ" => "ie", "ㄞ" => "iai", "ㄠ" => "iau",
          "ㄡ" => "iou", "ㄢ" => "ian", "ㄣ" => "in", "ㄤ" => "iang", "ㄥ" => "ing"
        },
        "ㄨ" => {
          nil => "u", "ㄚ" => "ua", "ㄛ" => "uo", "ㄞ" => "uai", "ㄟ" => "uei",
          "ㄢ" => "uan", "ㄣ" => "uen", "ㄤ" => "uang", "ㄥ" => "ung"
        },
        "ㄩ" => {nil => "iu", "ㄝ" => "iue", "ㄢ" => "iuan", "ㄣ" => "iun", "ㄥ" => "iung"}
      },
      zero: {
        "ㄧ" => {
          nil => "yi", "ㄚ" => "ya", "ㄛ" => "yo", "ㄝ" => "ye", "ㄞ" => "yai", "ㄠ" => "yau",
          "ㄡ" => "you", "ㄢ" => "yan", "ㄣ" => "yin", "ㄤ" => "yang", "ㄥ" => "ying"
        },
        "ㄨ" => {
          nil => "wu", "ㄚ" => "wa", "ㄛ" => "wo", "ㄞ" => "wai", "ㄟ" => "wei",
          "ㄢ" => "wan", "ㄣ" => "wen", "ㄤ" => "wang", "ㄥ" => "weng"
        },
        "ㄩ" => {nil => "yu", "ㄝ" => "yue", "ㄢ" => "yuan", "ㄣ" => "yun", "ㄥ" => "yung"}
      },
      empty_rime: {"ㄓ" => "jr", "ㄔ" => "chr", "ㄕ" => "shr", "ㄖ" => "r", "ㄗ" => "tz", "ㄘ" => "tsz", "ㄙ" => "sz"},
      overrides: {}
    }.freeze

    WADE_GILES = {
      initials: {
        "ㄅ" => "p", "ㄆ" => "p'", "ㄇ" => "m", "ㄈ" => "f", "ㄉ" => "t", "ㄊ" => "t'", "ㄋ" => "n",
        "ㄌ" => "l", "ㄍ" => "k", "ㄎ" => "k'", "ㄏ" => "h", "ㄐ" => "ch", "ㄑ" => "ch'", "ㄒ" => "hs",
        "ㄓ" => "ch", "ㄔ" => "ch'", "ㄕ" => "sh", "ㄖ" => "j", "ㄗ" => "ts", "ㄘ" => "ts'", "ㄙ" => "s"
      },
      rimes: {
        nil => {
          nil => "", "ㄚ" => "a", "ㄛ" => "o", "ㄜ" => "ê", "ㄞ" => "ai", "ㄟ" => "ei",
          "ㄠ" => "ao", "ㄡ" => "ou", "ㄢ" => "an", "ㄣ" => "ên", "ㄤ" => "ang", "ㄥ" => "êng", "ㄦ" => "êrh"
        },
        "ㄧ" => {
          nil => "i", "ㄚ" => "ia", "ㄛ" => "io", "ㄝ" => "ieh", "ㄞ" => "iai", "ㄠ" => "iao",
          "ㄡ" => "iu", "ㄢ" => "ien", "ㄣ" => "in", "ㄤ" => "iang", "ㄥ" => "ing"
        },
        "ㄨ" => {
          nil => "u", "ㄚ" => "ua", "ㄛ" => "uo", "ㄞ" => "uai", "ㄟ" => "ui",
          "ㄢ" => "uan", "ㄣ" => "un", "ㄤ" => "uang", "ㄥ" => "ung"
        },
        "ㄩ" => {nil => "ü", "ㄝ" => "üeh", "ㄢ" => "üan", "ㄣ" => "ün", "ㄥ" => "iung"}
      },
      zero: {
        "ㄧ" => {
          nil => "i", "ㄚ" => "ya", "ㄛ" => "yo", "ㄝ" => "yeh", "ㄞ" => "yai", "ㄠ" => "yao",
          "ㄡ" => "yu", "ㄢ" => "yen", "ㄣ" => "yin", "ㄤ" => "yang", "ㄥ" => "ying"
        },
        "ㄨ" => {
          nil => "wu", "ㄚ" => "wa", "ㄛ" => "wo", "ㄞ" => "wai", "ㄟ" => "wei",
          "ㄢ" => "wan", "ㄣ" => "wên", "ㄤ" => "wang", "ㄥ" => "wêng"
        },
        "ㄩ" => {nil => "yü", "ㄝ" => "yüeh", "ㄢ" => "yüan", "ㄣ" => "yün", "ㄥ" => "yung"}
      },
      empty_rime: {
        "ㄓ" => "chih", "ㄔ" => "ch'ih", "ㄕ" => "shih", "ㄖ" => "jih", "ㄗ" => "tzu", "ㄘ" => "tz'u", "ㄙ" => "ssu"
      },
      after: {
        %w[ㄨ ㄛ] => %w[ㄉ ㄊ ㄋ ㄌ ㄓ ㄔ ㄖ ㄗ ㄘ ㄙ].to_h { |initial| [initial, "o"] },
        %w[ㄨ ㄟ] => %w[ㄍ ㄎ].to_h { |initial| [initial, "uei"] }
      },
      overrides: {}
    }.freeze

    WADE_GILES_ALIASES = {
      "ko" => ["ㄍ", nil, "ㄜ"], "k'o" => ["ㄎ", nil, "ㄜ"], "ho" => ["ㄏ", nil, "ㄜ"], "yi" => [nil, "ㄧ", nil]
    }.transform_values(&:freeze).freeze

    MPS2_PLACEMENT = ->(spelling) { Pinyin::PLACEMENT.call(spelling) || (spelling.length - 1) }

    module_function

    def build(rules)
      Inventory::LETTERS.keys.each_with_object({}) do |parts, table|
        spelling = spell(rules, *parts)
        table[parts] = spelling.freeze if spelling
      end.freeze
    end

    def spell(rules, initial, medial, final)
      return rules[:overrides][[initial, medial, final]] if rules[:overrides].key?([initial, medial, final])
      return rules.dig(:zero, medial, final) if initial.nil? && medial
      return rules.dig(:rimes, nil, final) if initial.nil?
      return empty_rime(rules, initial) if medial.nil? && final.nil?

      rime = rules.dig(:rimes, medial, final) or return nil
      rime = rules.dig(:after, [medial, final], initial) || rime
      "#{rules[:initials][initial]}#{rime}"
    end

    def empty_rime(rules, initial)
      return nil unless Inventory::EMPTY_RIME.include?(initial)

      rules[:empty_rime]&.[](initial) || "#{rules[:initials][initial]}#{rules[:rimes][nil][nil]}"
    end
  end
end
