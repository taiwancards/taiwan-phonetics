# frozen_string_literal: true

module TaiwanPhonetics
  class Error < StandardError
    KINDS = %i[
      not_a_string
      invalid_encoding
      han_character
      unknown_system
      invalid_option
      foreign_bopomofo
      tone_digits_after_zhuyin
      mixed_tone_notation
      missing_tone_digit
      ambiguous
      no_spelling
      not_in_inventory
      wrong_script
      toneless_sandhi
      sandhi_shape
      malformed
    ]
      .freeze

    attr_reader :kind

    def initialize(message, kind:)
      raise ArgumentError, "unknown error kind #{kind.inspect}" unless KINDS.include?(kind)

      super(message)
      @kind = kind
    end
  end
end
