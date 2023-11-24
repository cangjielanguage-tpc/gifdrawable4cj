package sparkmd5

let unhexTable: Array<Int64> = [
  -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, // 0 - 15
  -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, // 16 - 31
  -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, // 32 - 47
   0,  1,  2,  3,  4,  5,  6,  7,  8,  9, -1, -1, -1, -1, -1, -1, // 48 - 63
  -1, 10, 11, 12, 13, 14, 15, -1, -1, -1, -1, -1, -1, -1, -1, -1, // 64 - 79
  -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, // 80 - 95
  -1, 10, 11, 12, 13, 14, 15, -1, -1, -1, -1, -1, -1, -1, -1, -1, // 96 - 111
  -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, // 112 - 127
  -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, // 128 ...
  -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
  -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
  -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
  -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
  -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
  -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
  -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 // ... 255
]

public class UnescapeBuffer {

    /**
     * A secure and fast alternative solution for decodeURIComponent.
     *
     * @param src - src of String
     * @param decodeSpaces - decodeSpaces of Bool
     * @return The return type of Array<Rune>
     */
    public static func unescapeBuffer(src: String, decodeSpaces: Bool): Array<Rune> {
        var runes:  Array<Rune> = src.toRuneArray()

        let len: Int64 = runes.size
        var out: Array<Rune> = Array<Rune>(len, item: ' ')

        var index: Int64 = 0
        var outIndex: Int64 = 0
        var currentChar: Rune = ' '
        var currentCharNum: UInt32 = 0
        var nextChar: Rune = ' '
        var nextCharNum: UInt32 = 0
        var hexHigh: Int64 = 0
        var hexLow: Int64 = 0
        let maxLength: Int64 = len - 2
        //Flag used to understand whether certain hexadecimal characters have been decoded
        var hasHex: Bool = false

        while (index < len) {
            currentChar = runes[index]
            currentCharNum = UInt32(currentChar)
            if (currentCharNum == 43 && decodeSpaces) { /* '+' */
                out[outIndex] = ' ' // 32 == ' '
                outIndex++
                index++
                continue
            }
            if (currentCharNum == 37 && index < maxLength) { /* '%' */
                index++
                currentChar = runes[index]
                currentCharNum = UInt32(currentChar)
                hexHigh = unhexTable[Int64(currentCharNum)]
                if (!(hexHigh >= 0)) {
                    out[outIndex] = '%'     //37 == '%'
                    outIndex++
                    continue
                } else {
                    index++
                    nextChar = runes[index]
                    nextCharNum = UInt32(nextChar)
                    hexLow = unhexTable[Int64(nextCharNum)]
                    if (!(hexLow >= 0)) {
                      out[outIndex] = '%'     //37 == '%'
                      outIndex++
                      index--
                    } else {
                      hasHex = true
                      currentCharNum = UInt32(hexHigh * 16 + hexLow)
                      currentChar = Char(currentCharNum)
                    }
                }
            }
            out[outIndex] = currentChar
            outIndex++
            index++
        }

        if (hasHex) {
            return out.slice(0, outIndex)
        }
        return out
    }

}

