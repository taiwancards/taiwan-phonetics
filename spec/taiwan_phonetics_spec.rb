# frozen_string_literal: true

RSpec.describe TaiwanPhonetics do
  it "has the version of the npm package and of the latest changelog entry" do
    package = JSON.parse(File.read(File.join(SharedData::ROOT, "js/package.json")))
    changelog = File.read(File.join(SharedData::ROOT, "CHANGELOG.md"))

    expect(TaiwanPhonetics::VERSION).to(eq(package["version"]))
    expect(changelog[/^## (\S+)/, 1]).to(eq(TaiwanPhonetics::VERSION))
  end

  describe ".convert" do
    it "converts between any two systems" do
      expect(described_class.convert("ㄧㄝˋ ㄕˋ", to: :pinyin)).to(eq("yè shì"))
      expect(described_class.convert("yè shì", to: :wade_giles)).to(eq("yeh4 shih4"))
      expect(described_class.convert("yeh4 shih4", from: :wade_giles, to: :tongyong)).to(eq("yè shìh"))
    end

    it "writes tones as marks, numbers or not at all" do
      expect(described_class.convert("ni3 hao3", to: :zhuyin, tones: :marks)).to(eq("ㄋㄧˇ ㄏㄠˇ"))
      expect(described_class.convert("ㄗㄠˇ ㄢ", to: :pinyin, tones: :numbers)).to(eq("zao3 an1"))
      expect(described_class.convert("ㄗㄠˇ ㄢ", to: :pinyin, tones: :none)).to(eq("zao an"))
      expect(described_class.convert("zǎo ān", to: :zhuyin, tones: :none)).to(eq("ㄗㄠ ㄢ"))
    end

    it "refuses an unknown tones: value" do
      expect { described_class.convert("ㄇㄚ", to: :pinyin, tones: :superscript) }.to(
        raise_error(TaiwanPhonetics::Error, /tones:/)
      )
      expect { described_class.convert("ma1", to: :zhuyin, tones: :numbers) }.to(
        raise_error(TaiwanPhonetics::Error, /tones:/)
      )
    end

    it "refuses an unknown unmarked: value" do
      expect { described_class.convert("ma", to: :zhuyin, unmarked: :first) }.to(
        raise_error(TaiwanPhonetics::Error, /unmarked:/)
      )
    end
  end

  describe ".to_pinyin and .to_zhuyin" do
    it "convert in both directions" do
      expect(described_class.to_pinyin("ㄅㄧㄢˋ ㄌㄧˋ ㄕㄤ ㄉㄧㄢˋ")).to(eq("biàn lì shāng diàn"))
      expect(described_class.to_pinyin("ㄅㄧㄢˋ ㄌㄧˋ ㄕㄤ ㄉㄧㄢˋ", numbered: true)).to(
        eq("bian4 li4 shang1 dian4")
      )
      expect(described_class.to_zhuyin("Táiwān")).to(eq("ㄊㄞˊ ㄨㄢ"))
      expect(described_class.to_zhuyin("ㄉㄜ˙")).to(eq("˙ㄉㄜ"))
    end
  end

  describe ".syllables" do
    it "returns one value per syllable in either script" do
      expect(described_class.syllables("ㄊㄞˊ ㄨㄢ").map(&:tone)).to(eq([2, 1]))
      expect(described_class.syllables("tái wān")).to(eq(described_class.syllables("ㄊㄞˊ ㄨㄢ")))
    end

    it "reads a named romanization" do
      expect(described_class.syllables("t'ai2-wan1", from: :wade_giles)).to(
        eq(described_class.syllables("ㄊㄞˊㄨㄢ"))
      )
    end
  end

  describe ".syllable" do
    it "parses exactly one syllable" do
      expect(described_class.syllable("ㄒㄧㄢ")).to(eq(described_class.syllable("xiān")))
      expect { described_class.syllable("Dà'ān") }.to(raise_error(TaiwanPhonetics::Error, /one syllable/))
      expect { described_class.syllable("ㄇㄚ,") }.to(raise_error(TaiwanPhonetics::Error, /one syllable/))
    end

    it "accepts a String subclass" do
      expect(described_class.syllable(Class.new(String).new("ma1")).to_h).to(
        eq(initial: "ㄇ", medial: nil, final: "ㄚ", tone: 1, erhua: false)
      )
    end

    it "refuses whitespace before reading the text" do
      expect { described_class.syllable("ㄪ ma") }.to(
        raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:malformed)) }
      )
    end

    it "reads a syllable in any Unicode encoding" do
      expect(described_class.syllable("ma1".encode(Encoding::UTF_16LE)).to_zhuyin).to(eq("ㄇㄚ"))
      expect { described_class.syllable("m a".encode(Encoding::UTF_16LE)) }.to(
        raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:malformed)) }
      )
    end

    it "refuses text that is not valid in its encoding with its own error" do
      [
        "ma\xFF".dup.force_encoding(Encoding::UTF_8),
        "ma \xFF".dup.force_encoding(Encoding::UTF_8),
        "ma\xFF".b,
        "\x00\xD8".dup.force_encoding(Encoding::UTF_16LE)
      ].each do |text|
        expect { described_class.syllable(text) }.to(
          raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:invalid_encoding)) }
        )
        expect(described_class.valid?(text)).to(be(false))
      end
    end
  end

  describe ".valid?" do
    it "accepts attested syllables with any tone" do
      %w[ㄓ ㄓˊ ㄓˇ ㄓˋ ˙ㄓ ㄓ˙ ㄓˉ ㄦ ㄧㄞˊ ㄌㄛ ˙ㄑ ㄉㄧㄢˇㄦ yái lüè].each do |text|
        expect(described_class.valid?(text)).to(be(true))
      end
    end

    it "accepts a syllable of a named romanization" do
      expect(described_class.valid?("jhih", from: :tongyong)).to(be(true))
      expect(described_class.valid?("jhih")).to(be(false))
    end

    it "rejects impossible combinations, wrong order and stray marks" do
      [
        "ㄐㄚ",
        "ㄍㄧ",
        "ㄚㄅ",
        "ㄅˊㄚ",
        "˙ㄇㄚˊ",
        "ㄇㄚˊˋ",
        "ㄑˊ",
        "ㄇㄚ ㄇㄚ",
        "",
        "jä",
        "tia1",
        nil,
        3
      ].each do |text|
        expect(described_class.valid?(text)).to(be(false))
      end
    end
  end
end
