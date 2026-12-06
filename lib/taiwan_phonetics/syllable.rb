# frozen_string_literal: true

module TaiwanPhonetics
  Syllable = Data.define(:initial, :medial, :final, :tone, :erhua) do
    def initialize(initial: nil, medial: nil, final: nil, tone: 1, erhua: false)
      letters = Inventory::LETTERS[[initial, medial, final]]
      if letters.nil?
        raise Error.new("not a syllable of the inventory: #{[initial, medial, final].join}", kind: :not_in_inventory)
      end

      unless tone.nil? || (tone.is_a?(Integer) && Inventory::TONES.include?(tone))
        raise Error.new("tone must be an Integer from 1 to 5 or nil, got #{tone.inspect}", kind: :invalid_option)
      end

      if tone && tone != 5 && Inventory::NEUTRAL_ONLY.include?(letters)
        raise Error.new("#{letters} carries only the neutral tone", kind: :not_in_inventory)
      end

      unless [true, false].include?(erhua)
        raise Error.new("erhua must be true or false, got #{erhua.inspect}", kind: :invalid_option)
      end

      if erhua && Inventory::WITHOUT_ERHUA.include?(letters)
        raise Error.new("#{letters} takes no erhua suffix", kind: :not_in_inventory)
      end

      super
    end

    def spell(system = :zhuyin, tones: nil) = Systems.spell(self, system, tones)

    def to_zhuyin = spell(:zhuyin)

    def to_pinyin(numbered: false) = spell(:pinyin, tones: numbered ? :numbers : :marks)

    def erhua? = erhua

    def to_s = to_zhuyin
  end
end
