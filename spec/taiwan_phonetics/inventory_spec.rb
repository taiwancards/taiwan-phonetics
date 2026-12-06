# frozen_string_literal: true

RSpec.describe "Syllable inventory" do
  let(:entries) { VoiceIndex.entries }
  let(:inventory) { entries.map(&:toneless).uniq }

  it "reads the whole voice index" do
    expect(entries.length).to(eq(1467))
    expect(inventory.length).to(eq(418))
  end

  it "spells every syllable differently in pinyin" do
    spellings = inventory.map do |letters|
      TaiwanPhonetics.syllable(letters, unmarked: :toneless).spell(:pinyin, tones: :none)
    end

    expect(spellings.uniq.length).to(eq(418))
  end

  it "converts every zhuyin entry to the numbered pinyin of the index" do
    failures = entries.reject { |entry| TaiwanPhonetics.to_pinyin(entry.zhuyin, numbered: true) == entry.numbered }

    expect(failures).to(be_empty)
  end

  it "converts every numbered pinyin entry back to the zhuyin of the index" do
    failures = entries.reject { |entry| TaiwanPhonetics.to_zhuyin(entry.numbered) == entry.zhuyin }

    expect(failures).to(be_empty)
  end

  it "accepts the index's own notation with v for ü" do
    failures = entries.reject { |entry| TaiwanPhonetics.to_zhuyin(entry.numbered.tr("ü", "v")) == entry.zhuyin }

    expect(failures).to(be_empty)
  end

  it "round-trips every entry through tone-marked pinyin" do
    failures = entries.reject do |entry|
      TaiwanPhonetics.convert(TaiwanPhonetics.to_pinyin(entry.zhuyin), to: :zhuyin, unmarked: :notation) == entry.zhuyin
    end

    expect(failures).to(be_empty)
  end

  it "places a tone mark that decomposes to the letters and tone of the index" do
    digits = {"̄" => "1", "́" => "2", "̌" => "3", "̀" => "4"}
    failures = entries.reject do |entry|
      decomposed = TaiwanPhonetics.to_pinyin(entry.zhuyin).unicode_normalize(:nfd)
      tone = decomposed.chars.filter_map { |char| digits[char] }
      letters = decomposed.delete("̄́̌̀").unicode_normalize(:nfc)
      expected = entry.numbered.end_with?("5") ? [] : [entry.numbered[-1]]
      letters == entry.numbered[0...-1] && tone == expected
    end

    expect(failures).to(be_empty)
  end

  it "validates every toned entry of the index" do
    expect(entries.reject { |entry| TaiwanPhonetics.valid?(entry.zhuyin) }).to(be_empty)
  end

  it "rejects every other combination of initial, medial and final" do
    initials = [nil, *"ㄅㄆㄇㄈㄉㄊㄋㄌㄍㄎㄏㄐㄑㄒㄓㄔㄕㄖㄗㄘㄙ".chars]
    medials = [nil, *"ㄧㄨㄩ".chars]
    finals = [nil, *"ㄚㄛㄜㄝㄞㄟㄠㄡㄢㄣㄤㄥㄦ".chars]
    combinations = initials.product(medials, finals).map(&:join).reject(&:empty?)
    accepted = combinations.select { |letters|
      TaiwanPhonetics.valid?(letters) || TaiwanPhonetics.valid?("˙#{letters}")
    }
    erhua = accepted.select { |letters| letters.length > 1 && letters.end_with?("ㄦ") }
    finalless = inventory.select { |letters| letters.match?(/\A[ㄅ-ㄙ]?[ㄧㄨㄩ]?\z/) } - %w[ㄑ]

    expect(combinations.length).to(eq(1231))
    expect((accepted - erhua).sort).to(eq(inventory.sort))
    expect(erhua.sort).to(eq(finalless.map { |letters| "#{letters}ㄦ" }.sort))
  end
end
