# frozen_string_literal: true

RSpec.describe TaiwanPhonetics::Sandhi do
  def surface(*phrases) = TaiwanPhonetics.sandhi(phrases).map { |token| token.surface.tone }

  def flat(text, reading) = surface([[text, reading]])

  describe "third tone" do
    it "turns a run of third tones in one group into second tones except the last" do
      expect(flat("你好", "ㄋㄧˇ ㄏㄠˇ")).to(eq([2, 3]))
      expect(flat("展覽館", "ㄓㄢˇ ㄌㄢˇ ㄍㄨㄢˇ")).to(eq([2, 2, 3]))
      expect(flat("很好", "ㄏㄣˇ ㄏㄠˇ")).to(eq([2, 3]))
      expect(flat("我很好", "ㄨㄛˇ ㄏㄣˇ ㄏㄠˇ")).to(eq([2, 2, 3]))
    end

    it "leaves a lone third tone unchanged" do
      expect(flat("馬", "ㄇㄚˇ")).to(eq([3]))
      expect(flat("好人", "ㄏㄠˇ ㄖㄣˊ")).to(eq([3, 2]))
    end

    it "keeps a word-final third tone before a word whose first syllable has already changed" do
      expect(surface([%w[我 ㄨㄛˇ], %w[很好 ㄏㄣˇ\ ㄏㄠˇ]])).to(eq([3, 2, 3]))
      expect(surface([%w[小 ㄒㄧㄠˇ], %w[老虎 ㄌㄠˇ\ ㄏㄨˇ]])).to(eq([3, 2, 3]))
    end

    it "changes a word-final third tone before a third tone that surfaces as third" do
      expect(surface([%w[展覽 ㄓㄢˇ\ ㄌㄢˇ], %w[館 ㄍㄨㄢˇ]])).to(eq([2, 2, 3]))
      expect(surface([%w[老虎 ㄌㄠˇ\ ㄏㄨˇ], %w[膽 ㄉㄢˇ]])).to(eq([2, 2, 3]))
    end

    it "works across words from right to left" do
      expect(surface([%w[我 ㄨㄛˇ], %w[買 ㄇㄞˇ], %w[好酒 ㄏㄠˇ\ ㄐㄧㄡˇ]])).to(eq([2, 3, 2, 3]))
      expect(surface([%w[我 ㄨㄛˇ], %w[想 ㄒㄧㄤˇ], %w[買 ㄇㄞˇ]])).to(eq([3, 2, 3]))
      expect(surface([%w[我 ㄨㄛˇ], %w[想買 ㄒㄧㄤˇ\ ㄇㄞˇ]])).to(eq([3, 2, 3]))
      expect(surface([%w[我想 ㄨㄛˇ\ ㄒㄧㄤˇ], %w[買 ㄇㄞˇ]])).to(eq([2, 2, 3]))
    end

    it "is broken by a neutral tone and by any other tone" do
      expect(flat("姐姐好", "ㄐㄧㄝˇ ˙ㄐㄧㄝ ㄏㄠˇ")).to(eq([3, 5, 3]))
      expect(flat("買書好", "ㄇㄞˇ ㄕㄨ ㄏㄠˇ")).to(eq([3, 1, 3]))
    end

    it "does not cross a pause" do
      expect(surface([%w[好 ㄏㄠˇ]], [%w[我 ㄨㄛˇ]])).to(eq([3, 3]))
      expect(surface([%w[好 ㄏㄠˇ]], [%w[我走 ㄨㄛˇ\ ㄗㄡˇ]])).to(eq([3, 2, 3]))
      expect(flat("好我走", "ㄏㄠˇ ㄨㄛˇ ㄗㄡˇ")).to(eq([2, 2, 3]))
      expect(surface([%w[你 ni3]], [%w[好 hao3]], [%w[你 ni3], %w[好 hao3]])).to(eq([3, 3, 2, 3]))
    end

    it "reaches back across words beyond the third syllable" do
      expect(surface([%w[去 qu4], %w[去 qu4], %w[去 qu4], %w[我 wo3], %w[好 hao3]])).to(eq([4, 4, 4, 2, 3]))
    end
  end

  describe "一 and 不" do
    it "reads 一 as tone 2 before a fourth tone and tone 4 otherwise" do
      expect(flat("一半", "ㄧ ㄅㄢˋ")).to(eq([2, 4]))
      expect(flat("一天", "ㄧ ㄊㄧㄢ")).to(eq([4, 1]))
      expect(flat("一年", "ㄧ ㄋㄧㄢˊ")).to(eq([4, 2]))
      expect(flat("一起", "ㄧ ㄑㄧˇ")).to(eq([4, 3]))
      expect(flat("一模一樣", "ㄧ ㄇㄨˊ ㄧ ㄧㄤˋ")).to(eq([4, 2, 2, 4]))
    end

    it "keeps 一 as tone 1 when it stands alone at the end" do
      expect(flat("一", "ㄧ")).to(eq([1]))
      expect(flat("第一", "ㄉㄧˋ ㄧ")).to(eq([4, 1]))
    end

    it "keeps 一 as tone 1 when it counts, orders or dates rather than quantifies" do
      expect(flat("第一次", "ㄉㄧˋ ㄧ ㄘˋ")).to(eq([4, 1, 4]))
      expect(flat("十一點", "ㄕˊ ㄧ ㄉㄧㄢˇ")).to(eq([2, 1, 3]))
      expect(flat("一九九五", "ㄧ ㄐㄧㄡˇ ㄐㄧㄡˇ ㄨˇ")).to(eq([1, 2, 2, 3]))
      expect(flat("一百一十", "ㄧ ㄅㄞˇ ㄧ ㄕˊ")).to(eq([4, 3, 1, 2]))
      expect(flat("一月一日", "ㄧ ㄩㄝˋ ㄧ ㄖˋ")).to(eq([1, 4, 1, 4]))
      expect(flat("五月一號", "ㄨˇ ㄩㄝˋ ㄧ ㄏㄠˋ")).to(eq([3, 4, 1, 4]))
      expect(flat("一個", "ㄧ ㄍㄜˋ")).to(eq([2, 4]))
      expect(flat("月一去", "yue4 yi1 qu4")[1]).to(eq(2))
    end

    it "shifts 一 and 不 by the underlying tone when the next syllable is neutral" do
      expect(flat("一個", "ㄧ ˙ㄍㄜ")).to(eq([2, 5]))
      expect(flat("一下", "ㄧˊ ˙ㄒㄧㄚ")).to(eq([2, 5]))
      expect(flat("一些", "ㄧˋ ˙ㄒㄧㄝ")).to(eq([4, 5]))
      expect(flat("不了", "ㄅㄨˋ ˙ㄌㄜ")).to(eq([4, 5]))
      expect(flat("一個九", "yi1 ge5 jiu3").first).to(eq(2))
    end

    it "keeps 一 as tone 1 at the end of a longer word inside a sentence" do
      words = [%w[這是 ㄓㄜˋ\ ㄕˋ], %w[唯一 ㄨㄟˊ\ ㄧ], %w[的 ˙ㄉㄜ], %w[辦法 ㄅㄢˋ\ ㄈㄚˇ]]

      expect(surface(words)[3]).to(eq(1))
      expect(flat("這是唯一的辦法", "ㄓㄜˋ ㄕˋ ㄨㄟˊ ㄧ ˙ㄉㄜ ㄅㄢˋ ㄈㄚˇ")[3]).to(eq(4))
      expect(surface([%w[唯一 ㄨㄟˊ\ ㄧ], %w[的 ˙ㄉㄜ]])).to(eq([2, 1, 5]))
      expect(surface([%w[有 ㄧㄡˇ], %w[一 ㄧ], %w[本 ㄅㄣˇ]])).to(eq([3, 4, 3]))
    end

    it "stops every sandhi at a pause" do
      expect(surface([%w[不 ㄅㄨˋ]], [%w[對 ㄉㄨㄟˋ]])).to(eq([4, 4]))
      expect(surface([%w[第一 ㄉㄧˋ\ ㄧ]], [%w[是 ㄕˋ]])).to(eq([4, 1, 4]))
    end

    it "reads 不 as tone 2 before a fourth tone and tone 4 otherwise" do
      expect(flat("不是", "ㄅㄨˋ ㄕˋ")).to(eq([2, 4]))
      expect(flat("不對", "ㄅㄨˋ ㄉㄨㄟˋ")).to(eq([2, 4]))
      expect(flat("不好", "ㄅㄨˋ ㄏㄠˇ")).to(eq([4, 3]))
      expect(flat("不能", "ㄅㄨˋ ㄋㄥˊ")).to(eq([4, 2]))
      expect(flat("不要", "ㄅㄨˋ ㄧㄠˋ")).to(eq([2, 4]))
      expect(flat("不好", "bu2 hao3")).to(eq([4, 3]))
      expect(surface([%w[兒 er5], %w[不去 bu4\ qu4]])).to(eq([5, 2, 4]))
    end

    it "keeps the 一 rule ahead of the third-tone rule for a 一 written in the third tone" do
      expect(surface([%w[一 yi3], %w[好 hao3]])).to(eq([4, 3]))
    end

    it "leaves a 一 or 不 written neutral in the neutral tone" do
      expect(flat("對不起", "ㄉㄨㄟˋ ˙ㄅㄨ ㄑㄧˇ")).to(eq([4, 5, 3]))
      expect(flat("看一看", "ㄎㄢˋ ˙ㄧ ㄎㄢˋ")).to(eq([4, 5, 4]))
    end

    it "shifts a 一 written with a full tone between reduplicated verbs" do
      expect(surface([%w[看 ㄎㄢˋ], %w[一 ㄧ], %w[看 ㄎㄢˋ]])).to(eq([4, 2, 4]))
    end

    it "applies 一 sandhi before an erhua syllable and before third-tone sandhi" do
      expect(flat("一點點", "ㄧ ㄉㄧㄢˇ ㄉㄧㄢˇ")).to(eq([4, 2, 3]))
      expect(flat("一點兒", "ㄧ ㄉㄧㄢˇㄦ")).to(eq([4, 3]))
    end
  end

  describe "tokens" do
    it "carries the text, the underlying syllable and the surface syllable" do
      first, second = TaiwanPhonetics.sandhi([[["你好", "nǐ hǎo"]]])

      expect(first.text).to(eq("你"))
      expect(first.underlying.to_zhuyin).to(eq("ㄋㄧˇ"))
      expect(first.surface.to_zhuyin).to(eq("ㄋㄧˊ"))
      expect(first.surface.to_pinyin).to(eq("ní"))
      expect(first.changed?).to(be(true))
      expect(second.changed?).to(be(false))
    end

    it "joins 兒 to the erhua syllable it spells" do
      tokens = TaiwanPhonetics.sandhi([[["一點兒", "yì diǎnr"]]])

      expect(tokens.map(&:text)).to(eq(%w[一 點兒]))
      expect(tokens.map { |token| token.surface.to_pinyin }).to(eq(%w[yì diǎnr]))
    end

    it "returns nothing for no phrases" do
      expect(TaiwanPhonetics.sandhi([])).to(eq([]))
    end

    it "keeps one character per syllable for an erhua reading written without 兒" do
      expect(TaiwanPhonetics.sandhi([[["哪好", "nar3 hao3"]]]).map(&:text)).to(eq(%w[哪 好]))
    end

    it "accepts Array subclasses for phrases and words" do
      phrases = Class.new(Array).new([[["你好", "ni3 hao3"]]])

      expect(TaiwanPhonetics.sandhi(phrases).map { |token| token.surface.tone }).to(eq([2, 3]))
      expect(surface([Class.new(Array).new(["好", "hao3"])])).to(eq([3]))
    end
  end

  describe "malformed input" do
    it "rejects a reading whose syllables do not match the characters" do
      expect { TaiwanPhonetics.sandhi([[%w[你好 ㄋㄧˇ]]]) }.to(
        raise_error(TaiwanPhonetics::Error, /more characters/)
      )
      expect { TaiwanPhonetics.sandhi([[["你", "ㄋㄧˇ ㄏㄠˇ"]]]) }.to(
        raise_error(TaiwanPhonetics::Error, /more syllables/)
      )
    end

    it "rejects anything but phrases of [text, reading] pairs" do
      ["你好", [["你好"]], [[["你", "ㄋㄧˇ", "x"]]], [[["你", nil]]], [%w[你 ㄋㄧˇ]]].each do |input|
        expect { TaiwanPhonetics.sandhi(input) }.to(raise_error(TaiwanPhonetics::Error))
      end

      [[nil], ["好"]].each do |input|
        expect { TaiwanPhonetics.sandhi(input) }.to(
          raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:sandhi_shape)) }
        )
      end
    end

    it "refuses a toneless reading" do
      expect { TaiwanPhonetics.sandhi([[["一", "yi"]]]) }.to(
        raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:toneless_sandhi)) }
      )
    end
  end
end
