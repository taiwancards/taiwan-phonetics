# frozen_string_literal: true

RSpec.describe SharedData do
  described_class.files.each do |path, content|
    it "keeps #{path} in step with the implementation" do
      expect(File.read(File.join(described_class::ROOT, path))).to(eq(content))
    end
  end

  it "lists every syllable of the inventory with its spelling in each system" do
    data = JSON.parse(File.read(File.join(described_class::ROOT, "data/syllables.json")))

    expect(data["syllables"].length).to(eq(418))
    expect(data["syllables"].first.keys).to(include("zhuyin", "pinyin", "tongyong", "wade_giles", "mps2"))
  end
end
