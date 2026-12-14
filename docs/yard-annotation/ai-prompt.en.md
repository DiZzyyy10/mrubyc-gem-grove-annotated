# Prompt for adding YARD annotations with an AI (English)

Copy the "Prompt" below and paste it into an AI together with the class code.
Japanese version: `ai-prompt.ja.md` (same content). Guide for people: `guide.en.md`.

---

## Prompt

Add YARD documentation to the Ruby class(es) below. Use only standard YARD tags.

The class will be used in SmT, a block-programming editor that reads the YARD tags to decide which
blocks to show, so follow these rules exactly.

1. Do not change any code. Only add comments (the only exception is splitting an `attr_*` line, see
   rule 4). Keep the file valid Ruby (`ruby -c` must pass).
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
   If names on one line need different types or different `@note` text, split them into one line per
   name. Keep the names and their order.
5. Write `@param name [Type]` for every parameter, including those of `initialize` and keyword
   parameters.
   - Numbers: `[Integer]` or `[Float]`. Text: `[String]`. Symbols: `[Symbol]`.
     Lists: `[Array<Integer>]` (or the right element type).
   - Hardware objects use their class name: `[I2C]`, `[GPIO]`, `[PWM]`, `[ADC]`, `[SPI]`,
     `[UART]`.
   - Prefer ONE type per parameter. If several are really possible, put the main one first.
6. Helper methods that students should not call (low-level register reads, CRC checks,
   conversions): add `@api private` (you may still document them).
7. Add one Japanese `@note` to `initialize` and to every public method or attribute that has
   `@return`. SmT shows the text of the first `@note` in front of the block name, e.g.
   `センサーの値を読み取る: [sht30].read`. Later `@note` tags are ignored. `@note` is optional in
   SmT, and it does not make a block without `@return` (except `initialize`).
   - Put it directly above the method, just before the `@param` / `@return` lines, with no blank line
     before the `def`. It must be the first `@note` there.
   - Short Japanese, about 15 characters or fewer, easy for a student who is new to programming.
   - Action or reading: a verb in dictionary form (`センサーの値を読み取る`, `画面を消す`).
   - Gives a value: a noun, with the unit if the code makes it clear (`温度（℃）`, `気圧（hPa）`).
     Never guess the unit; leave it out if you are not sure.
   - `initialize`: `センサーを準備する`, or the fitting word (`画面を準備する`, `LEDを準備する`).
   - `attr_accessor` makes a "get" and a "set" block with the same text: use a noun that suits both
     (`倍率`).
   - Always write `センサー`, not `センサ`. Use the same words for the same thing everywhere.
   - Do not use `[ ]` or `%`, and do not end with a colon or `。` (SmT adds `: ` itself).
   - Do not repeat the sensor's model name.
   - Do not add `@note` to helpers (rule 6) or private methods.
8. Add a one-line description to each class and public method. Use only the tags above (`@param`,
   `@return`, `@note`, `@api private`). Don't add any other tags or custom comment conventions.

Example:

```ruby
# Load cell amplifier for a weight scale.
class HX711
  # @note センサーを準備する
  # @param dat_pin [Integer] data pin number
  # @param clk_pin [Integer] clock pin number
  # @param scale [Float] raw units per gram
  def initialize(dat_pin:, clk_pin:, scale: 420.5)
  end

  # @note 倍率
  # @return [Float] raw units per gram
  attr_accessor :scale

  # Sets the current weight as zero.
  # @note 今の重さをゼロにする
  # @param times [Integer] number of readings to average
  # @return [void]
  def tare(times = 10)
  end

  # @note 重さ（g）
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
