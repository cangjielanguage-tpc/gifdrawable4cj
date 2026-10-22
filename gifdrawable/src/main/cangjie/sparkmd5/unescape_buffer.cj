/**
 * @file This file implements UnescapeBuffer class functionality.
 */
package gifdrawable.sparkmd5

let unhexTable: Array<Int8> = [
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
     * @return The return type of Array<UInt32>
     */
    @OverflowWrapping
    public static func unescapeBuffer(s: String, decodeSpaces: Bool): Array<UInt32> {
        var isAsciiFlag: Bool = false
        if (s.isAscii()) {
            isAsciiFlag = true
        }

        var runes: Array<Rune> = s.toRuneArray()
        let len: Int64 = runes.size
        var out: Array<UInt32> = Array<UInt32>(len, repeat: 0)

        var index: Int64 = 0
        var outIndex: Int64 = 0
        var currentChar: UInt32 = 0
        var nextChar: UInt32 = 0
        var hexHigh: Int8 = 0
        var hexLow: Int8 = 0
        let maxLength: Int64 = len - 2

        var hasHex: Bool = false

        while (index < len) {
            currentChar = UInt32(runes[index])
            if (currentChar == 43 && decodeSpaces) { /* '+' */
                out[outIndex] = 32 // 32 == ' '
                outIndex++
                index++
                continue
            }
            if (currentChar == 37 && index < maxLength) { /* '%' */
                index++
                currentChar = UInt32(runes[index])
                hexHigh = unhexTable[Int64(currentChar)]
                if (!(hexHigh >= 0)) {
                    out[outIndex] = 37 //37 == '%'
                    outIndex++
                    continue
                } else {
                    index++
                    nextChar = UInt32(runes[index])
                    hexLow = unhexTable[Int64(nextChar)]
                    if (!(hexLow >= 0)) {
                        out[outIndex] = 37 //37 == '%'
                        outIndex++
                        index--
                    } else {
                        hasHex = true
                        currentChar = UInt32(hexHigh * 16 + hexLow)
                    }
                }
            }

            if (isAsciiFlag) {
                let currentCharAscii: UInt8 = UInt8(currentChar)
                out[outIndex] = UInt32(currentCharAscii)
            } else {
                out[outIndex] = currentChar
            }
            outIndex++
            index++
        }

        if (hasHex) {
            return out.slice(0, outIndex)
        }
        return out
    }
}
