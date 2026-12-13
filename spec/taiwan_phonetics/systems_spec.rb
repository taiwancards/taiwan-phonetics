# frozen_string_literal: true

RSpec.describe "Taiwan romanizations" do
  let(:entries) { VoiceIndex.entries }
  let(:unsupported) { {tongyong: %w[ㄍㄨㄜ ㄑ], mps2: %w[ㄍㄨㄜ ㄑ ㄝ], wade_giles: %w[ㄍㄨㄜ ㄑ ㄝ]} }

  def convert(text, **options) = TaiwanPhonetics.convert(text, **options)

  describe "the passport table of the Bureau of Consular Affairs" do
    let(:rows) { PassportTable.rows.select { |row| TaiwanPhonetics.valid?(row.zhuyin) } }

    def passport(text, system)
      spelled = convert(text, to: system, tones: :none)
      spelled = spelled.delete("'").tr("üê", "ue") if system == :wade_giles
      spelled.tr("üê", "ue").upcase
    end

    it "covers 408 syllables of the inventory" do
      expect(rows.length).to(eq(408))
    end

    %i[tongyong mps2 wade_giles pinyin].each do |system|
      it "agrees on every #{system} spelling, in passport form" do
        failures = rows.reject do |row|
          row.public_send(system).split(" 或 ").include?(passport(row.zhuyin, system))
        end

        expect(failures).to(be_empty)
      end
    end
  end

  describe "round trips over the voice index" do
    %i[tongyong mps2 wade_giles].each do |system|
      it "converts every supported #{system} syllable there and back in each tone notation" do
        supported = entries.reject { |entry| unsupported[system].include?(entry.toneless) }
        failures = %i[marks numbers].product(supported).filter_map do |tones, entry|
          next if tones == :marks && system == :wade_giles
          next if system == :wade_giles && %w[ㄌㄛ ㄌㄨㄛ].include?(entry.toneless)

          spelled = convert(entry.zhuyin, to: system, tones: tones)
          back = convert(spelled, from: system, to: :zhuyin, unmarked: :notation)
          [system, tones, entry.zhuyin, spelled, back] unless back == entry.zhuyin
        end

        expect(failures).to(be_empty)
      end

      it "converts every supported #{system} syllable there and back without tones" do
        supported = entries.map(&:toneless).uniq - unsupported[system]
        supported -= %w[ㄌㄛ ㄌㄨㄛ] if system == :wade_giles
        failures = supported.reject do |letters|
          spelled = convert(letters, to: system, tones: :none)
          convert(spelled, from: system, to: :zhuyin) == letters
        end

        expect(failures).to(be_empty)
      end
    end
  end

  describe "spellings" do
    it "spells 臺北捷運 in each system" do
      reading = "ㄊㄞˊ ㄅㄟˇ ㄐㄧㄝˊ ㄩㄣˋ"

      expect(convert(reading, to: :pinyin)).to(eq("tái běi jié yùn"))
      expect(convert(reading, to: :tongyong)).to(eq("tái běi jié yùn"))
      expect(convert(reading, to: :mps2)).to(eq("tái běi jié yùn"))
      expect(convert(reading, to: :wade_giles)).to(eq("t'ai2 pei3 chieh2 yün4"))
    end

    it "spells the syllables where the systems part ways" do
      reading = "ㄓ ㄑㄧ ㄒㄩㄝˊ ㄌㄩˋ ㄗˋ ㄘˊ ㄙ ㄈㄥ ㄓㄨㄥ ㄖㄣˊ ㄍㄨㄟˋ ㄌㄧㄡˊ ㄉㄨㄛ"

      expect(convert(reading, to: :tongyong, tones: :none)).to(
        eq("jhih ci syue lyu zih cih sih fong jhong ren guei liou duo")
      )
      expect(convert(reading, to: :mps2, tones: :none)).to(
        eq("jr chi shiue liu tz tsz sz feng jung ren guei liou duo")
      )
      expect(convert(reading, to: :wade_giles, tones: :none)).to(
        eq("chih ch'i hsüeh lü tzu tz'u ssu fêng chung jên kuei liu to")
      )
    end

    it "writes each system's own tone notation" do
      reading = "ㄇㄚ ㄇㄚˊ ㄇㄚˇ ㄇㄚˋ ˙ㄇㄚ"

      expect(convert(reading, to: :tongyong)).to(eq("ma má mǎ mà ma˚"))
      expect(convert(reading, to: :mps2)).to(eq("mā má mǎ mà ma"))
      expect(convert(reading, to: :wade_giles)).to(eq("ma1 ma2 ma3 ma4 ma5"))
      expect(convert(reading, to: :tongyong, tones: :numbers)).to(eq("ma1 ma2 ma3 ma4 ma5"))
    end

    it "marks the vowelless MPS II syllables on their last letter" do
      expect(convert("ㄓ ㄗˋ", to: :mps2)).to(eq("jr̄ tz̀"))
    end

    it "refuses tone marks for Wade–Giles" do
      expect { convert("ㄇㄚ", to: :wade_giles, tones: :marks) }.to(raise_error(TaiwanPhonetics::Error, /numbers/))
    end

    it "refuses syllables a system has no spelling for" do
      expect { convert("ㄍㄨㄜˊ", to: :tongyong) }.to(raise_error(TaiwanPhonetics::Error, /no spelling/))
      expect { convert("ㄝˊ", to: :wade_giles) }.to(raise_error(TaiwanPhonetics::Error, /no spelling/))
      expect { convert("ㄉㄧㄢˇㄦ", to: :mps2) }.to(raise_error(TaiwanPhonetics::Error, /erhua/))
    end
  end

  describe "input" do
    it "needs the system named, because Latin spellings overlap" do
      expect(convert("chih1", from: :wade_giles, to: :zhuyin)).to(eq("ㄓ"))
      expect(convert("jhih", from: :tongyong, to: :zhuyin)).to(eq("ㄓ"))
      expect(convert("jr̄", from: :mps2, to: :zhuyin)).to(eq("ㄓ"))
      expect { convert("ㄇㄚ", to: :zhuyin, from: :pinyin) }.to(
        raise_error(TaiwanPhonetics::Error, "\"ㄇㄚ\" is not Hanyu Pinyin")
      )
    end

    it "reads the Tongyong neutral ring and the unmarked first tone" do
      expect(convert("ma ma˚", from: :tongyong, to: :zhuyin)).to(eq("ㄇㄚ ˙ㄇㄚ"))
      expect(convert("duan˚ liang", to: :mps2, from: :tongyong)).to(eq("duan liāng"))
    end

    it "refuses letters and erhua that Tongyong does not write" do
      expect { convert("miŋ", to: :pinyin, from: :tongyong) }.to(
        raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:malformed)) }
      )
      expect { convert("kenr3", to: :zhuyin, from: :tongyong) }.to(
        raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:malformed)) }
      )
    end

    it "keeps Wade–Giles hyphens as written" do
      expect(convert("T'ai2-pei3", from: :wade_giles, to: :pinyin)).to(eq("tái-běi"))
    end

    it "reads an unnumbered Wade–Giles syllable as the first tone" do
      expect(convert("Shuo2-shan", to: :pinyin, from: :wade_giles)).to(eq("shuó-shān"))
      expect(convert("hsiaoerh2", from: :wade_giles, to: :zhuyin)).to(eq("ㄒㄧㄠ ㄦˊ"))
    end

    it "reads everyday spellings that drop apostrophes and tones as other syllables" do
      expect(convert("Taipei", from: :wade_giles, to: :zhuyin)).to(eq("ㄉㄞ ㄅㄟ"))
    end

    it "reads Wade–Giles typed without ê and ü wherever that stays unambiguous" do
      expect(convert("ts'ai4 ying1 wen2", from: :wade_giles, to: :pinyin)).to(eq("cài yīng wén"))
      expect(convert("hsueh2 sheng1 chen1 feng1 erh4", from: :wade_giles, to: :zhuyin)).to(
        eq("ㄒㄩㄝˊ ㄕㄥ ㄓㄣ ㄈㄥ ㄦˋ")
      )
    end

    it "reads the breve of tzŭ and ssŭ and the older ko, k'o, ho and yi" do
      expect(convert("tzŭ3 ssŭ4", from: :wade_giles, to: :zhuyin)).to(eq("ㄗˇ ㄙˋ"))
      expect(convert("ko1 k'o3 ho2 yi1", from: :wade_giles, to: :zhuyin)).to(eq("ㄍㄜ ㄎㄜˇ ㄏㄜˊ ㄧ"))
    end

    it "keeps the standard reading where dropping ü meets another spelling" do
      expect(convert("chu4 lu4 yu3", from: :wade_giles, to: :zhuyin)).to(eq("ㄓㄨˋ ㄌㄨˋ ㄧㄡˇ"))
      expect(convert("chü4 lü4 yü3", from: :wade_giles, to: :zhuyin)).to(eq("ㄐㄩˋ ㄌㄩˋ ㄩˇ"))
    end

    it "refuses a Wade–Giles spelling that stands for two syllables" do
      expect { convert("lo4", from: :wade_giles, to: :zhuyin) }.to(raise_error(TaiwanPhonetics::Error, /ambiguous/))
    end

    it "accepts system names as Strings, in English or in Chinese" do
      {
        "pinyin" => "tái",
        "wade_giles" => "t'ai2",
        "注音" => "ㄊㄞˊ",
        "漢語拼音" => "tái",
        "拼音" => "tái",
        "通用拼音" => "tái",
        "威妥瑪" => "t'ai2",
        "威妥瑪拼音" => "t'ai2",
        "注音二式" => "tái",
        "國語注音符號第二式" => "tái"
      }.each do |name, expected|
        expect(convert("ㄊㄞˊ", to: name)).to(eq(expected))
      end

      expect(convert("ma1", to: Class.new(String).new("pinyin"))).to(eq("mā"))
    end

    it "refuses an unknown system" do
      expect { convert("ㄊㄞˊ", to: :yale) }.to(raise_error(TaiwanPhonetics::Error, /unknown system/))
    end
  end
end
