# frozen_string_literal: true

module TaiwanPhonetics
  module Systems
    NAMES = %i[zhuyin pinyin tongyong wade_giles mps2].freeze
    UNMARKED = [nil, :toneless, :notation].freeze
    CHINESE_NAMES = {
      "注音" => :zhuyin,
      "漢語拼音" => :pinyin,
      "拼音" => :pinyin,
      "通用拼音" => :tongyong,
      "威妥瑪" => :wade_giles,
      "威妥瑪拼音" => :wade_giles,
      "注音二式" => :mps2,
      "國語注音符號第二式" => :mps2
    }.freeze

    SCHEMES = {
      pinyin: Scheme.new(
        label: "Hanyu Pinyin",
        spellings: Inventory::SPELLINGS,
        marked: [1, 2, 3, 4],
        unmarked: 5,
        placement: Pinyin::PLACEMENT,
        erhua: true,
        aliases: Pinyin.aliases,
        replacements: Pinyin::REPLACEMENTS
      ),
      tongyong: Scheme.new(
        label: "Tongyong Pinyin",
        spellings: Spellings.build(Spellings::TONGYONG),
        marked: [2, 3, 4],
        unmarked: 1,
        placement: Pinyin::PLACEMENT,
        neutral_suffix: "˚",
        replacements: {"\u0306" => "\u030C"}
      ),
      wade_giles: Scheme.new(
        label: "Wade–Giles",
        spellings: Spellings.build(Spellings::WADE_GILES),
        marked: [],
        unmarked: 1,
        placement: nil,
        apostrophe_letter: true,
        numbered_unmarked: 1,
        plain: true,
        aliases: Spellings::WADE_GILES_ALIASES,
        replacements: {"u:" => "u\u0308", "\u0306" => ""}
      ),
      mps2: Scheme.new(
        label: "MPS II",
        spellings: Spellings.build(Spellings::MPS2),
        marked: [1, 2, 3, 4],
        unmarked: 5,
        placement: Spellings::MPS2_PLACEMENT,
        markable: /[aeêioruz]/,
        replacements: {"\u0306" => "\u030C"}
      )
    }.freeze

    module_function

    def resolve(name)
      return name if NAMES.include?(name)
      return name.to_sym if name.is_a?(String) && NAMES.map(&:to_s).include?(name)

      CHINESE_NAMES.fetch(name) do
        raise Error.new("unknown system #{name.inspect}; use one of #{NAMES.inspect}", kind: :unknown_system)
      end
    end

    def scheme(name) = SCHEMES.fetch(resolve(name))

    def spell(syllable, system, tones)
      system = resolve(system)
      return scheme(system).spell(syllable, tones) unless system == :zhuyin
      unless [nil, :marks, :none].include?(tones)
        raise Error.new("zhuyin writes tones as marks; tones: must be :marks or :none", kind: :invalid_option)
      end

      body = if tones == :none || syllable.tone.nil?
        Inventory.letters(syllable)
      elsif syllable.tone == 5
        "#{Inventory::NEUTRAL_MARK}#{Inventory.letters(syllable)}"
      else
        "#{Inventory.letters(syllable)}#{Inventory::TONE_MARKS.fetch(syllable.tone)}"
      end

      syllable.erhua? ? "#{body}#{Inventory::ERHUA}" : body
    end

    def options(from, unmarked)
      unless UNMARKED.include?(unmarked)
        raise Error.new("unmarked: must be nil, :toneless or :notation, got #{unmarked.inspect}", kind: :invalid_option)
      end

      from.nil? ? nil : resolve(from)
    end

    def check_tones(system, tones)
      return if tones.nil?

      allowed = (system == :zhuyin) ? %i[marks none] : Scheme::TONE_OPTIONS
      allowed -= [:marks] if system == :wade_giles
      return if allowed.include?(tones)

      raise(
        Error.new(
          "tones: for #{system} must be one of #{allowed.inspect}, got #{tones.inspect}",
          kind: :invalid_option
        )
      )
    end

    def read(text, from, unmarked)
      from = options(from, unmarked)
      tokens = Text.tokens(text)
      latin = from.nil? ? scheme(:pinyin) : (from == :zhuyin ? nil : scheme(from))
      words = tokens.grep(Text::Word)
      check_scripts(words, from)
      mode = latin&.mode(words.select { |word| word.script == :latin }.map(&:text))
      tokens.map do |token|
        next token unless token.is_a?(Text::Word)
        next Bopomofo.syllables(token.text, unmarked: unmarked) if token.script == :zhuyin

        latin.syllables(token.text, mode, unmarked)
      end
    end

    def check_scripts(words, from)
      return if from.nil?

      wrong = words.find { |word| (word.script == :zhuyin) != (from == :zhuyin) }
      return unless wrong

      raise(
        Error.new(
          "#{wrong.text.inspect} is not #{(from == :zhuyin) ? "zhuyin" : scheme(from).label}",
          kind: :wrong_script
        )
      )
    end
  end
end
