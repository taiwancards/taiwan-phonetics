# frozen_string_literal: true

RSpec.describe "Text conversion" do
  it "passes ASCII punctuation and spaces through" do
    expect(TaiwanPhonetics.to_zhuyin("Nǐ hǎo, Táiwān!")).to(eq("ㄋㄧˇ ㄏㄠˇ, ㄊㄞˊ ㄨㄢ!"))
  end

  it "passes CJK punctuation through" do
    expect(TaiwanPhonetics.to_pinyin("ㄧㄝˋㄕˋ，ㄓㄣㄓㄨㄋㄞˇㄔㄚˊ！")).to(
      eq("yè shì，zhēn zhū nǎi chá！")
    )
  end

  it "keeps whitespace as written" do
    expect(TaiwanPhonetics.to_zhuyin("jie2  yun4\nzhan4")).to(eq("ㄐㄧㄝˊ  ㄩㄣˋ\nㄓㄢˋ"))
  end

  it "passes numbers through" do
    expect(TaiwanPhonetics.to_zhuyin("Táiběi 101")).to(eq("ㄊㄞˊ ㄅㄟˇ 101"))
  end

  it "converts zhuyin and pinyin mixed in one text" do
    expect(TaiwanPhonetics.to_pinyin("ㄅㄧㄢˋ ㄌㄧˋ shāngdiàn")).to(eq("biàn lì shāng diàn"))
    expect(TaiwanPhonetics.to_zhuyin("ㄧㄝˋshì")).to(eq("ㄧㄝˋ ㄕˋ"))
  end

  it "skips punctuation when listing syllables" do
    expect(TaiwanPhonetics.syllables("ㄊㄞˊㄅㄟˇ，ㄍㄠ ㄒㄩㄥˊ。").map(&:to_pinyin)).to(
      eq(%w[tái běi gāo xióng])
    )
  end

  it "returns empty and whitespace-only text unchanged" do
    expect(TaiwanPhonetics.to_pinyin("")).to(eq(""))
    expect(TaiwanPhonetics.to_pinyin("  ")).to(eq("  "))
    expect(TaiwanPhonetics.syllables("")).to(eq([]))
  end

  it "refuses nil and other non-strings" do
    [nil, 3, :ma].each do |input|
      expect { TaiwanPhonetics.to_pinyin(input) }.to(raise_error(TaiwanPhonetics::Error, /String/))
    end
  end

  it "refuses text that is not valid in its encoding" do
    ["ma\xFF".dup.force_encoding(Encoding::UTF_8), "ma\xFF".b].each do |input|
      expect { TaiwanPhonetics.to_zhuyin(input) }.to(
        raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:invalid_encoding)) }
      )
    end
  end

  it "accepts a String subclass" do
    expect(TaiwanPhonetics.convert(Class.new(String).new("ma1"), to: :pinyin)).to(eq("mā"))
  end

  it "reads text in any Unicode encoding" do
    expect(TaiwanPhonetics.to_zhuyin("Táiběi".encode(Encoding::UTF_16LE))).to(eq("ㄊㄞˊ ㄅㄟˇ"))
  end

  it "refuses Han characters" do
    expect { TaiwanPhonetics.to_pinyin("臺北") }.to(raise_error(TaiwanPhonetics::Error, /Han character/))
  end

  it "refuses Latin words that are not pinyin" do
    expect { TaiwanPhonetics.to_zhuyin("MRT xyz") }.to(
      raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:malformed)) }
    )
  end
end
