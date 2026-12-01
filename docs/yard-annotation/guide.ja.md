# SmT のためにクラスへ YARD 注釈を付ける

SmT は mruby/c ボード向けのブロックプログラミングエディタです。先生が Ruby のクラスを SmT に
貼り付けると、SmT はクラスの [YARD](https://yardoc.org/) コメントを読み、メソッドごとにブロックを
作ります。このガイドでは、どのタグを書けばどのブロックになるかを説明します。使うのは標準の YARD
だけなので、コメントはそのまま普通のドキュメントにもなります。

AI に付けてもらう場合は、クラスのコードと一緒に `ai-prompt.ja.md`（日本語）か `ai-prompt.en.md`（英語）を
渡してください。

## 1. `@return` で、ブロックを作るかどうかと形が決まる

| タグ | ブロック | 呼び出し例 |
| --- | --- | --- |
| `@return [void]` | 命令ブロック（積み重ねるブロック） | `hx711.tare` |
| `@return [Boolean]` | 真偽ブロック（`if` に入る） | `if sensor.read` |
| `@return [Float]`, `[Integer]`, `[String]`, `[Array<Integer>]` など | 値ブロック（丸いブロック） | `puts hx711.read` |
| `@return` なし | **ブロックなし** | — |

型は、最後の行が返すものではなく、そのメソッドが**どう使われるか**で選びます。

- 結果を誰も使わない**動作**（`tare`, `clear`, `print`, `reset`, setter）: Ruby が実際には値を
  返していても `[void]`。
- うまくいったかを**確かめる**メソッド（`if sensor.read`）: `[Boolean]`。
- プログラムが使う**値を返す**メソッド（温度、重さ、時刻など）: その本当の型。

値ブロックと真偽ブロックは、スクリプトの中で単独では置けません。そのため、もし `tare` を
`[Integer]` にすると、`hx711.tare` だけの行はブロックにできません。

## 2. `@param` で、各スロットの種類が決まる

| タグ | スロット |
| --- | --- |
| `@param n [Integer]` / `[Float]` | 数値 |
| `@param text [String]` | 文字列 |
| `@param mode [Symbol]` | シンボル（`:fast`） |
| `@param date [Array<Integer>]` | リスト（`[26, 11, 17]`） |
| `@param i2c [I2C]`（`GPIO`, `PWM`, `ADC`, `SPI`, `UART` も） | ハードウェアのオブジェクト |

型は 1 つにしてください。`initialize` にも `@param` を書いてください。`Name.new` ブロックの
スロットになります。

## 3. 属性

`attr_reader` / `attr_accessor` のすぐ上に `@return [型]` を書きます。accessor の場合、その型は
「〜にする」ブロックのスロットの型にもなります。タグが無い属性にはブロックが作られません。

```ruby
# @return [Float] 1 グラムあたりの生の値
attr_accessor :scale
```

## 4. 生徒に使わせないメソッド

補助メソッド（レジスタの読み取り、CRC チェック、変換など）には `@api private` を付けます。
`@return` があってもブロックは作られません。

## 5. 決まったキーを持つ Hash

決まったキーを持つ Hash を返すメソッドは、キーを書いてください。SmT は、生徒がキーを選べる
ブロックを作ります。

```ruby
# @return [Hash{:x, :y, :z => Float}] 加速度（g）
def acceleration
```

## 全体の例

```ruby
# 重量計用のロードセル アンプ。
class HX711
  # @param dat_pin [Integer] データ端子の番号
  # @param clk_pin [Integer] クロック端子の番号
  # @param scale [Float] 1 グラムあたりの生の値
  def initialize(dat_pin:, clk_pin:, scale: 420.5)
  end

  # @return [Float] 1 グラムあたりの生の値
  attr_accessor :scale

  # 今の重さをゼロにする。
  # @param times [Integer] 平均をとる読み取り回数
  # @return [void]
  def tare(times = 10)
  end

  # @param times [Integer] 平均をとる読み取り回数
  # @return [Float] 重さ（グラム）
  def read(times = 5)
  end

  # @api private
  # @return [Integer] 1 回分の生の読み取り値
  def read_raw
  end
end
```

このクラスから作られるブロック: `HX711.new`、値ブロック `scale`、命令ブロック
`scale を (…) にする`、命令ブロック `tare`、値ブロック `read`。`read_raw` にはブロックがありません。

## チェックリスト

- [ ] 生徒に使わせる public メソッドすべてに `@return` がある。
- [ ] 動作は `[void]`、成功の確認は `[Boolean]`。
- [ ] すべての引数に `@param 名前 [型]` があり、型は 1 つ。
- [ ] 属性のすぐ上に `@return` がある。
- [ ] 補助メソッドに `@api private` がある。
- [ ] コードは変えておらず、`ruby -c` が通る。
- [ ] `# smt-type:` / `# smt-param:` の行がない（以前の SmT 独自の指示。もう不要）。
