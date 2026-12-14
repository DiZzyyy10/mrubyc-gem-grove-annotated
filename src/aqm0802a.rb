class AQM0802A
  
  # @note 画面を準備する
  # @param i2c [I2C]
  def initialize(i2c)
    @i2c = i2c
    sleep(0.1)
    lcd_write(0x00, [0x38, 0x39, 0x14, 0x70, 0x56, 0x6c])
    sleep(1)
    lcd_write(0x00, [0x38, 0x0c, 0x01])
  end

  # @api private
  def lcd_write(opcode, data)
    n = 0
    while n < data.length
      @i2c.write(0x3e, [opcode, data[n]])
      n += 1
    end
  end

  # @note 画面を消す
  # @return [void]
  def clear
    lcd_write(0x00, [0x01])
  end

  # @note 表示する行を選ぶ
  # @return [void]
  # @param line [Integer]
  def cursor(line: 1)
    lcd_write(0x00, [0x80 + (0x40 * (line - 1))])
  end

  # @note 文字を表示する
  # @return [void]
  # @param s [String]
  def print(s)
    a = Array.new
    str = s.to_s
    str.length.times do |n|
      a.push(str[n].ord)
    end
    lcd_write(0x40, a)
  end

  # @note 文字を表示する
  # @return [void]
  # @param s [String]
  def puts(s)
    a = Array.new
    str = s.to_s
    str.length.times do |n|
      a.push(str[n].ord)
    end
    lcd_write(0x40, a)
  end

end

=begin
#I2C 初期化
i2c = I2C.new()

# LCD 初期化
lcd = AQM0802A.new(i2c)

# LCD に "Hello World" 表示
lcd.clear          #初期化
var = 1234
str = "ESP"        #変数に値を代入
lcd.cursor(line: 1)   
lcd.print(var)
lcd.cursor(line: 2)
lcd.print("from #{str}") #変数の埋め込み
=end
