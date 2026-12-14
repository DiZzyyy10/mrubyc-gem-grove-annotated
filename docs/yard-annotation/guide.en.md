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

One comment covers every name on the line. If the names need different types or different `@note`
text, write one `attr_reader` per name.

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

## 6. `@note` puts Japanese text on the block

SmT shows the text of the **first** `@note` above a method in front of the block name.

```ruby
# Reads temperature and humidity, and checks the CRC.
# @note センサーの値を読み取る
# @return [Boolean]
def read
```

This gives the block `センサーの値を読み取る: [sht30].read`.

- Only the first `@note` is used. Later ones are ignored.
- It is optional. Without it, the block shows only its normal name.
- `@note` alone does not make a block. The method still needs `@return` (except `initialize`).
- On an `attr_accessor`, the "get" and "set" blocks show the same text.

How to write it:

- Put it directly above the method, just before the `@param` / `@return` lines, with no blank line
  before the `def`.
- Write short Japanese, about 15 characters or fewer, that a student new to programming understands.
- Action or reading: a verb in dictionary form (`センサーの値を読み取る`, `画面を消す`).
- Method or attribute that gives a value: a noun, with the unit if the code makes it clear
  (`温度（℃）`, `気圧（hPa）`). Never guess the unit; leave it out if you are not sure.
- `initialize`: `センサーを準備する`, or the fitting word (`画面を準備する`, `LEDを準備する`).
- `attr_accessor`: a noun that suits both blocks (`倍率`).
- Always write `センサー`, not `センサ`, and use the same words for the same thing in every class.
- Do not use `[ ]` or `%`, and do not end with a colon or `。` (SmT adds `: ` itself).
- Do not repeat the sensor's model name. The block already shows it.
- Do not add `@note` to helpers or private methods.

## Full example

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

Blocks this class gives: `[hx711] = HX711.new`, the value block `[hx711].scale`, the command block
`[hx711].scale = (…)`, the command block `[hx711].tare`, and the value block `[hx711].read`.
`read_raw` gets none. Each block shows its `@note` text in front, for example
`重さ（g）: [hx711].read`.

## Checklist

- [ ] Every public method students should use has `@return`.
- [ ] Actions use `[void]`; success checks use `[Boolean]`.
- [ ] Every parameter has `@param name [Type]`, with one type.
- [ ] Attributes have `@return` directly above them.
- [ ] Helpers have `@api private`.
- [ ] Every block has a short Japanese `@note` as its first `@note` (optional); helpers have none.
- [ ] No code was changed (except splitting `attr_*` lines), and `ruby -c` passes.
