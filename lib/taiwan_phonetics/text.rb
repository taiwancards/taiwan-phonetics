# frozen_string_literal: true

module TaiwanPhonetics
  module Text
    Word = Data.define(:text, :script)

    FULL_WIDTH = /[０-９Ａ-Ｚａ-ｚ＇]/
    ZHUYIN_CORE = "ㄅ-ㄯㆠ-ㆿˉˊˇˋ˙"
    ZHUYIN_CHAR = "#{ZHUYIN_CORE}´`｀^·・•‧一丨︱"
    LATIN_CHAR = "[\\p{L}\\p{M}0-9⁰¹²³⁴⁵˚&&[^\\p{Han}#{ZHUYIN_CORE}]]"
    APOSTROPHES = "'’ʼ`‘"
    TOKEN = /
      (?<zhuyin>[#{ZHUYIN_CHAR}]*[#{ZHUYIN_CORE}][#{ZHUYIN_CHAR}]*)
      |(?<latin>#{LATIN_CHAR}(?:#{LATIN_CHAR}|[#{APOSTROPHES}](?=#{LATIN_CHAR})|(?<=[uU]):|(?<=[eE])\^)*)
      |(?<other>.)
    /mx
    NUMBER = /\A[0-9⁰¹²³⁴⁵]+\z/

    module_function

    def tokens(text)
      raise Error.new("expected a String, got #{text.class}", kind: :not_a_string) unless text.is_a?(String)

      folded = utf8(text).gsub(FULL_WIDTH) { |char| (char.ord - 0xFEE0).chr(Encoding::UTF_8) }
      list = []
      folded.scan(TOKEN) { list << classify(Regexp.last_match, list.last) }
      list
    end

    def utf8(text)
      converted = text.encode(Encoding::UTF_8)
      return converted if converted.valid_encoding?

      raise Error.new("text is not valid #{text.encoding}", kind: :invalid_encoding)
    rescue EncodingError
      raise Error.new("text is not valid Unicode", kind: :invalid_encoding)
    end

    def classify(match, previous)
      return Word.new(match[:zhuyin], :zhuyin) if match[:zhuyin]

      if (latin = match[:latin])
        return Word.new(latin, :latin) unless latin.match?(NUMBER)
        if previous.is_a?(Word) && previous.script == :zhuyin
          raise(
            Error.new(
              "tone digits after zhuyin are not a zhuyin notation: #{latin}",
              kind: :tone_digits_after_zhuyin
            )
          )
        end

        return latin
      end

      other = match[:other]
      if other.match?(/\p{Han}/)
        raise Error.new("#{other} is a Han character; convert readings, not characters", kind: :han_character)
      end

      other
    end
  end
end
