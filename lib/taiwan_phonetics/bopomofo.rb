# frozen_string_literal: true

module TaiwanPhonetics
  module Bopomofo
    EMPTY_RIME_LETTER = "ㄭ"
    FOREIGN = /[ㄪㄫㄬㄮㄯㆠ-ㆿ]/
    LOOK_ALIKES = {
      "´" => "ˊ",
      "`" => "ˋ",
      "｀" => "ˋ",
      "^" => "ˇ",
      "·" => "˙",
      "・" => "˙",
      "•" => "˙",
      "‧" => "˙",
      "一" => "ㄧ",
      "丨" => "ㄧ",
      "︱" => "ㄧ"
    }.freeze
    NEUTRAL = Inventory::NEUTRAL_MARK

    module_function

    def syllables(word, unmarked: nil)
      text = normalize(word)
      found = divide(text, 0, {}, unmarked == :toneless)
      return found if found

      single(text)
      raise Error.new("cannot divide #{word.inspect} into zhuyin syllables", kind: :malformed)
    end

    def single(text)
      neutral = text.start_with?(NEUTRAL)
      rest = text.delete_prefix(NEUTRAL)
      if rest.end_with?(NEUTRAL)
        raise Error.new("two neutral tone marks in #{text.inspect}", kind: :malformed) if neutral

        neutral = true
        rest = rest.delete_suffix(NEUTRAL)
      end

      erhua = rest.length > 1 && rest.end_with?(Inventory::ERHUA)
      rest = rest.delete_suffix(Inventory::ERHUA) if erhua
      tone = Inventory::TONES_READ[rest[-1]]
      rest = rest[0...-1] if tone
      raise Error.new("neutral and full tone marked in #{text.inspect}", kind: :malformed) if tone && neutral

      parts = Inventory.components(rest)
      raise Error.new("malformed zhuyin syllable #{text.inspect}", kind: :malformed) if parts.nil? || rest.empty?

      initial, medial, final = parts
      Syllable.new(initial: initial, medial: medial, final: final, tone: neutral ? 5 : tone || 1, erhua: erhua)
    end

    def normalize(word)
      if (foreign = word[FOREIGN])
        raise(
          Error.new(
            "#{foreign} in #{word.inspect} is a Bopomofo letter for a language other than Mandarin",
            kind: :foreign_bopomofo
          )
        )
      end

      text = word.gsub(/[#{LOOK_ALIKES.keys.join}]/o, LOOK_ALIKES)
      text.gsub(/(.?)#{EMPTY_RIME_LETTER}/o) do
        initial = Regexp.last_match(1)
        unless Inventory::EMPTY_RIME.include?(initial)
          raise Error.new("ㄭ follows only ㄓㄔㄕㄖㄗㄘㄙ, in #{word.inspect}", kind: :malformed)
        end

        initial
      end
    end

    def divide(text, start, memo, toneless)
      return [] if start == text.length
      return memo[start] if memo.key?(start)

      memo[start] = candidates(text, start, toneless)
        .lazy
        .filter_map { |syllable, stop|
          rest = divide(text, stop, memo, toneless)
          [syllable, *rest] if rest
        }
        .first
    end

    def candidates(text, start, toneless)
      lead = text[start] == NEUTRAL
      from = lead ? start + 1 : start
      found = []
      3.downto(1) do |length|
        parts = Inventory.components(text[from, length].to_s)
        next unless parts && text[from, length].length == length && Inventory::LETTERS.key?(parts)

        endings(text, from + length, lead).each do |tone, erhua, stop|
          tone ||= toneless ? nil : 1
          syllable = build(parts, tone, erhua)
          found << [syllable, stop] if syllable
        end
      end

      found.each_with_index.sort_by { |(_, stop), position| [-stop, position] }.map(&:first)
    end

    def endings(text, at, lead)
      tone = lead ? nil : Inventory::TONES_READ[text[at]]
      after_tone = tone ? at + 1 : at
      options = [[tone, false, after_tone]]
      options << [tone, true, after_tone + 1] if text[after_tone] == Inventory::ERHUA
      options.map! { |found, erhua, stop| [lead ? 5 : found, erhua, stop] }
      options + trailing_neutral(text, options, lead)
    end

    def trailing_neutral(text, options, lead)
      return [] if lead

      options.filter_map do |tone, erhua, stop|
        [5, erhua, stop + 1] if tone.nil? && text[stop] == NEUTRAL && stop + 1 == text.length
      end
    end

    def build(parts, tone, erhua)
      initial, medial, final = parts
      Syllable.new(initial: initial, medial: medial, final: final, tone: tone, erhua: erhua)
    rescue Error
      nil
    end
  end
end
