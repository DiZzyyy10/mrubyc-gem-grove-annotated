# Annotating a class with YARD for SmT

SmT is a block-programming editor for mruby/c boards. When a teacher pastes a Ruby class into
SmT, it reads the class's [YARD](https://yardoc.org/) comments and makes a block for each method.
This guide explains which tags to write and which block each one gives. It uses only standard
YARD, so the comments are also normal documentation.

Using an AI instead? Give it `ai-prompt.en.md` (English) or `ai-prompt.ja.md` (Japanese) together with
the class code.

## 1. `@return` decides whether a method gets a block, and its shape

| Tag | Block | Example call |
| --- | --- | --- |
| `@return [void]` | command block (a stack block) | `hx711.tare` |
| `@return [Boolean]` | true/false block (fits in `if`) | `if sensor.read` |
| `@return [Float]`, `[Integer]`, `[String]`, `[Array<Integer>]`, ... | value block (round) | `puts hx711.read` |
| no `@return` | **no block** | — |

Choose the type by how the method is **used**, not only by what its last line returns:

- An **action** whose result nobody uses (`tare`, `clear`, `print`, `reset`, setters):
  write `[void]`, even if Ruby technically returns a value.
- A method you **check** for success (`if sensor.read`): write `[Boolean]`.
- A method that **gives a value** the program uses (a temperature, a weight, a time):
  write its real type.

A value or true/false block cannot stand alone in a script. So if `tare` were tagged
`[Integer]`, a line with only `hx711.tare` could not become a block.

## 2. `@param` decides the kind of each slot

| Tag | Slot |
| --- | --- |
| `@param n [Integer]` / `[Float]` | number |
| `@param text [String]` | text |
| `@param mode [Symbol]` | symbol (`:fast`) |
| `@param date [Array<Integer>]` | list (`[26, 11, 17]`) |
| `@param i2c [I2C]` (also `GPIO`, `PWM`, `ADC`, `SPI`, `UART`) | hardware object |

Write one type per parameter. Write `@param` for `initialize` too: it sets the slots of the
`Name.new` block.

## 3. Attributes

Put `@return [Type]` directly above `attr_reader` / `attr_accessor`. For an accessor, that type
also sets the slot of the "set" block. Without the tag, the attribute gets no block.

```ruby
# @return [Float] raw units per gram
attr_accessor :scale
```

## 4. Methods students should not use

Mark helpers (register reads, CRC checks, conversions) with `@api private`. They get no block,
even with `@return`.

## 5. A Hash with fixed keys

If a method returns a Hash with fixed keys, list them. SmT then makes a block where the student
picks the key.

```ruby
# @return [Hash{:x, :y, :z => Float}] acceleration in g
def acceleration
```

## Full example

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

Blocks this class gives: `HX711.new`, the value block `scale`, the command block
`set scale to (…)`, the command block `tare`, and the value block `read`. `read_raw` gets none.

## Checklist

- [ ] Every public method students should use has `@return`.
- [ ] Actions use `[void]`; success checks use `[Boolean]`.
- [ ] Every parameter has `@param name [Type]`, with one type.
- [ ] Attributes have `@return` directly above them.
- [ ] Helpers have `@api private`.
- [ ] No code was changed, and `ruby -c` passes.
- [ ] No `# smt-type:` / `# smt-param:` lines (the old SmT hints; no longer needed).
