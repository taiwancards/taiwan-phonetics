# frozen_string_literal: true

module TaiwanPhonetics
  class Scheme
    TONE_MARKS = {"\u0304" => 1, "\u0301" => 2, "\u030C" => 3, "\u0300" => 4}.freeze
    MARK_CHARACTERS = TONE_MARKS.invert.freeze
    MODIFIERS = {"\u0308" => {"u" => "ü"}, "\u0302" => {"e" => "ê"}}.freeze
    DIGITS = {
      "0" => 5,
      "1" => 1,
      "2" => 2,
      "3" => 3,
      "4" => 4,
      "5" => 5,
      "⁰" => 5,
      "¹" => 1,
      "²" => 2,
      "³" => 3,
      "⁴" => 4,
      "⁵" => 5
    }.freeze
    APOSTROPHES = "'’ʼ`‘"
    VOWEL_START = /\A[aeêo]/
    TONE_OPTIONS = %i[marks numbers none].freeze
    DIACRITICS = [0x302, 0x308].pack("U*").freeze

    attr_reader :label, :spellings

    def initialize(label:, spellings:, marked:, unmarked:, placement:, **options)
      @label = label
      @spellings = spellings
      @marked = marked
      @unmarked = unmarked
      @placement = placement
      @suffix = options[:neutral_suffix]
      @erhua = options.fetch(:erhua, false)
      @apostrophe_letter = options.fetch(:apostrophe_letter, false)
      @markable = options.fetch(:markable, /[aeêiouü]/)
      @replacements = options.fetch(:replacements, {})
      @numbered_unmarked = options.fetch(:numbered_unmarked, nil)
      @plain = options.fetch(:plain, false)
      @default_tones = marked.empty? ? :numbers : :marks
      @tokens, @ambiguous = index(options.fetch(:aliases, {}))
      @longest = @tokens.keys.map(&:length).max
      freeze
    end

    def spell(syllable, tones)
      tones ||= @default_tones
      unless TONE_OPTIONS.include?(tones)
        raise Error.new("tones: must be one of #{TONE_OPTIONS.inspect}, got #{tones.inspect}", kind: :invalid_option)
      end

      spelling = @spellings[Inventory.parts(syllable)] or
        raise(Error.new("#{Inventory.letters(syllable)} has no spelling in #{@label}", kind: :no_spelling))
      if syllable.erhua?
        raise Error.new("#{@label} has no erhua spelling", kind: :no_spelling) unless @erhua

        spelling = "#{spelling}r"
      end

      tone = syllable.tone
      return spelling if tones == :none || tone.nil?
      return "#{spelling}#{tone}" if tones == :numbers
      raise Error.new("#{@label} writes tones as numbers, not marks", kind: :invalid_option) if @marked.empty?
      return "#{spelling}#{@suffix}" if tone == 5 && @suffix
      return spelling unless @marked.include?(tone)

      mark(spelling, tone)
    end

    def mark_index(spelling) = @placement.call(spelling)

    def mark(spelling, tone)
      index = mark_index(spelling)
      "#{spelling[0..index]}#{MARK_CHARACTERS.fetch(tone)}#{spelling[(index + 1)..]}".unicode_normalize(:nfc)
    end

    def mode(words)
      marks = words.any? { |word| marks?(word) }
      numbers = words.any? { |word| word.match?(/[0-9⁰¹²³⁴⁵]/) }
      raise Error.new("tone marks and tone digits mixed in one text", kind: :mixed_tone_notation) if marks && numbers

      if numbers
        :numbers
      elsif marks
        :marks
      else
        :plain
      end
    end

    def syllables(word, mode, unmarked)
      groups(read(normalize(word), word)).each_with_object([]) do |(letters, ending), found|
        if letters.map(&:first).join == "r" && @erhua && ending.nil? && found.last && !found.last.erhua?
          found[-1] = found.last.with(erhua: true)
          next
        end

        found.concat(group(letters, ending, mode, unmarked, word))
      end
    end

    private

    def marks?(word)
      text = normalize(word)
      text.match?(/[#{TONE_MARKS.keys.join}]/o) || (!@suffix.nil? && text.include?(@suffix))
    end

    def index(aliases)
      tokens = {}
      ambiguous = {}
      @spellings.each do |parts, spelling|
        add(tokens, ambiguous, spelling, [parts, false, false])
        next unless @erhua && !Inventory::WITHOUT_ERHUA.include?(Inventory::LETTERS[parts])

        add(tokens, ambiguous, "#{spelling}r", [parts, true, true])
      end

      aliases.each { |spelling, parts| tokens[spelling] ||= [parts, false, true].freeze }
      plain(tokens, ambiguous) if @plain
      [tokens.freeze, ambiguous.freeze]
    end

    def plain(tokens, ambiguous)
      @spellings
        .each_with_object(Hash.new { |hash, key| hash[key] = [] }) { |(parts, spelling), found|
          bare = spelling.unicode_normalize(:nfd).delete(DIACRITICS).unicode_normalize(:nfc)
          found[bare] << parts unless bare == spelling
        }
        .each do |bare, readings|
          next if tokens.key?(bare) || ambiguous.key?(bare)

          entries = readings.uniq.map { |parts| [parts, false, true].freeze }
          entries.one? ? tokens[bare] = entries.first : ambiguous[bare] = entries.freeze
        end
    end

    def add(tokens, ambiguous, spelling, entry)
      if tokens.key?(spelling) && tokens[spelling] != entry
        ambiguous[spelling] = [*ambiguous.fetch(spelling, [tokens[spelling]]), entry].freeze
      else
        tokens[spelling] = entry.freeze
      end
    end

    def normalize(word)
      text = word.unicode_normalize(:nfd).downcase.gsub(/[ɑɡ]/, "ɑ" => "a", "ɡ" => "g")
      @replacements.reduce(text) { |result, (from, to)| result.gsub(from, to) }
    end

    def read(text, word)
      text.each_char.with_object([]) do |char, items|
        last = items.last
        if char.match?(/[a-z]/) || (@apostrophe_letter && APOSTROPHES.include?(char))
          items << [:letter, @apostrophe_letter && APOSTROPHES.include?(char) ? "'" : char, nil]
        elsif APOSTROPHES.include?(char)
          items << [:split]
        elsif (tone = TONE_MARKS[char])
          unless last&.first == :letter && last[1].match?(@markable) && last[2].nil?
            raise Error.new("stray tone mark in #{word.inspect}", kind: :malformed)
          end

          last[2] = tone
        elsif (modified = MODIFIERS.dig(char, last&.[](1).to_s)) && last.first == :letter
          last[1] = modified
        elsif (tone = DIGITS[char])
          items << [:ending, tone]
        elsif char == @suffix
          items << [:ending, 5]
        else
          raise(
            Error.new(
              "unexpected #{char.unicode_normalize(:nfc).inspect} in #{@label} #{word.inspect}",
              kind: :malformed
            )
          )
        end
      end
    end

    def groups(items)
      groups = [[[], nil]]
      items.each do |item|
        case item.first
        when :letter
          groups.last.first << [item[1], item[2]]
        when :split
          groups << [[], nil]
        when :ending
          raise Error.new("a tone digit or mark without a syllable", kind: :malformed) if groups.last.first.empty?

          groups.last[1] = item[1]
          groups << [[], nil]
        end
      end

      groups.reject { |letters, _| letters.empty? }
    end

    def group(letters, ending, mode, unmarked, word)
      plain = letters.map(&:first).join
      marked = letters.map { |_, tone| tone ? 1 : 0 }
      tokens = (@tokens.key?(plain) && marked.sum < 2) ? [plain] : segment(plain, marked, word, digits?(mode, unmarked))
      offset = 0
      tokens.each_with_index.map do |token, position|
        tone = letters[offset, token.length].filter_map(&:last).first
        offset += token.length
        if position == tokens.length - 1 && ending
          raise Error.new("two tones on #{token.inspect} in #{word.inspect}", kind: :malformed) if tone

          tone = ending
        end

        build(token, tone || unmarked_tone(mode, unmarked, token, word), word)
      end
    end

    def unmarked_tone(mode, unmarked, token, word)
      return nil if unmarked == :toneless
      return @unmarked if unmarked == :notation
      return @unmarked if mode == :marks
      return nil if mode == :plain
      return @numbered_unmarked if @numbered_unmarked

      raise(
        Error.new(
          "every syllable needs a tone digit in #{word.inspect}, #{token.inspect} has none",
          kind: :missing_tone_digit
        )
      )
    end

    def digits?(mode, unmarked) = mode == :numbers && unmarked.nil? && @numbered_unmarked.nil?

    def segment(plain, marked, word, digits)
      letters = plain.chars
      best = Array.new(letters.length + 1)
      best[0] = [[0, 0, 0, 0], nil]
      letters.length.times do |start|
        base = best[start] or next
        [@longest, letters.length - start].min.downto(1) do |length|
          token = letters[start, length].join
          next unless segmentable?(token) && marked[start, length].sum < 2

          orphan = start.positive? && token.match?(VOWEL_START)
          next if orphan && digits

          score = base.first.zip(cost(token, orphan)).map(&:sum)
          stop = start + length
          best[stop] = [score, start] if best[stop].nil? || (score <=> best[stop].first).negative?
        end
      end

      unless best.last
        raise Error.new("cannot divide #{plain.inspect} into #{@label} syllables in #{word.inspect}", kind: :malformed)
      end

      tokens = []
      stop = letters.length
      while stop.positive?
        start = best[stop].last
        tokens << letters[start...stop].join
        stop = start
      end

      tokens.reverse
    end

    def cost(token, orphan)
      entry = @tokens[token]
      erhua = entry&.[](1) ? 1 : 0
      variant = entry&.[](2) ? 1 : 0
      [orphan ? 1 : 0, erhua, variant, 1]
    end

    def segmentable?(token)
      entry = @tokens[token] || (@ambiguous.key?(token) && @ambiguous[token].first)
      entry && !Inventory::NEUTRAL_ONLY.include?(Inventory::LETTERS[entry.first])
    end

    def build(token, tone, word)
      if @ambiguous.key?(token)
        readings = @ambiguous[token].map { |parts, _| Inventory::LETTERS[parts] }.join(" or ")
        raise Error.new("#{token.inspect} in #{word.inspect} is ambiguous in #{@label}: #{readings}", kind: :ambiguous)
      end

      (initial, medial, final), erhua, = @tokens.fetch(token)
      Syllable.new(initial: initial, medial: medial, final: final, tone: tone, erhua: erhua)
    end
  end
end
