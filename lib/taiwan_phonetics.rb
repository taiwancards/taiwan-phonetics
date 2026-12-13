# frozen_string_literal: true

require_relative "taiwan_phonetics/version"
require_relative "taiwan_phonetics/error"
require_relative "taiwan_phonetics/inventory"
require_relative "taiwan_phonetics/syllable"
require_relative "taiwan_phonetics/pinyin"
require_relative "taiwan_phonetics/spellings"
require_relative "taiwan_phonetics/scheme"
require_relative "taiwan_phonetics/systems"
require_relative "taiwan_phonetics/bopomofo"
require_relative "taiwan_phonetics/text"
require_relative "taiwan_phonetics/sandhi"

module TaiwanPhonetics
  private_constant :Inventory, :Pinyin, :Spellings, :Scheme, :Systems, :Bopomofo, :Text

  module_function

  def convert(text, to:, from: nil, tones: nil, unmarked: nil)
    to = Systems.resolve(to)
    Systems.check_tones(to, tones)

    output = +""
    previous_word = false
    Systems.read(text, from, unmarked).each do |item|
      if item.is_a?(Array)
        output << " " if previous_word
        output << item.map { |syllable| syllable.spell(to, tones: tones) }.join(" ")
      else
        output << item
      end

      previous_word = item.is_a?(Array)
    end

    output
  end

  def to_pinyin(text, numbered: false) = convert(text, to: :pinyin, tones: numbered ? :numbers : :marks)

  def to_zhuyin(text) = convert(text, to: :zhuyin)

  def syllables(text, from: nil, unmarked: nil) = Systems.read(text, from, unmarked).grep(Array).flatten

  def syllable(text, from: nil, unmarked: nil)
    Systems.options(from, unmarked)
    raise Error.new("expected a String, got #{text.class}", kind: :not_a_string) unless text.is_a?(String)

    text = Text.utf8(text)
    raise Error.new("expected one syllable, got #{text.inspect}", kind: :malformed) if text.match?(/[[:space:]]/)

    items = Systems.read(text, from, unmarked)
    found = items.grep(Array).flatten
    return found.first if found.length == 1 && items.length == 1

    raise Error.new("expected one syllable in #{text.inspect}, found #{found.length}", kind: :malformed)
  end

  def valid?(text, from: nil)
    Systems.options(from, nil)
    begin
      syllable(text, from: from)
      true
    rescue Error
      false
    end
  end

  def sandhi(phrases) = Sandhi.call(phrases)
end
