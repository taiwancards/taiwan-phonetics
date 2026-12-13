# frozen_string_literal: true

RSpec.describe TaiwanPhonetics::Error do
  def kind_of_error
    yield
    nil
  rescue described_class => error
    error.kind
  end

  it "carries one of sixteen kinds" do
    expect(described_class::KINDS.length).to(eq(16))
    expect { described_class.new("x", kind: :other) }.to(raise_error(ArgumentError))
  end

  it "has the same kinds as the JavaScript edition, and both READMEs list them" do
    root = SharedData::ROOT
    declared = File.read(File.join(root, "js/index.d.ts"))[/type ErrorKind =(.*?);/m, 1].scan(/"(\w+)"/).flatten
    ruby_readme = File.read(File.join(root, "README.md"))
    js_readme = File.read(File.join(root, "js/README.md"))

    expect(declared).to(eq(described_class::KINDS.map(&:to_s)))
    expect(described_class::KINDS.reject { |kind| ruby_readme.include?("| `#{kind.inspect}`") }).to(be_empty)
    expect(described_class::KINDS.reject { |kind| js_readme.include?("| `\"#{kind}\"`") }).to(be_empty)
  end

  it "names the kind at the raise site" do
    expect(kind_of_error { TaiwanPhonetics.to_pinyin("臺北") }).to(eq(:han_character))
    expect(kind_of_error { TaiwanPhonetics.to_pinyin("ㄐㄚ") }).to(eq(:not_in_inventory))
    expect(kind_of_error { TaiwanPhonetics.to_zhuyin("nǐ hao3") }).to(eq(:mixed_tone_notation))
    expect(kind_of_error { TaiwanPhonetics.convert("lo4", from: :wade_giles, to: :zhuyin) }).to(eq(:ambiguous))
  end

  it "validates options before reading the text" do
    expect(kind_of_error { TaiwanPhonetics.convert("", to: :zhuyin, tones: :bogus) }).to(eq(:invalid_option))
    expect(kind_of_error { TaiwanPhonetics.convert("", to: :pinyin, unmarked: :bogus) }).to(eq(:invalid_option))
    expect(kind_of_error { TaiwanPhonetics.convert("，", to: :wade_giles, tones: :marks) }).to(eq(:invalid_option))
    expect(kind_of_error { TaiwanPhonetics.convert("", to: :bogus) }).to(eq(:unknown_system))
    expect(kind_of_error { TaiwanPhonetics.convert(nil, to: :bogus) }).to(eq(:unknown_system))
    expect(kind_of_error { TaiwanPhonetics.syllables("", from: :bogus) }).to(eq(:unknown_system))
    expect(kind_of_error { TaiwanPhonetics.valid?("jhih", from: :bogus) }).to(eq(:unknown_system))
    expect(kind_of_error { TaiwanPhonetics.syllable(nil, from: :bogus) }).to(eq(:unknown_system))
    expect(kind_of_error { TaiwanPhonetics.syllable(nil, unmarked: :bogus) }).to(eq(:invalid_option))
    expect(kind_of_error { TaiwanPhonetics.convert("k'ung1", to: :zhuyin, tones: :numbers) }).to(eq(:invalid_option))
  end

  it "calls every non-string argument not_a_string" do
    expect(kind_of_error { TaiwanPhonetics.convert(nil, to: :pinyin) }).to(eq(:not_a_string))
    expect(kind_of_error { TaiwanPhonetics.syllable(42) }).to(eq(:not_a_string))
    expect(kind_of_error { TaiwanPhonetics.syllables(nil) }).to(eq(:not_a_string))
    expect(kind_of_error { TaiwanPhonetics.sandhi([[["你", nil]]]) }).to(eq(:not_a_string))
    expect(TaiwanPhonetics.valid?(42)).to(be(false))
  end
end
