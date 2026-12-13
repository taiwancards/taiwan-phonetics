# frozen_string_literal: true

RSpec.describe "Pinyin input" do
  def zhuyin(text, **options) = TaiwanPhonetics.convert(text, to: :zhuyin, **options)

  describe "canonical forms" do
    it "converts toned syllables" do
      expect(zhuyin("nǐ")).to(eq("ㄋㄧˇ"))
      expect(zhuyin("bù")).to(eq("ㄅㄨˋ"))
      expect(zhuyin("huānyíng")).to(eq("ㄏㄨㄢ ㄧㄥˊ"))
    end

    it "reads an unmarked syllable as neutral when the text carries tone marks" do
      expect(zhuyin("xièxie")).to(eq("ㄒㄧㄝˋ ˙ㄒㄧㄝ"))
    end

    it "writes ü as u after j, q and x" do
      expect(zhuyin("xuéxiào")).to(eq("ㄒㄩㄝˊ ㄒㄧㄠˋ"))
      expect(zhuyin("qù")).to(eq("ㄑㄩˋ"))
      expect(zhuyin("jiǒng")).to(eq("ㄐㄩㄥˇ"))
    end

    it "converts the syllabic zhi, chi, shi, ri, zi, ci and si" do
      expect(zhuyin("zhīdào")).to(eq("ㄓ ㄉㄠˋ"))
      expect(zhuyin("rì zì cí sì chī shì")).to(eq("ㄖˋ ㄗˋ ㄘˊ ㄙˋ ㄔ ㄕˋ"))
    end

    it "expands the contracted iu, ui and un" do
      expect(zhuyin("liù guì lún")).to(eq("ㄌㄧㄡˋ ㄍㄨㄟˋ ㄌㄨㄣˊ"))
    end

    it "converts the y and w spellings of syllables without initial" do
      expect(zhuyin("yī wǔ yú yuè yuán yún yǒng wēng yái yō")).to(
        eq("ㄧ ㄨˇ ㄩˊ ㄩㄝˋ ㄩㄢˊ ㄩㄣˊ ㄩㄥˇ ㄨㄥ ㄧㄞˊ ㄧㄛ")
      )
    end

    it "converts bo, po, mo, fo, lo, ê and er" do
      expect(zhuyin("bō pó mò fó")).to(eq("ㄅㄛ ㄆㄛˊ ㄇㄛˋ ㄈㄛˊ"))
      expect(zhuyin("lo ế èr")).to(eq("˙ㄌㄛ ㄝˊ ㄦˋ"))
    end

    it "reads Taiwan readings as written" do
      expect(zhuyin("lèsè")).to(eq("ㄌㄜˋ ㄙㄜˋ"))
      expect(zhuyin("xīngqí")).to(eq("ㄒㄧㄥ ㄑㄧˊ"))
      expect(zhuyin("hàn")).to(eq("ㄏㄢˋ"))
    end

    it "reads the bare q of the voice index only as a word of its own" do
      expect(zhuyin("q5")).to(eq("˙ㄑ"))
      expect { zhuyin("qqq") }.to(raise_error(TaiwanPhonetics::Error))
    end

    it "backtracks when a greedy match would strand the rest" do
      expect(zhuyin("hánguó")).to(eq("ㄏㄢˊ ㄍㄨㄛˊ"))
      expect(zhuyin("diànguō")).to(eq("ㄉㄧㄢˋ ㄍㄨㄛ"))
      expect(zhuyin("yīnguǒ")).to(eq("ㄧㄣ ㄍㄨㄛˇ"))
    end

    it "prefers the division that does not strand a bare vowel syllable" do
      expect(zhuyin("Méngtènèigēluó")).to(eq("ㄇㄥˊ ㄊㄜˋ ㄋㄟˋ ㄍㄜ ㄌㄨㄛˊ"))
      expect(zhuyin("huārén")).to(eq("ㄏㄨㄚ ㄖㄣˊ"))
      expect(zhuyin("liouxue")).to(eq("ㄌㄧㄡ ㄒㄩㄝ"))
      expect(zhuyin("gueilin")).to(eq("ㄍㄨㄟ ㄌㄧㄣ"))
      expect(zhuyin("muchenyue")).to(eq("ㄇㄨ ㄔㄣ ㄩㄝ"))
    end

    it "prefers fewer syllables when a bare vowel syllable cannot be avoided" do
      expect(zhuyin("yuana")).to(eq("ㄩㄢ ㄚ"))
      expect(zhuyin("tia")).to(eq("ㄊㄧ ㄚ"))
    end

    it "reads a word the same way alone and inside a longer word" do
      expect(zhuyin("xuěr")).to(eq("ㄒㄩㄝˇㄦ"))
      expect(zhuyin("báixuěr")).to(eq("ㄅㄞˊ ㄒㄩㄝˇㄦ"))
      expect(zhuyin("nǚ'ér")).to(eq("ㄋㄩˇ ㄦˊ"))
      expect(TaiwanPhonetics.convert("Taoyuan", from: :wade_giles, to: :zhuyin)).to(eq("ㄉㄠ ㄩㄢ"))
    end

    it "never puts two tone marks into one syllable when dividing" do
      expect(zhuyin("dìèr")).to(eq("ㄉㄧˋ ㄦˋ"))
    end
  end

  describe "tones" do
    it "reads digits 1 to 5 after the syllable, and 0 as neutral" do
      expect(zhuyin("ma1 ma2 ma3 ma4 ma5 ma0")).to(eq("ㄇㄚ ㄇㄚˊ ㄇㄚˇ ㄇㄚˋ ˙ㄇㄚ ˙ㄇㄚ"))
    end

    it "reads superscript digits" do
      expect(zhuyin("ni³ hao³")).to(eq("ㄋㄧˇ ㄏㄠˇ"))
    end

    it "divides at each digit" do
      expect(zhuyin("ni3hao3")).to(eq("ㄋㄧˇ ㄏㄠˇ"))
      expect(zhuyin("xi1an1")).to(eq("ㄒㄧ ㄢ"))
    end

    it "accepts a tone mark on the wrong vowel of the syllable" do
      expect(zhuyin("haǒ")).to(eq("ㄏㄠˇ"))
      expect(zhuyin("gùi")).to(eq("ㄍㄨㄟˋ"))
    end

    it "reads a breve as the caron it stands for" do
      expect(zhuyin("hăo")).to(eq("ㄏㄠˇ"))
    end

    it "treats precomposed and combining marks alike" do
      expect(zhuyin("nǐ")).to(eq("ㄋㄧˇ"))
      expect(zhuyin("lǜ")).to(eq("ㄌㄩˋ"))
    end

    it "leaves every syllable toneless when the text carries no tone at all" do
      expect(TaiwanPhonetics.syllables("ni hao").map(&:tone)).to(eq([nil, nil]))
      expect(zhuyin("ni hao")).to(eq("ㄋㄧ ㄏㄠ"))
      expect(TaiwanPhonetics.convert("Taibei", to: :pinyin)).to(eq("tai bei"))
    end

    it "reads unmarked syllables by the notation when asked" do
      expect(zhuyin("ma", unmarked: :notation)).to(eq("˙ㄇㄚ"))
      expect(TaiwanPhonetics.syllables("xièxie", unmarked: :toneless).map(&:tone)).to(eq([4, nil]))
    end

    it "refuses tone marks mixed with digits" do
      expect { zhuyin("nǐ hao3") }.to(raise_error(TaiwanPhonetics::Error, /mixed/))
    end

    it "refuses a syllable without a digit once any syllable has one" do
      expect { zhuyin("ni3 hao") }.to(raise_error(TaiwanPhonetics::Error, /tone digit/))
      expect { zhuyin("nihao3") }.to(
        raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:missing_tone_digit)) }
      )
    end

    it "refuses letters before one digit that form no syllable, as it refuses any unknown syllable" do
      %w[tia1 bia1 buo1 shier4 fong1].each do |text|
        expect { zhuyin(text) }.to(
          raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:malformed)) }
        )
        expect { TaiwanPhonetics.convert(text, to: :wade_giles) }.to(
          raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:malformed)) }
        )
      end

      expect(TaiwanPhonetics.valid?("tia1")).to(be(false))
      expect(zhuyin("shi2er4")).to(eq("ㄕˊ ㄦˋ"))
    end

    it "divides at a, o or e that starts the word, where no apostrophe is missing" do
      expect { zhuyin("anhao3") }.to(
        raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:missing_tone_digit)) }
      )
    end

    it "divides digitless letters by the notation when asked" do
      expect(zhuyin("tia1", unmarked: :notation)).to(eq("˙ㄊㄧ ㄚ"))
    end

    it "refuses a digit before the syllable" do
      expect { zhuyin("3ma") }.to(
        raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:malformed)) }
      )
    end

    it "refuses a digit outside 0 to 5" do
      expect { zhuyin("ma6") }.to(raise_error(TaiwanPhonetics::Error))
    end

    it "refuses a tone mark on a consonant" do
      expect { zhuyin("m̀a") }.to(raise_error(TaiwanPhonetics::Error, /stray/))
      expect { zhuyin("\u0300ma") }.to(raise_error(TaiwanPhonetics::Error, /stray/))
    end
  end

  describe "ü" do
    it "accepts ü, v and u:" do
      expect(zhuyin("lǜchá")).to(eq("ㄌㄩˋ ㄔㄚˊ"))
      expect(zhuyin("lv4 cha2")).to(eq("ㄌㄩˋ ㄔㄚˊ"))
      expect(zhuyin("lu:4 cha2")).to(eq("ㄌㄩˋ ㄔㄚˊ"))
      expect(zhuyin("lv4lv4")).to(eq("ㄌㄩˋ ㄌㄩˋ"))
    end

    it "accepts the passport spellings lyu, nyu, lyue and nyue" do
      expect(zhuyin("lyu3 nyu3 lyue4 nyue4")).to(eq("ㄌㄩˇ ㄋㄩˇ ㄌㄩㄝˋ ㄋㄩㄝˋ"))
    end

    it "accepts lue and nue for lüe and nüe" do
      expect(zhuyin("lue4 nue4")).to(eq("ㄌㄩㄝˋ ㄋㄩㄝˋ"))
    end

    it "refuses uu, which no convention uses for ü" do
      expect { zhuyin("luu4") }.to(raise_error(TaiwanPhonetics::Error))
    end
  end

  describe "letters" do
    it "ignores case" do
      expect(zhuyin("NǏ HǍO")).to(eq("ㄋㄧˇ ㄏㄠˇ"))
      expect(zhuyin("LǙ")).to(eq("ㄌㄩˇ"))
    end

    it "reads full-width letters and digits" do
      expect(zhuyin("ｎｉ３ ｈａｏ３")).to(eq("ㄋㄧˇ ㄏㄠˇ"))
    end

    it "reads the script letters ɑ and ɡ" do
      expect(zhuyin("hɑo3 ɡuo2")).to(eq("ㄏㄠˇ ㄍㄨㄛˊ"))
      expect(zhuyin("ɡɑɡɑ")).to(eq("ㄍㄚ ㄍㄚ"))
    end

    it "reads the shorthands ẑ ĉ ŝ and ŋ" do
      expect(zhuyin("ẑi1 ĉi1 ŝi4 zhoŋ1")).to(eq("ㄓ ㄔ ㄕˋ ㄓㄨㄥ"))
    end

    it "reads ê and e^" do
      expect(zhuyin("ế")).to(eq("ㄝˊ"))
      expect(zhuyin("e^2")).to(eq("ㄝˊ"))
    end

    it "reads the uncontracted finals iou, uei and uen" do
      expect(zhuyin("liou2 guei4 duen1")).to(eq("ㄌㄧㄡˊ ㄍㄨㄟˋ ㄉㄨㄣ"))
      expect(TaiwanPhonetics.convert("sèiou", to: :pinyin)).to(eq("sèi ou"))
    end

    it "refuses the Tongyong neutral ring in Hanyu Pinyin" do
      expect { zhuyin("yi˚") }.to(
        raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:malformed)) }
      )
    end
  end

  describe "separators" do
    it "divides words written without any separator" do
      expect(zhuyin("nǐhǎoma")).to(eq("ㄋㄧˇ ㄏㄠˇ ˙ㄇㄚ"))
      expect(zhuyin("nihaoma")).to(eq("ㄋㄧ ㄏㄠ ㄇㄚ"))
    end

    it "takes every apostrophe character people type as a syllable boundary" do
      ["Dà'ān", "Dà’ān", "Dàʼān", "Dà`ān", "Dà‘ān"].each do |text|
        expect(zhuyin(text)).to(eq("ㄉㄚˋ ㄢ"))
      end

      expect { TaiwanPhonetics.convert("p'i1", to: :tongyong) }.to(
        raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:malformed)) }
      )
    end

    it "keeps hyphens and middle dots as written" do
      expect(zhuyin("yī-èr")).to(eq("ㄧ-ㄦˋ"))
      expect(zhuyin("Mǎkè·Tǔwēn")).to(eq("ㄇㄚˇ ㄎㄜˋ·ㄊㄨˇ ㄨㄣ"))
    end

    it "resolves a missing apostrophe by the letters" do
      expect(zhuyin("Dàān")).to(eq("ㄉㄚˋ ㄢ"))
      expect(zhuyin("Xīnān")).to(eq("ㄒㄧ ㄋㄢ"))
    end

    it "starts a syllable with a, o or e only after an apostrophe, as the orthography rules" do
      expect(zhuyin("yaner")).to(eq("ㄧㄚ ㄋㄜㄦ"))
      expect(zhuyin("yan'er")).to(eq("ㄧㄢ ㄦ"))
    end
  end

  describe "erhua" do
    it "reads r attached to the syllable in every tone notation" do
      expect(zhuyin("yìdiǎnr")).to(eq("ㄧˋ ㄉㄧㄢˇㄦ"))
      expect(zhuyin("dianr3")).to(eq("ㄉㄧㄢˇㄦ"))
      expect(zhuyin("dian3r")).to(eq("ㄉㄧㄢˇㄦ"))
      expect(zhuyin("dianr")).to(eq("ㄉㄧㄢㄦ"))
    end

    it "joins r after a tone digit to the syllable just before it" do
      expect(zhuyin("yi4dian3r")).to(eq("ㄧˋ ㄉㄧㄢˇㄦ"))
    end

    it "refuses an r that is not erhua" do
      ["dian3r4", "dianr'r"].each do |text|
        expect { zhuyin(text) }.to(
          raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:malformed)) }
        )
      end

      expect { TaiwanPhonetics.convert("r", to: :mps2) }.to(
        raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:malformed)) }
      )
    end
  end

  describe "not a spelling variant" do
    it "refuses respellings of other pronunciations" do
      ["buo1", "fong1"].each do |text|
        expect { zhuyin(text) }.to(raise_error(TaiwanPhonetics::Error))
      end
    end

    it "reads a Taiwan-accented spelling as the syllable it spells" do
      expect(zhuyin("zi4")).to(eq("ㄗˋ"))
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

    it "divides 20,000 syllables written without separators inside a thread" do
      expect(in_thread { zhuyin("zhēnzhūnǎichá" * 5000) }).to(
        eq((["ㄓㄣ ㄓㄨ ㄋㄞˇ ㄔㄚˊ"] * 5000).join(" "))
      )
      expect(in_thread { TaiwanPhonetics.syllables("taibei" * 10_000).length }).to(eq(20_000))
    end

    it "refuses long input it cannot divide with its own error" do
      text = "#{"zhēnzhūnǎichá" * 5000}x"

      expect(in_thread { TaiwanPhonetics.valid?(text) }).to(be(false))
      expect { in_thread { zhuyin(text) } }.to(
        raise_error(TaiwanPhonetics::Error) { |error| expect(error.kind).to(eq(:malformed)) }
      )
    end
  end
end
