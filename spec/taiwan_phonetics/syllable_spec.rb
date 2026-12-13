# frozen_string_literal: true

RSpec.describe TaiwanPhonetics::Syllable do
  def zhuyin(text) = TaiwanPhonetics.syllable(text, from: :zhuyin)

  describe "one zhuyin syllable" do
    it "splits a syllable into initial, medial, final and tone" do
      expect(zhuyin("ㄓㄨㄤˋ").to_h).to(
        eq(initial: "ㄓ", medial: "ㄨ", final: "ㄤ", tone: 4, erhua: false)
      )
    end

    it "reads an unmarked syllable as the first tone" do
      expect(zhuyin("ㄇㄚ").tone).to(eq(1))
    end

    it "accepts the macron as an explicit first tone" do
      expect(zhuyin("ㄇㄚˉ").tone).to(eq(1))
    end

    it "reads the neutral dot before or after the syllable" do
      expect(zhuyin("˙ㄇㄚ").tone).to(eq(5))
      expect(zhuyin("ㄇㄚ˙").tone).to(eq(5))
    end

    it "keeps syllables without initial or without final" do
      expect(zhuyin("ㄧㄥˊ").to_h).to(include(initial: nil, medial: "ㄧ", final: "ㄥ"))
      expect(zhuyin("ㄕˋ").to_h).to(include(initial: "ㄕ", medial: nil, final: nil))
      expect(zhuyin("ㄦˊ").to_h).to(include(initial: nil, medial: nil, final: "ㄦ"))
    end

    it "reads ㄦ after a syllable as erhua, with the tone mark before it" do
      expect(zhuyin("ㄉㄧㄢˇㄦ").to_h).to(
        eq(initial: "ㄉ", medial: "ㄧ", final: "ㄢ", tone: 3, erhua: true)
      )
      expect(zhuyin("ㄉㄧㄡㄦ").to_h).to(include(tone: 1, erhua: true))
      expect(zhuyin("˙ㄅㄚㄦ").to_h).to(include(tone: 5, erhua: true))
    end

    it "rejects combinations the inventory does not attest" do
      %w[ㄐㄚ ㄅㄩ ㄍㄧ ㄈㄧ ㄅㄦ ㄎㄟ].each do |text|
        expect { zhuyin(text) }.to(raise_error(TaiwanPhonetics::Error, /not a syllable/))
      end
    end

    it "rejects components out of order" do
      %w[ㄚㄅ ㄧㄅ ㄢㄧ ㄤㄨㄍ ㄅㄚㄉ].each do |text|
        expect { zhuyin(text) }.to(
          raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:malformed)) }
        )
      end
    end

    it "rejects stray and conflicting tone marks" do
      %w[ˊ ˊㄇㄚ ㄇˊㄚ ㄇㄚˊˊ ㄇㄚˊˇ ˙ㄇㄚˊ ˙ㄇㄚ˙ ㄇ˙ㄚ ㄉㄧㄢㄦˇ].each do |text|
        expect { zhuyin(text) }.to(raise_error(TaiwanPhonetics::Error))
      end
    end

    it "rejects text that is not zhuyin" do
      ["", "ma", "ㄇㄚ ", "ㄇa", "媽"].each do |text|
        expect { zhuyin(text) }.to(raise_error(TaiwanPhonetics::Error))
      end
    end
  end

  describe ".new" do
    it "builds a syllable from components" do
      syllable = described_class.new(initial: "ㄒ", medial: "ㄩ", final: "ㄝ", tone: 2)

      expect(syllable.to_zhuyin).to(eq("ㄒㄩㄝˊ"))
      expect(syllable.erhua?).to(be(false))
    end

    it "rejects a tone outside 1 to 5" do
      [0, 6, 2.0, "2"].each do |tone|
        expect { described_class.new(final: "ㄚ", tone: tone) }.to(raise_error(TaiwanPhonetics::Error, /tone/))
      end
    end

    it "accepts an unknown tone as nil" do
      syllable = described_class.new(initial: "ㄇ", final: "ㄚ", tone: nil)

      expect(syllable.tone).to(be_nil)
      expect(syllable.to_pinyin).to(eq("ma"))
      expect(syllable.to_zhuyin).to(eq("ㄇㄚ"))
    end

    it "rejects an erhua flag that is not true or false" do
      expect { described_class.new(final: "ㄚ", erhua: 1) }.to(
        raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:invalid_option)) }
      )
    end

    it "allows bare ㄑ only in the neutral tone, as the index records it" do
      expect(described_class.new(initial: "ㄑ", tone: 5).to_zhuyin).to(eq("˙ㄑ"))
      expect { described_class.new(initial: "ㄑ", tone: 2) }.to(raise_error(TaiwanPhonetics::Error, /neutral/))
    end

    it "refuses erhua on ㄦ, bare ㄜ and bare ㄑ" do
      [{final: "ㄦ"}, {final: "ㄜ"}, {initial: "ㄑ", tone: 5}].each do |parts|
        expect { described_class.new(**parts, erhua: true) }.to(raise_error(TaiwanPhonetics::Error, /erhua/))
      end
    end

    it "is frozen and compared by value" do
      one = zhuyin("ㄋㄧˇ")

      expect(one).to(be_frozen)
      expect(one).to(eq(TaiwanPhonetics.syllable("nǐ")))
    end
  end

  describe "#spell" do
    it "spells the syllable in any system, named as a Symbol or in Chinese" do
      syllable = zhuyin("ㄓˋ")

      expect(syllable.spell).to(eq("ㄓˋ"))
      expect(syllable.spell(:zhuyin, tones: :none)).to(eq("ㄓ"))
      expect(syllable.spell(:tongyong)).to(eq("jhìh"))
      expect(syllable.spell(:mps2)).to(eq("jr̀"))
      expect(syllable.spell("注音二式", tones: :numbers)).to(eq("jr4"))
      expect(zhuyin("ㄇㄚˇ").spell("注音")).to(eq("ㄇㄚˇ"))
      expect(zhuyin("ㄓㄨㄤˋ").spell(:wade_giles)).to(eq("chuang4"))
    end

    it "refuses a tones: value the system does not write" do
      syllable = zhuyin("ㄇㄚ")

      [%i[pinyin superscript], %i[zhuyin numbers], %i[wade_giles marks]].each do |system, tones|
        expect { syllable.spell(system, tones: tones) }.to(
          raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:invalid_option)) }
        )
      end
    end
  end

  describe "#to_zhuyin" do
    it "writes the neutral dot first and tone marks last" do
      expect(zhuyin("ㄇㄚ˙").to_zhuyin).to(eq("˙ㄇㄚ"))
      expect(zhuyin("ㄇㄚˉ").to_zhuyin).to(eq("ㄇㄚ"))
      expect(zhuyin("ㄉㄧㄢˇㄦ").to_s).to(eq("ㄉㄧㄢˇㄦ"))
    end
  end

  describe "#to_pinyin" do
    it "places the tone mark by the standard rule" do
      {
        "ㄍㄨㄟˇ" => "guǐ",
        "ㄌㄧㄡˊ" => "liú",
        "ㄉㄨㄛ" => "duō",
        "ㄒㄧㄝˇ" => "xiě",
        "ㄌㄩㄝˋ" => "lüè",
        "ㄐㄩㄥˇ" => "jiǒng",
        "ㄧㄡˊ" => "yóu",
        "ㄨㄟ" => "wēi",
        "ㄋㄩˇ" => "nǚ",
        "ㄦˊ" => "ér",
        "ㄏㄠˇ" => "hǎo",
        "ㄍㄡˋ" => "gòu",
        "ㄝˊ" => "ế",
        "ㄝˇ" => "ê̌",
        "ㄝˋ" => "ề",
        "ㄕˋ" => "shì",
        "ㄑㄩㄢˊ" => "quán",
        "ㄩㄣˋ" => "yùn",
        "ㄨㄥ" => "wēng",
        "ㄏㄨㄥˊ" => "hóng",
        "ㄅㄛˊ" => "bó",
        "ㄍㄨㄜˊ" => "gué",
        "ㄈㄧㄠˋ" => "fiào",
        "ㄌㄩㄢˊ" => "lüán",
        "ㄉㄧㄢˇㄦ" => "diǎnr"
      }.each do |zhuyin, pinyin|
        expect(zhuyin(zhuyin).to_pinyin).to(eq(pinyin))
      end
    end

    it "leaves the neutral tone unmarked" do
      expect(zhuyin("˙ㄉㄜ").to_pinyin).to(eq("de"))
      expect(zhuyin("˙ㄑ").to_pinyin).to(eq("q"))
    end

    it "numbers every tone, the neutral one as 5" do
      expect(zhuyin("ㄇㄚ").to_pinyin(numbered: true)).to(eq("ma1"))
      expect(zhuyin("˙ㄇㄚ").to_pinyin(numbered: true)).to(eq("ma5"))
      expect(zhuyin("ㄌㄩˋ").to_pinyin(numbered: true)).to(eq("lü4"))
      expect(zhuyin("ㄉㄧㄢˇㄦ").to_pinyin(numbered: true)).to(eq("dianr3"))
    end
  end
end
