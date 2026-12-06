# frozen_string_literal: true

module TaiwanPhonetics
  module Sandhi
    Token = Data.define(:text, :underlying, :surface) do
      def changed? = underlying.tone != surface.tone
    end

    Unit = Data.define(:text, :syllable, :phrase, :word, :word_size)

    YI = "一"
    BU = "不"
    ORDINAL = "第"
    COUNTING = %w[〇 零 一 二 三 四 五 六 七 八 九 十].freeze
    MONTH = "月"
    DATE_DAYS = %w[日 號].freeze
    NEUTRAL_UNDERLYING = {"個" => 4}.freeze
    ERHUA_CHARACTER = "兒"
    NEUTRAL = 5
    private_constant(
      :Unit,
      :YI,
      :BU,
      :ORDINAL,
      :COUNTING,
      :MONTH,
      :DATE_DAYS,
      :NEUTRAL_UNDERLYING,
      :ERHUA_CHARACTER,
      :NEUTRAL
    )

    module_function

    def call(phrases)
      units = layout(phrases)
      base = units.map { |unit| unit.syllable.tone }
      tones = base.dup
      yi_bu(units, base, tones)
      third_tone(units, base, tones)
      units.each_with_index.map do |unit, index|
        surface = Syllable.new(**unit.syllable.to_h, tone: tones[index])
        Token.new(text: unit.text, underlying: unit.syllable, surface: surface)
      end
    end

    def layout(phrases)
      raise Error.new("phrases must be an Array of phrases", kind: :sandhi_shape) unless phrases.is_a?(Array)

      word = -1
      phrases.each_with_index.flat_map do |phrase, phrase_index|
        unless phrase.is_a?(Array)
          raise Error.new("a phrase must be an Array of [text, reading] words", kind: :sandhi_shape)
        end

        phrase.flat_map do |entry|
          word += 1
          pieces = align(*pair(entry))
          pieces.map { |text, syllable| Unit.new(text, syllable, phrase_index, word, pieces.length) }
        end
      end
    end

    def pair(entry)
      unless entry.is_a?(Array) && entry.length == 2
        raise Error.new("a word must be a [text, reading] pair, got #{entry.inspect}", kind: :sandhi_shape)
      end

      unless entry.all?(String)
        raise Error.new("a word must be a pair of Strings, got #{entry.inspect}", kind: :not_a_string)
      end

      entry
    end

    def align(text, reading)
      characters = text.chars
      pieces = TaiwanPhonetics.syllables(reading).map do |syllable|
        if syllable.tone.nil?
          raise(
            Error.new(
              "#{reading.inspect} has a syllable without a tone; sandhi needs tones",
              kind: :toneless_sandhi
            )
          )
        end

        character = characters.shift
        if character.nil?
          raise Error.new("#{reading.inspect} has more syllables than #{text.inspect}", kind: :sandhi_shape)
        end

        character += characters.shift if syllable.erhua? && characters.first == ERHUA_CHARACTER
        [character, syllable]
      end

      unless characters.empty?
        raise Error.new("#{text.inspect} has more characters than #{reading.inspect}", kind: :sandhi_shape)
      end

      pieces
    end

    def yi_bu(units, base, tones)
      units.each_index do |index|
        next if base[index] == NEUTRAL

        following = following_tone(units, base, index)
        case units[index].text
        when YI
          tones[index] = (following.nil? || plain_yi?(units, index)) ? 1 : shifted(base[index], following)
        when BU
          tones[index] = shifted(base[index], following)
        end
      end
    end

    def shifted(own, following)
      return 2 if following == 4
      return own if following == NEUTRAL && [2, 4].include?(own)

      4
    end

    def following_tone(units, base, index)
      return nil unless same_phrase?(units, index)

      tone = base[index + 1]
      (tone == NEUTRAL) ? NEUTRAL_UNDERLYING.fetch(units[index + 1].text, tone) : tone
    end

    def plain_yi?(units, index)
      before = (index.zero? || !same_phrase?(units, index - 1)) ? nil : units[index - 1].text[-1]
      after = units[index + 1].text[0]
      counted = before == ORDINAL || COUNTING.include?(before) || COUNTING.include?(after)
      dated = after == MONTH || (before == MONTH && DATE_DAYS.include?(after))

      counted || dated || word_end?(units, index)
    end

    def third_tone(units, base, tones)
      third = -> (index) { base[index] == 3 && ![YI, BU].include?(units[index].text) }
      (units.length - 1).times do |index|
        tones[index] = 2 if same_word?(units, index) && third.call(index) && third.call(index + 1)
      end

      (units.length - 2).downto(0) do |index|
        next if same_word?(units, index) || !same_phrase?(units, index)

        tones[index] = 2 if third.call(index) && tones[index + 1] == 3
      end
    end

    def same_phrase?(units, index)
      following = units[index + 1]
      !following.nil? && following.phrase == units[index].phrase
    end

    def same_word?(units, index)
      following = units[index + 1]
      !following.nil? && following.word == units[index].word
    end

    def word_end?(units, index)
      units[index].word_size > 1 && !same_word?(units, index)
    end

    private_class_method(
      :layout,
      :pair,
      :align,
      :yi_bu,
      :shifted,
      :following_tone,
      :plain_yi?,
      :third_tone,
      :same_phrase?,
      :same_word?,
      :word_end?
    )
  end
end
