# AI に YARD 注釈を付けてもらうためのプロンプト（日本語版）

下の「プロンプト」をそのままコピーし、クラスのコードと一緒に AI に貼り付けてください。
英語版は `ai-prompt.en.md` です（内容は同じ）。人向けの説明は `guide.ja.md` を見てください。

---

## プロンプト

以下の Ruby クラスに YARD ドキュメントを付けてください。標準の YARD タグだけを使ってください。

このクラスはブロックプログラミングエディタ (SmT) で使われます。SmT は YARD タグを読んで、どの
ブロックを出すかを決めます。そのため、次のルールを必ず守ってください。

1. コードは一切変えず、コメントだけを追加してください。Ruby として正しいままにしてください
   （`ruby -c` が通ること）。
2. 生徒に使わせる public メソッドには、すべて `@return` タグを付けてください。`@return` が無い
   メソッドにはブロックが作られません。
3. `@return` の型は、最後の行がたまたま返す値ではなく、「呼び出す側がそのメソッドをどう使うか」で
   決めてください。
   - 動作をするメソッドで、呼び出す側が結果を使わないもの（例: `tare`, `clear`, `print`, `reset`,
     `write`, setter）: Ruby が実際には値を返していても `@return [void]`。
   - 呼び出す側が「うまくいったか」を確かめるもの（例: `if sensor.read`）: `@return [Boolean]`。
   - それ以外は、呼び出す側が使う値の本当の型: `[Float]`, `[Integer]`, `[String]`,
     `[Array<Integer>]`, `[Float, nil]` など。
   - 決まったキーを持つ Hash を返すメソッドは、キーを書いてください。例:
     `@return [Hash{:x, :y, :z => Float}]`。
4. `attr_reader` / `attr_accessor` には、そのすぐ上のコメントに `@return [型]` を書いてください。
   同じ行の名前で型が違う場合は、行を分けてください。
5. すべての引数に `@param 名前 [型]` を書いてください（`initialize` の引数、キーワード引数も含む）。
   - 数値: `[Integer]` か `[Float]`。文字列: `[String]`。シンボル: `[Symbol]`。
     リスト: `[Array<Integer>]`（要素の型に合わせる）。
   - ハードウェアのオブジェクトはクラス名: `[I2C]`, `[GPIO]`, `[PWM]`, `[ADC]`, `[SPI]`, `[UART]`。
   - 型は 1 つにしてください。どうしても複数ありうるときは、主な型を先頭に書いてください。
6. 生徒に呼ばせない補助メソッド（レジスタの読み書き、CRC チェック、変換など）には
   `@api private` を付けてください（説明を書いてもかまいません）。
7. クラスと各 public メソッドに 1 行の説明を書いてください。ほかのタグや独自のコメント形式
   （`# smt-type:` / `# smt-param:` など）は使わないでください。

例:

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

注釈を付けたファイルを、全文で返してください。
