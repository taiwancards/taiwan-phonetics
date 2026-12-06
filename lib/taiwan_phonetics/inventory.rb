# frozen_string_literal: true

module TaiwanPhonetics
  module Inventory
    PATTERN = /\A(?<initial>[ㄅ-ㄙ])?(?<medial>[ㄧㄨㄩ])?(?<final>[ㄚ-ㄦ])?\z/

    SYLLABLES = %w[
      ㄧ ㄧㄚ ㄧㄛ ㄧㄝ ㄧㄞ ㄧㄠ ㄧㄡ ㄧㄢ ㄧㄣ ㄧㄤ ㄧㄥ ㄨ ㄨㄚ ㄨㄛ ㄨㄞ ㄨㄟ ㄨㄢ ㄨㄣ ㄨㄤ ㄨㄥ ㄩ ㄩㄝ ㄩㄢ ㄩㄣ ㄩㄥ
      ㄚ ㄛ ㄜ ㄝ ㄞ ㄟ ㄠ ㄡ ㄢ ㄣ ㄤ ㄥ ㄦ
      ㄅㄧ ㄅㄧㄝ ㄅㄧㄠ ㄅㄧㄢ ㄅㄧㄣ ㄅㄧㄥ ㄅㄨ ㄅㄚ ㄅㄛ ㄅㄞ ㄅㄟ ㄅㄠ ㄅㄢ ㄅㄣ ㄅㄤ ㄅㄥ
      ㄆㄧ ㄆㄧㄚ ㄆㄧㄝ ㄆㄧㄠ ㄆㄧㄢ ㄆㄧㄣ ㄆㄧㄥ ㄆㄨ ㄆㄚ ㄆㄛ ㄆㄞ ㄆㄟ ㄆㄠ ㄆㄡ ㄆㄢ ㄆㄣ ㄆㄤ ㄆㄥ
      ㄇㄧ ㄇㄧㄝ ㄇㄧㄠ ㄇㄧㄡ ㄇㄧㄢ ㄇㄧㄣ ㄇㄧㄥ ㄇㄨ ㄇㄚ ㄇㄛ ㄇㄜ ㄇㄞ ㄇㄟ ㄇㄠ ㄇㄡ ㄇㄢ ㄇㄣ ㄇㄤ ㄇㄥ
      ㄈㄧㄠ ㄈㄨ ㄈㄚ ㄈㄛ ㄈㄟ ㄈㄡ ㄈㄢ ㄈㄣ ㄈㄤ ㄈㄥ
      ㄉㄧ ㄉㄧㄚ ㄉㄧㄝ ㄉㄧㄠ ㄉㄧㄡ ㄉㄧㄢ ㄉㄧㄥ ㄉㄨ ㄉㄨㄛ ㄉㄨㄟ ㄉㄨㄢ ㄉㄨㄣ ㄉㄨㄥ
      ㄉㄚ ㄉㄜ ㄉㄞ ㄉㄟ ㄉㄠ ㄉㄡ ㄉㄢ ㄉㄣ ㄉㄤ ㄉㄥ
      ㄊㄧ ㄊㄧㄝ ㄊㄧㄠ ㄊㄧㄢ ㄊㄧㄥ ㄊㄨ ㄊㄨㄛ ㄊㄨㄟ ㄊㄨㄢ ㄊㄨㄣ ㄊㄨㄥ ㄊㄚ ㄊㄜ ㄊㄞ ㄊㄠ ㄊㄡ ㄊㄢ ㄊㄤ ㄊㄥ
      ㄋㄧ ㄋㄧㄝ ㄋㄧㄠ ㄋㄧㄡ ㄋㄧㄢ ㄋㄧㄣ ㄋㄧㄤ ㄋㄧㄥ ㄋㄨ ㄋㄨㄛ ㄋㄨㄟ ㄋㄨㄢ ㄋㄨㄣ ㄋㄨㄥ ㄋㄩ ㄋㄩㄝ
      ㄋㄚ ㄋㄜ ㄋㄞ ㄋㄟ ㄋㄠ ㄋㄡ ㄋㄢ ㄋㄣ ㄋㄤ ㄋㄥ
      ㄌㄧ ㄌㄧㄚ ㄌㄧㄝ ㄌㄧㄠ ㄌㄧㄡ ㄌㄧㄢ ㄌㄧㄣ ㄌㄧㄤ ㄌㄧㄥ ㄌㄨ ㄌㄨㄛ ㄌㄨㄢ ㄌㄨㄣ ㄌㄨㄥ ㄌㄩ ㄌㄩㄝ ㄌㄩㄢ
      ㄌㄚ ㄌㄛ ㄌㄜ ㄌㄞ ㄌㄟ ㄌㄠ ㄌㄡ ㄌㄢ ㄌㄤ ㄌㄥ
      ㄍㄨ ㄍㄨㄚ ㄍㄨㄛ ㄍㄨㄜ ㄍㄨㄞ ㄍㄨㄟ ㄍㄨㄢ ㄍㄨㄣ ㄍㄨㄤ ㄍㄨㄥ ㄍㄚ ㄍㄜ ㄍㄞ ㄍㄟ ㄍㄠ ㄍㄡ ㄍㄢ ㄍㄣ ㄍㄤ ㄍㄥ
      ㄎㄨ ㄎㄨㄚ ㄎㄨㄛ ㄎㄨㄞ ㄎㄨㄟ ㄎㄨㄢ ㄎㄨㄣ ㄎㄨㄤ ㄎㄨㄥ ㄎㄚ ㄎㄜ ㄎㄞ ㄎㄠ ㄎㄡ ㄎㄢ ㄎㄣ ㄎㄤ ㄎㄥ
      ㄏㄨ ㄏㄨㄚ ㄏㄨㄛ ㄏㄨㄞ ㄏㄨㄟ ㄏㄨㄢ ㄏㄨㄣ ㄏㄨㄤ ㄏㄨㄥ ㄏㄚ ㄏㄜ ㄏㄞ ㄏㄟ ㄏㄠ ㄏㄡ ㄏㄢ ㄏㄣ ㄏㄤ ㄏㄥ
      ㄐㄧ ㄐㄧㄚ ㄐㄧㄝ ㄐㄧㄠ ㄐㄧㄡ ㄐㄧㄢ ㄐㄧㄣ ㄐㄧㄤ ㄐㄧㄥ ㄐㄩ ㄐㄩㄝ ㄐㄩㄢ ㄐㄩㄣ ㄐㄩㄥ
      ㄑ ㄑㄧ ㄑㄧㄚ ㄑㄧㄝ ㄑㄧㄠ ㄑㄧㄡ ㄑㄧㄢ ㄑㄧㄣ ㄑㄧㄤ ㄑㄧㄥ ㄑㄩ ㄑㄩㄝ ㄑㄩㄢ ㄑㄩㄣ ㄑㄩㄥ
      ㄒㄧ ㄒㄧㄚ ㄒㄧㄝ ㄒㄧㄠ ㄒㄧㄡ ㄒㄧㄢ ㄒㄧㄣ ㄒㄧㄤ ㄒㄧㄥ ㄒㄩ ㄒㄩㄝ ㄒㄩㄢ ㄒㄩㄣ ㄒㄩㄥ
      ㄓ ㄓㄨ ㄓㄨㄚ ㄓㄨㄛ ㄓㄨㄞ ㄓㄨㄟ ㄓㄨㄢ ㄓㄨㄣ ㄓㄨㄤ ㄓㄨㄥ ㄓㄚ ㄓㄜ ㄓㄞ ㄓㄟ ㄓㄠ ㄓㄡ ㄓㄢ ㄓㄣ ㄓㄤ ㄓㄥ
      ㄔ ㄔㄨ ㄔㄨㄚ ㄔㄨㄛ ㄔㄨㄞ ㄔㄨㄟ ㄔㄨㄢ ㄔㄨㄣ ㄔㄨㄤ ㄔㄨㄥ ㄔㄚ ㄔㄜ ㄔㄞ ㄔㄠ ㄔㄡ ㄔㄢ ㄔㄣ ㄔㄤ ㄔㄥ
      ㄕ ㄕㄨ ㄕㄨㄚ ㄕㄨㄛ ㄕㄨㄞ ㄕㄨㄟ ㄕㄨㄢ ㄕㄨㄣ ㄕㄨㄤ ㄕㄚ ㄕㄜ ㄕㄞ ㄕㄟ ㄕㄠ ㄕㄡ ㄕㄢ ㄕㄣ ㄕㄤ ㄕㄥ
      ㄖ ㄖㄨ ㄖㄨㄛ ㄖㄨㄟ ㄖㄨㄢ ㄖㄨㄣ ㄖㄨㄥ ㄖㄜ ㄖㄠ ㄖㄡ ㄖㄢ ㄖㄣ ㄖㄤ ㄖㄥ
      ㄗ ㄗㄨ ㄗㄨㄛ ㄗㄨㄟ ㄗㄨㄢ ㄗㄨㄣ ㄗㄨㄥ ㄗㄚ ㄗㄜ ㄗㄞ ㄗㄟ ㄗㄠ ㄗㄡ ㄗㄢ ㄗㄣ ㄗㄤ ㄗㄥ
      ㄘ ㄘㄨ ㄘㄨㄛ ㄘㄨㄟ ㄘㄨㄢ ㄘㄨㄣ ㄘㄨㄥ ㄘㄚ ㄘㄜ ㄘㄞ ㄘㄠ ㄘㄡ ㄘㄢ ㄘㄣ ㄘㄤ ㄘㄥ
      ㄙ ㄙㄨ ㄙㄨㄛ ㄙㄨㄟ ㄙㄨㄢ ㄙㄨㄣ ㄙㄨㄥ ㄙㄚ ㄙㄜ ㄙㄞ ㄙㄟ ㄙㄠ ㄙㄡ ㄙㄢ ㄙㄣ ㄙㄤ ㄙㄥ
    ].freeze

    TONES = [1, 2, 3, 4, 5].freeze
    TONE_MARKS = {1 => "", 2 => "ˊ", 3 => "ˇ", 4 => "ˋ"}.freeze
    TONES_READ = {"ˉ" => 1, "ˊ" => 2, "ˇ" => 3, "ˋ" => 4}.freeze
    NEUTRAL_MARK = "˙"
    ERHUA = "ㄦ"

    NEUTRAL_ONLY = %w[ㄑ].freeze
    WITHOUT_ERHUA = %w[ㄑ ㄜ ㄦ].freeze

    INITIALS = {
      "ㄅ" => "b", "ㄆ" => "p", "ㄇ" => "m", "ㄈ" => "f", "ㄉ" => "d", "ㄊ" => "t", "ㄋ" => "n",
      "ㄌ" => "l", "ㄍ" => "g", "ㄎ" => "k", "ㄏ" => "h", "ㄐ" => "j", "ㄑ" => "q", "ㄒ" => "x",
      "ㄓ" => "zh", "ㄔ" => "ch", "ㄕ" => "sh", "ㄖ" => "r", "ㄗ" => "z", "ㄘ" => "c", "ㄙ" => "s"
    }.freeze

    RIMES = {
      nil => {
        nil => "", "ㄚ" => "a", "ㄛ" => "o", "ㄜ" => "e", "ㄝ" => "ê", "ㄞ" => "ai", "ㄟ" => "ei",
        "ㄠ" => "ao", "ㄡ" => "ou", "ㄢ" => "an", "ㄣ" => "en", "ㄤ" => "ang", "ㄥ" => "eng", "ㄦ" => "er"
      }.freeze,
      "ㄧ" => {
        nil => "i", "ㄚ" => "ia", "ㄛ" => "io", "ㄝ" => "ie", "ㄞ" => "iai", "ㄠ" => "iao",
        "ㄡ" => "iu", "ㄢ" => "ian", "ㄣ" => "in", "ㄤ" => "iang", "ㄥ" => "ing"
      }.freeze,
      "ㄨ" => {
        nil => "u", "ㄚ" => "ua", "ㄛ" => "uo", "ㄜ" => "ue", "ㄞ" => "uai", "ㄟ" => "ui",
        "ㄢ" => "uan", "ㄣ" => "un", "ㄤ" => "uang", "ㄥ" => "ong"
      }.freeze,
      "ㄩ" => {nil => "ü", "ㄝ" => "üe", "ㄢ" => "üan", "ㄣ" => "ün", "ㄥ" => "iong"}.freeze
    }.freeze

    ZERO_INITIAL = {
      "ㄧ" => {
        nil => "yi", "ㄚ" => "ya", "ㄛ" => "yo", "ㄝ" => "ye", "ㄞ" => "yai", "ㄠ" => "yao",
        "ㄡ" => "you", "ㄢ" => "yan", "ㄣ" => "yin", "ㄤ" => "yang", "ㄥ" => "ying"
      }.freeze,
      "ㄨ" => {
        nil => "wu", "ㄚ" => "wa", "ㄛ" => "wo", "ㄞ" => "wai", "ㄟ" => "wei",
        "ㄢ" => "wan", "ㄣ" => "wen", "ㄤ" => "wang", "ㄥ" => "weng"
      }.freeze,
      "ㄩ" => {nil => "yu", "ㄝ" => "yue", "ㄢ" => "yuan", "ㄣ" => "yun", "ㄥ" => "yong"}.freeze
    }.freeze

    EMPTY_RIME = %w[ㄓ ㄔ ㄕ ㄖ ㄗ ㄘ ㄙ].freeze
    PALATALS = %w[ㄐ ㄑ ㄒ].freeze

    module_function

    def components(letters)
      match = PATTERN.match(letters)
      match && [match[:initial], match[:medial], match[:final]].freeze
    end

    def parts(syllable) = [syllable.initial, syllable.medial, syllable.final]

    def letters(syllable) = LETTERS.fetch(parts(syllable))

    def spell(initial, medial, final)
      return ZERO_INITIAL.fetch(medial).fetch(final) if initial.nil? && medial

      rime = RIMES.fetch(medial).fetch(final)
      rime = "i" if rime.empty? && EMPTY_RIME.include?(initial)
      rime = rime.tr("ü", "u") if PALATALS.include?(initial)
      "#{INITIALS.fetch(initial, "")}#{rime}"
    end

    LETTERS = SYLLABLES.to_h { |letters| [components(letters), letters] }.freeze
    SPELLINGS = LETTERS.keys.to_h { |parts| [parts, spell(*parts).freeze] }.freeze
  end
end
