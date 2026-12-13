# frozen_string_literal: true

RSpec.describe "Zhuyin input" do
  def pinyin(text) = TaiwanPhonetics.to_pinyin(text)

  describe "separators" do
    it "divides syllables written without separators, longest syllable first" do
      expect(pinyin("ㄊㄞˊㄅㄟˇㄐㄧㄝˊㄩㄣˋ")).to(eq("tái běi jié yùn"))
      expect(pinyin("ㄒㄧㄝˋ˙ㄒㄧㄝ")).to(eq("xiè xie"))
      expect(pinyin("ㄊㄚ˙ㄇㄣ")).to(eq("tā men"))
      expect(pinyin("ㄧㄝˋㄕˋ")).to(eq("yè shì"))
    end

    it "reads first-tone syllables without marks inside an unspaced word" do
      expect(pinyin("ㄓㄣㄓㄨㄋㄞˇㄔㄚˊ")).to(eq("zhēn zhū nǎi chá"))
    end

    it "resolves an unspaced ambiguity toward the longer first syllable" do
      expect(pinyin("ㄒㄧㄢ")).to(eq("xiān"))
      expect(pinyin("ㄒㄧ ㄢ")).to(eq("xī ān"))
    end

    it "keeps ideographic, full-width and mixed spaces as written" do
      expect(pinyin("ㄐㄧㄝˊ　ㄩㄣˋ")).to(eq("jié　yùn"))
      expect(pinyin("ㄐㄧㄝˊ　ㄩㄣˋ ㄓㄢˋ")).to(eq("jié　yùn zhàn"))
    end
  end

  describe "tone marks" do
    it "reads ˉ as the first tone" do
      expect(pinyin("ㄇㄚˉ")).to(eq("mā"))
    end

    it "reads the neutral dot before or after the syllable" do
      expect(pinyin("˙ㄇㄚ")).to(eq("ma"))
      expect(pinyin("ㄇㄚ˙")).to(eq("ma"))
    end

    it "reads the acute and grave accents and the caret typed for ˊ ˋ ˇ" do
      expect(pinyin("ㄊㄞ´ ㄅㄟ^ ㄉㄚ` ㄉㄚ｀")).to(eq("tái běi dà dà"))
    end

    it "reads dots typed for the neutral mark" do
      ["·ㄇㄚ", "・ㄇㄚ", "•ㄇㄚ", "‧ㄇㄚ"].each do |text|
        expect(pinyin(text)).to(eq("ma"))
      end
    end

    it "reads an unmarked syllable by the notation when asked" do
      expect(TaiwanPhonetics.convert("ㄆㄢ", to: :pinyin, unmarked: :notation)).to(eq("pān"))
    end

    it "refuses a full tone followed by a neutral dot, and a tone mark on its own" do
      expect { TaiwanPhonetics.convert("ㄔˇ˙", to: :wade_giles) }.to(
        raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:malformed)) }
      )
      expect { pinyin("ˇ") }.to(raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:malformed)) })
    end

    it "keeps a period after a syllable as punctuation" do
      expect(pinyin("ㄏㄠˇ.")).to(eq("hǎo."))
    end

    it "refuses tone digits after zhuyin" do
      expect { pinyin("ㄋㄧ3") }.to(raise_error(TaiwanPhonetics::Error, /tone digits/))
    end
  end

  describe "letters" do
    it "reads 一, 丨 and ︱ inside a syllable as ㄧ" do
      ["ㄋ一ˇ", "ㄋ丨ˇ", "ㄋ︱ˇ"].each do |text|
        expect(pinyin(text)).to(eq("nǐ"))
      end
    end

    it "keeps 一 on its own a Han character" do
      expect { pinyin("一") }.to(raise_error(TaiwanPhonetics::Error, /Han character/))
    end

    it "drops the empty-rime letter ㄭ after ㄓㄔㄕㄖㄗㄘㄙ" do
      expect(pinyin("ㄓㄭ ㄙㄭˋ")).to(eq("zhī sì"))
      expect(pinyin("ㄓㄭㄙㄭ")).to(eq("zhī sī"))
    end

    it "refuses ㄭ after any other letter" do
      expect { pinyin("ㄅㄭ") }.to(raise_error(TaiwanPhonetics::Error, /ㄭ/))
    end

    it "refuses an initial with only a tone mark" do
      expect { pinyin("ㄋˉ") }.to(
        raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:not_in_inventory)) }
      )
    end

    it "refuses Bopomofo letters made for other languages" do
      ["ㆠㄚ", "ㄪ", "ㄫㄚ"].each do |text|
        expect { pinyin(text) }.to(raise_error(TaiwanPhonetics::Error, /language other than Mandarin/))
      end
    end
  end

  describe "erhua" do
    it "reads ㄦ after the tone mark as erhua" do
      expect(pinyin("ㄉㄧㄢˇㄦ")).to(eq("diǎnr"))
    end

    it "reads a tone mark after ㄦ as the tone of ㄦ itself" do
      expect(pinyin("ㄉㄧㄢㄦˇ")).to(eq("diān ěr"))
    end

    it "reads ㄦ after a toned syllable in unspaced text as erhua" do
      expect(pinyin("ㄋㄩˇㄦˊ")).to(eq("nǚ ér"))
      expect(pinyin("ㄋㄩˇㄦ")).to(eq("nǚr"))
    end
  end

  describe "unspaced pairs and triples from the voice index" do
    let(:forms) { VoiceIndex.entries.map(&:zhuyin) }
    let(:random) { Random.new(20_261_206) }

    def explained?(written, parsed)
      boundary = written.each_cons(2).any? { |left, right| !left.match?(/[ˊˇˋ]\z/) || right == "ㄦ" }
      parsed.join == written.join && boundary
    end

    it "round-trips each sampled pair or reads it as another valid division of the same letters" do
      samples = Array.new(4000) { forms.sample(2, random: random) }
      ambiguous = samples.count do |pair|
        parsed = TaiwanPhonetics.syllables(pair.join).map(&:to_zhuyin)
        next false if parsed == pair

        expect(explained?(pair, parsed)).to(be(true))
        true
      end

      expect(ambiguous).to(eq(7))
    end

    it "round-trips each sampled triple or reads it as another valid division of the same letters" do
      samples = Array.new(4000) { forms.sample(3, random: random) }
      ambiguous = samples.count do |triple|
        parsed = TaiwanPhonetics.syllables(triple.join).map(&:to_zhuyin)
        next false if parsed == triple

        expect(explained?(triple, parsed)).to(be(true))
        true
      end

      expect(ambiguous).to(eq(9))
    end
  end

  describe "long input" do
    def in_thread
      thread = Thread.new do
        Thread.current.report_on_exception = false
        yield
      end

      thread.value
    end

    it "divides 20,000 unspaced syllables inside a thread" do
      expect(in_thread { pinyin("ㄓㄣㄓㄨㄋㄞˇㄔㄚˊ" * 5000) }).to(
        eq((["zhēn zhū nǎi chá"] * 5000).join(" "))
      )
      expect(in_thread { TaiwanPhonetics.syllables("ㄊㄞˊㄅㄟˇ" * 10_000).length }).to(eq(20_000))
    end

    it "refuses long input it cannot divide with its own error" do
      text = "#{"ㄇㄚ" * 20_000}ㄐㄚ"

      expect(in_thread { TaiwanPhonetics.valid?(text) }).to(be(false))
      expect { in_thread { pinyin(text) } }.to(
        raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:malformed)) }
      )
    end
  end
end
