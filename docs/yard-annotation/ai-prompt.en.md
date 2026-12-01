# Prompt for adding YARD annotations with an AI (English)

Copy the "Prompt" below and paste it into an AI together with the class code.
Japanese version: `ai-prompt.ja.md` (same content). Guide for people: `guide.en.md`.

---

## Prompt

Add YARD documentation to the Ruby class(es) below. Use only standard YARD tags.

The class will be used in SmT, a block-programming editor that reads the YARD tags to decide which
blocks to show, so follow these rules exactly.

1. Do not change any code. Only add comments. Keep the file valid Ruby (`ruby -c` must pass).
2. Every public method that students should use needs a `@return` tag. A method without
   `@return` gets no block.
3. Choose the `@return` type by how callers USE the method, not only by what the last line
   happens to return:
   - The method is an action and callers don't use its result (e.g. `tare`, `clear`, `print`,
     `reset`, `write`, setters): `@return [void]`, even if Ruby technically returns a value.
   - Callers check whether it worked (e.g. `if sensor.read`): `@return [Boolean]`.
   - Otherwise write the real type of the value callers use: `[Float]`, `[Integer]`, `[String]`,
     `[Array<Integer>]`, `[Float, nil]`, ...
   - A method that returns a Hash with fixed keys: list the keys, e.g.
     `@return [Hash{:x, :y, :z => Float}]`.
4. For `attr_reader` / `attr_accessor`, put `@return [Type]` in the comment directly above it.
   If names on one line have different types, split them onto separate lines.
5. Write `@param name [Type]` for every parameter, including those of `initialize` and keyword
   parameters.
   - Numbers: `[Integer]` or `[Float]`. Text: `[String]`. Symbols: `[Symbol]`.
     Lists: `[Array<Integer>]` (or the right element type).
   - Hardware objects use their class name: `[I2C]`, `[GPIO]`, `[PWM]`, `[ADC]`, `[SPI]`,
     `[UART]`.
   - Prefer ONE type per parameter. If several are really possible, put the main one first.
6. Helper methods that students should not call (low-level register reads, CRC checks,
   conversions): add `@api private` (you may still document them).
7. Add a one-line description to each class and public method. Don't add any other tags or
   custom comment conventions (no `# smt-type:` / `# smt-param:` lines).

Example:

```ruby
# Load cell amplifier for a weight scale.
class HX711
  # @param dat_pin [Integer] data pin number
  # @param clk_pin [Integer] clock pin number
  # @param scale [Float] raw units per gram
  def initialize(dat_pin:, clk_pin:, scale: 420.5)
  end

  # @return [Float] raw units per gram
  attr_accessor :scale

  # Sets the current weight as zero.
  # @param times [Integer] number of readings to average
  # @return [void]
  def tare(times = 10)
  end

  # @param times [Integer] number of readings to average
  # @return [Float] weight in grams
  def read(times = 5)
  end

  # @api private
  # @return [Integer] one raw reading
  def read_raw
  end
end
```

Return the full annotated file(s).
