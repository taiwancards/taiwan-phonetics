# frozen_string_literal: true

require "fileutils"
require "json"
module SharedData
  Inventory = TaiwanPhonetics.const_get(:Inventory)
  Pinyin = TaiwanPhonetics.const_get(:Pinyin)
  Scheme = TaiwanPhonetics.const_get(:Scheme)
  Systems = TaiwanPhonetics.const_get(:Systems)

  ROOT = File.expand_path("../..", __dir__)
  SYSTEMS = %i[zhuyin pinyin tongyong wade_giles mps2].freeze

  CANONICAL_TARGETS = [
    [:pinyin, {}], [:pinyin, {tones: :numbers}], [:tongyong, {}], [:wade_giles, {}], [:mps2, {}]
  ].freeze

  PINYIN_VARIANTS = [
    ["nǐ hǎo", {}], ["ni3 hao3", {}], ["ma1 ma2 ma3 ma4 ma5 ma0", {}], ["ni³ hao³", {}],
    ["haǒ", {}], ["gùi", {}], ["hăo", {}], ["nǐ", {}], ["lǜ", {}],
    ["ni hao", {}], ["nihao", {}], ["Taibei", {}], ["ma", {unmarked: :notation}], ["xièxie", {}],
    ["xièxie", {unmarked: :toneless}], ["lǜchá", {}], ["lv4 cha2", {}], ["lu:4 cha2", {}],
    ["lyu3 nyu3 lyue4 nyue4", {}], ["lyuan2", {}], ["lue4 nue4", {}], ["NǏ HǍO", {}], ["LǙ", {}],
    ["ｎｉ３ ｈａｏ３", {}], ["hɑo3 ɡuo2", {}], ["ẑi1 ĉi1 ŝi4 zhoŋ1", {}], ["ế", {}], ["e^2", {}],
    ["liou2 guei4 duen1", {}], ["nǐhǎoma", {}], ["nihaoma", {}], ["Dà'ān", {}], ["Dà’ān", {}],
    ["Dàʼān", {}], ["Dà`ān", {}], ["Dà‘ān", {}], ["yī-èr", {}], ["Mǎkè·Tǔwēn", {}], ["Dàān", {}],
    ["Xīnān", {}], ["yìdiǎnr", {}], ["dianr3", {}], ["dian3r", {}], ["dianr", {}], ["dìèr", {}],
    ["lèsè", {}], ["xīngqí", {}], ["hàn", {}], ["zi4", {}], ["q5", {}], ["huārén", {}],
    ["Méngtènèigēluó", {}], ["hánguó", {}], ["yái", {}], ["liouxue", {}], ["gueilin", {}],
    ["xuěr", {}], ["báixuěr", {}], ["nǚ'ér", {}], ["shier", {}], ["yaner", {}], ["yan'er", {}], ["tia", {}]
  ].freeze

  ZHUYIN_VARIANTS = [
    "ㄋㄧˇ ㄏㄠˇ", "ㄋㄧˇㄏㄠˇ", "ㄊㄞˊㄅㄟˇㄐㄧㄝˊㄩㄣˋ", "ㄒㄧㄝˋ˙ㄒㄧㄝ", "ㄊㄚ˙ㄇㄣ", "ㄧㄝˋㄕˋ",
    "ㄓㄣㄓㄨㄋㄞˇㄔㄚˊ", "ㄒㄧㄢ", "ㄒㄧ ㄢ", "ㄐㄧㄝˊ　ㄩㄣˋ", "ㄐㄧㄝˊ　ㄩㄣˋ ㄓㄢˋ", "ㄇㄚˉ",
    "˙ㄇㄚ", "ㄇㄚ˙", "ㄊㄞ´ ㄅㄟ^ ㄉㄚ` ㄉㄚ｀", "·ㄇㄚ", "・ㄇㄚ", "•ㄇㄚ", "‧ㄇㄚ", "ㄏㄠˇ.",
    "ㄋ一ˇ", "ㄋ丨ˇ", "ㄋ︱ˇ", "ㄓㄭ ㄙㄭˋ", "ㄉㄧㄢˇㄦ", "ㄉㄧㄢㄦˇ", "ㄋㄩˇㄦˊ", "ㄋㄩˇㄦ",
    "ㄘㄨㄚ", "ㄅㄧㄢ", "ㄚㄦ"
  ].freeze

  REJECTIONS = [
    ["nǐ hao3", nil, :zhuyin, {}], ["ni3 hao", nil, :zhuyin, {}], ["ma6", nil, :zhuyin, {}],
    ["m̀a", nil, :zhuyin, {}], ["luu4", nil, :zhuyin, {}], ["buo1", nil, :zhuyin, {}],
    ["fong1", nil, :zhuyin, {}], ["qqq", nil, :zhuyin, {}], ["xyz", nil, :zhuyin, {}],
    ["MRT xyz", nil, :zhuyin, {}], ["臺北", nil, :pinyin, {}], ["一", nil, :pinyin, {}],
    ["ㄋㄧ3", nil, :pinyin, {}], ["ㄅㄭ", nil, :pinyin, {}], ["ㆠㄚ", nil, :pinyin, {}],
    ["ㄪ", nil, :pinyin, {}], ["ㄐㄚ", nil, :pinyin, {}], ["ㄚㄅ", nil, :pinyin, {}],
    ["ㄅˊㄚ", nil, :pinyin, {}], ["˙ㄇㄚˊ", nil, :pinyin, {}], ["ㄇㄚˊˋ", nil, :pinyin, {}],
    ["ㄑˊ", nil, :pinyin, {}], ["ㄇㄚ", nil, :pinyin, {tones: :superscript}],
    ["ma1", nil, :zhuyin, {tones: :numbers}], ["ma", nil, :zhuyin, {unmarked: :first}],
    ["ㄇㄚ", nil, :wade_giles, {tones: :marks}], ["ㄍㄨㄜˊ", nil, :tongyong, {}],
    ["ㄝˊ", nil, :wade_giles, {}], ["ㄉㄧㄢˇㄦ", nil, :mps2, {}], ["lo4", :wade_giles, :zhuyin, {}],
    ["ㄊㄞˊ", nil, :yale, {}], ["ㄊㄞˊ", :pinyin, :zhuyin, {}], ["tai2", :zhuyin, :pinyin, {}],
    ["", nil, :zhuyin, {tones: :bogus}], ["", nil, :pinyin, {unmarked: :bogus}], ["", nil, :bogus, {}],
    ["", :bogus, :pinyin, {}], ["，", nil, :wade_giles, {tones: :marks}], ["", nil, :zhuyin, {tones: :numbers}],
    ["  ", nil, :tongyong, {tones: :superscript}], [nil, nil, :pinyin, {}], [42, nil, :zhuyin, {}],
    [nil, nil, :bogus, {}], ["ㄐㄚ˙", nil, :pinyin, {}], ["#{"ㄒㄧㄢ" * 30}ㄐㄚ", nil, :pinyin, {}],
    ["3ma", nil, :zhuyin, {}], ["mǎ˚", :tongyong, :zhuyin, {}], ["tia1", nil, :zhuyin, {}], ["bia1", nil, :zhuyin, {}],
    ["shier4", nil, :zhuyin, {}], ["tia1", nil, :zhuyin, {unmarked: :notation}], ["anhao3", nil, :zhuyin, {}]
  ].freeze

  ARGUMENTS = [
    ["syllable", 42, {}], ["syllable", nil, {}], ["syllable", "ma", {unmarked: :bogus}], ["syllable", 42, {from: :bogus}],
    ["syllables", nil, {}], ["syllables", "", {from: :bogus}], ["syllables", "", {unmarked: :bogus}],
    ["valid?", 42, {}], ["valid?", nil, {}], ["valid?", "ㄇㄚ", {}], ["valid?", "jhih", {from: :bogus}],
    ["valid?", "tia1", {}], ["syllable", "tia1", {}],
    ["sandhi", [[["你", nil]]], {}], ["sandhi", [[["你", 42]]], {}], ["sandhi", "你好", {}], ["sandhi", [["你好"]], {}],
    ["sandhi", ["你好"], {}]
  ].freeze

  TEXTS = [
    ["Nǐ hǎo, Táiwān!", nil, :zhuyin], ["ㄧㄝˋㄕˋ，ㄓㄣㄓㄨㄋㄞˇㄔㄚˊ！", nil, :pinyin],
    ["jie2  yun4\nzhan4", nil, :zhuyin], ["Táiběi 101", nil, :zhuyin],
    ["ㄅㄧㄢˋ ㄌㄧˋ shāngdiàn", nil, :pinyin], ["ㄧㄝˋshì", nil, :zhuyin], ["", nil, :pinyin],
    ["  ", nil, :pinyin], ["(ㄐㄧㄝˊ ㄩㄣˋ)", nil, :pinyin], ["「ㄧㄝˋ ㄕˋ」", nil, :pinyin]
  ].freeze

  SYSTEM_CASES = [
    ["ㄊㄞˊ ㄅㄟˇ ㄐㄧㄝˊ ㄩㄣˋ", nil, %i[pinyin tongyong wade_giles mps2], {}],
    ["ㄓ ㄑㄧ ㄒㄩㄝˊ ㄌㄩˋ ㄗˋ ㄘˊ ㄙ ㄈㄥ ㄓㄨㄥ ㄖㄣˊ ㄍㄨㄟˋ ㄌㄧㄡˊ ㄉㄨㄛ", nil, %i[tongyong wade_giles mps2], {tones: :none}],
    ["ㄇㄚ ㄇㄚˊ ㄇㄚˇ ㄇㄚˋ ˙ㄇㄚ", nil, %i[pinyin tongyong wade_giles mps2], {}],
    ["ㄇㄚ ㄇㄚˊ ㄇㄚˇ ㄇㄚˋ ˙ㄇㄚ", nil, %i[pinyin tongyong wade_giles mps2], {tones: :numbers}],
    ["ㄓ ㄗˋ", nil, %i[mps2], {}], ["chih1", :wade_giles, %i[zhuyin], {}], ["jhih", :tongyong, %i[zhuyin], {}],
    ["jr̄", :mps2, %i[zhuyin], {}], ["ma ma˚", :tongyong, %i[zhuyin], {}], ["T'ai2-pei3", :wade_giles, %i[pinyin], {}],
    ["Taipei", :wade_giles, %i[zhuyin], {}], ["Taoyuan", :wade_giles, %i[zhuyin], {}],
    ["hsiaoerh2", :wade_giles, %i[zhuyin], {}],
    ["yeh4 shih4", :wade_giles, %i[tongyong], {}], ["T'ai2-chung shih4", :wade_giles, %i[zhuyin], {}],
    ["ts'ai4 ying1 wen2", :wade_giles, %i[pinyin], {}], ["hsueh2 sheng1 chen1 feng1 erh4", :wade_giles, %i[zhuyin], {}],
    ["tzŭ3 ssŭ4", :wade_giles, %i[zhuyin], {}], ["ko1 k'o3 ho2 yi1", :wade_giles, %i[zhuyin], {}],
    ["chu4 lu4 yu3", :wade_giles, %i[zhuyin], {}], ["chü4 lü4 yü3", :wade_giles, %i[zhuyin], {}],
    ["ㄊㄞˊ", nil, ["注音", "漢語拼音", "拼音", "通用拼音", "威妥瑪", "威妥瑪拼音", "注音二式", "國語注音符號第二式"], {}],
    ["ㄗㄠˇ ㄢ", nil, %i[pinyin], {tones: :none}], ["zǎo ān", nil, %i[zhuyin], {tones: :none}],
    ["ㄌㄜˋ ㄙㄜˋ", nil, %i[pinyin tongyong wade_giles mps2], {}],
    ["ㄓㄣ ㄓㄨ ㄋㄞˇ ㄔㄚˊ", nil, %i[pinyin tongyong wade_giles mps2], {}]
  ].freeze

  SANDHI = [
    [[%w[你好 ㄋㄧˇ\ ㄏㄠˇ]]], [[%w[展覽館 ㄓㄢˇ\ ㄌㄢˇ\ ㄍㄨㄢˇ]]], [[%w[我很好 ㄨㄛˇ\ ㄏㄣˇ\ ㄏㄠˇ]]],
    [[%w[我 ㄨㄛˇ], %w[很好 ㄏㄣˇ\ ㄏㄠˇ]]], [[%w[小 ㄒㄧㄠˇ], %w[老虎 ㄌㄠˇ\ ㄏㄨˇ]]],
    [[%w[展覽 ㄓㄢˇ\ ㄌㄢˇ], %w[館 ㄍㄨㄢˇ]]], [[%w[我 ㄨㄛˇ], %w[買 ㄇㄞˇ], %w[好酒 ㄏㄠˇ\ ㄐㄧㄡˇ]]],
    [[%w[我 ㄨㄛˇ], %w[想 ㄒㄧㄤˇ], %w[買 ㄇㄞˇ]]], [[%w[我想 ㄨㄛˇ\ ㄒㄧㄤˇ], %w[買 ㄇㄞˇ]]],
    [[%w[姐姐好 ㄐㄧㄝˇ\ ˙ㄐㄧㄝ\ ㄏㄠˇ]]], [[%w[好 ㄏㄠˇ]], [%w[我走 ㄨㄛˇ\ ㄗㄡˇ]]],
    [[%w[一半 ㄧ\ ㄅㄢˋ]]], [[%w[一天 ㄧ\ ㄊㄧㄢ]]], [[%w[一年 ㄧ\ ㄋㄧㄢˊ]]], [[%w[一起 ㄧ\ ㄑㄧˇ]]],
    [[%w[一模一樣 ㄧ\ ㄇㄨˊ\ ㄧ\ ㄧㄤˋ]]], [[%w[第一 ㄉㄧˋ\ ㄧ]]], [[%w[第一次 ㄉㄧˋ\ ㄧ\ ㄘˋ]]],
    [[%w[十一點 ㄕˊ\ ㄧ\ ㄉㄧㄢˇ]]], [[%w[一九九五 ㄧ\ ㄐㄧㄡˇ\ ㄐㄧㄡˇ\ ㄨˇ]]],
    [[%w[一月一日 ㄧ\ ㄩㄝˋ\ ㄧ\ ㄖˋ]]], [[%w[五月一號 ㄨˇ\ ㄩㄝˋ\ ㄧ\ ㄏㄠˋ]]], [[%w[一個 ㄧ\ ˙ㄍㄜ]]],
    [[%w[一下 ㄧˊ\ ˙ㄒㄧㄚ]]], [[%w[一些 ㄧˋ\ ˙ㄒㄧㄝ]]], [[%w[不了 ㄅㄨˋ\ ˙ㄌㄜ]]],
    [[%w[唯一 ㄨㄟˊ\ ㄧ], %w[的 ˙ㄉㄜ]]], [[%w[有 ㄧㄡˇ], %w[一 ㄧ], %w[本 ㄅㄣˇ]]],
    [[%w[不 ㄅㄨˋ]], [%w[對 ㄉㄨㄟˋ]]], [[%w[不是 ㄅㄨˋ\ ㄕˋ]]], [[%w[不好 ㄅㄨˋ\ ㄏㄠˇ]]],
    [[%w[對不起 ㄉㄨㄟˋ\ ˙ㄅㄨ\ ㄑㄧˇ]]], [[%w[看 ㄎㄢˋ], %w[一 ㄧ], %w[看 ㄎㄢˋ]]],
    [[%w[一點兒 ㄧ\ ㄉㄧㄢˇㄦ]]], [[%w[便利商店 ㄅㄧㄢˋ\ ㄌㄧˋ\ ㄕㄤ\ ㄉㄧㄢˋ]]],
    [[%w[夜市 ye\ shi]]], [[%w[你好 ㄋㄧˇ]]]
  ].freeze

  FILES = {
    "data/syllables.json" => -> { syllables },
    "data/cases/canonical.json" => -> { canonical },
    "data/cases/pinyin_input.json" => -> { conversions(PINYIN_VARIANTS.map { |text, options| [text, nil, :zhuyin, options] }) },
    "data/cases/zhuyin_input.json" => -> { conversions(ZHUYIN_VARIANTS.map { |text| [text, nil, :pinyin, {}] }) },
    "data/cases/rejections.json" => -> { conversions(REJECTIONS) },
    "data/cases/text.json" => -> { conversions(TEXTS.map { |text, from, to| [text, from, to, {}] }) },
    "data/cases/systems.json" => -> { conversions(SYSTEM_CASES.flat_map { |text, from, targets, options| targets.map { |to| [text, from, to, options] } }) },
    "data/cases/sandhi.json" => -> { sandhi },
    "data/cases/arguments.json" => -> { arguments }
  }.freeze

  module_function

  def files = FILES.keys.to_h { |path| [path, file(path)] }

  def file(path)
    value = FILES.fetch(path).call
    path.end_with?("syllables.json") ? "#{JSON.pretty_generate(value)}\n" : lines(value)
  end

  def lines(cases) = "[\n#{cases.map { |entry| "  #{JSON.generate(entry)}" }.join(",\n")}\n]\n"

  def write
    files.each do |path, content|
      full = File.join(ROOT, path)
      FileUtils.mkdir_p(File.dirname(full))
      File.write(full, content)
    end
  end

  def syllables
    schemes = Systems::SCHEMES
    {
      "systems" => {
        "zhuyin" => {"tone_marks" => {"1" => "", "2" => "ˊ", "3" => "ˇ", "4" => "ˋ"}, "neutral_prefix" => "˙", "erhua_suffix" => "ㄦ"},
        "pinyin" => notation([1, 2, 3, 4], 5, nil, "r"),
        "tongyong" => notation([2, 3, 4], 1, "˚", nil),
        "wade_giles" => notation([], 1, nil, nil),
        "mps2" => notation([1, 2, 3, 4], 5, nil, nil)
      },
      "syllables" => Inventory::SYLLABLES.map { |letters| syllable_entry(letters, schemes) },
      "pinyin_variants" => Pinyin.aliases.transform_values { |parts| Inventory::LETTERS[parts] }.sort.to_h
    }
  end

  def notation(marked, unmarked, suffix, erhua)
    {
      "marked_tones" => marked,
      "mark_characters" => marked.to_h { |tone| [tone.to_s, Scheme::MARK_CHARACTERS[tone]] },
      "neutral_suffix" => suffix,
      "unmarked_tone" => unmarked,
      "erhua_suffix" => erhua
    }
  end

  def syllable_entry(letters, schemes)
    syllable = TaiwanPhonetics.syllable(letters, unmarked: :toneless)
    entry = {
      "zhuyin" => letters, "initial" => syllable.initial, "medial" => syllable.medial, "final" => syllable.final,
      "neutral_only" => Inventory::NEUTRAL_ONLY.include?(letters),
      "erhua" => !Inventory::WITHOUT_ERHUA.include?(letters)
    }
    schemes.each do |name, scheme|
      spelling = scheme.spellings[[syllable.initial, syllable.medial, syllable.final]]
      entry[name.to_s] = spelling
      next if spelling.nil? || name == :wade_giles

      entry["#{name}_mark_index"] = scheme.mark_index(spelling)
    end
    entry
  end

  def canonical
    VoiceIndex.entries.flat_map do |index_entry|
      CANONICAL_TARGETS.map { |to, options| conversion(index_entry.zhuyin, nil, to, options) }
    end
  end

  def conversions(list) = list.map { |text, from, to, options| conversion(text, from, to, options) }

  def conversion(text, from, to, options)
    result = {"input" => text, "from" => from&.to_s, "to" => to.to_s, "options" => options.transform_keys(&:to_s).transform_values(&:to_s)}
    outcome { TaiwanPhonetics.convert(text, to: to, from: from, **options) }.then { |value| result.merge(value) }
  end

  def sandhi
    SANDHI.map do |phrases|
      result = {"phrases" => phrases}
      outcome do
        tokens = TaiwanPhonetics.sandhi(phrases)
        {"text" => tokens.map(&:text), "underlying" => tokens.map { |token| token.underlying.tone }, "surface" => tokens.map { |token| token.surface.tone }}
      end.then { |value| result.merge(value) }
    end
  end

  def arguments
    ARGUMENTS.map do |function, input, options|
      result = {"function" => function, "input" => input, "options" => options.transform_keys(&:to_s).transform_values(&:to_s)}
      outcome { TaiwanPhonetics.public_send(function, input, **options).then { |value| value.respond_to?(:to_zhuyin) ? value.to_zhuyin : value } }
        .then { |value| result.merge(value) }
    end
  end

  def outcome
    {"expected" => yield}
  rescue TaiwanPhonetics::Error => error
    {"error" => error.kind.to_s}
  end
end
