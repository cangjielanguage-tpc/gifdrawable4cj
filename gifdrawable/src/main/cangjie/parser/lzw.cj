/**
 * @file This file provides LZW decompression.
 */
package gifdrawable.parser

/**
 * LZW decompression.
 *
 * @param minCodeSize - Type of Int64.
 * @param data - Type of Array<UInt8>. Data that needs to be decompressed.
 * @param pixelCount - Type of Int64. The length of the array returned after decompression.
 *
 * @return Type of Array<UInt8>. Decompressed data.
 */
@OverflowWrapping
public func lzw(minCodeSize: UInt8, data: Array<UInt8>, pixelCount: Int64): Array<UInt8> {
    var MAX_STACK_SIZE: Int64 = 4096
    var nullCode: Int64 = -1
    var npix: Int64 = pixelCount

    var dstPixels: Array<UInt8> = Array<UInt8>(pixelCount, repeat: 0)
    var prefix: Array<Int32> = Array<Int32>(MAX_STACK_SIZE, repeat: 0)
    var suffix: Array<UInt8> = Array<UInt8>(MAX_STACK_SIZE, repeat: 0)
    var pixelStack: Array<UInt8> = Array<UInt8>(MAX_STACK_SIZE + 1, repeat: 0)

    var data_size: UInt8 = minCodeSize
    var clear: Int32 = 1 << Int32(data_size)

    var end_of_information: Int32 = clear + 1
    var available: Int32 = clear + 2
    var old_code: Int64 = nullCode
    var code_size: Int32 = Int32(data_size + 1)
    var code_mask: Int32 = (1 << Int32(code_size)) - 1

    var code: Int64 = 0
    var in_code: Int64 = 0

    code = Int64(clear)
    for (i in 0..code) {
        suffix[i] = UInt8(i)
    }

    var datum: Int32 = 0
    var bits: Int32 = 0

    var first: Int64 = 0
    var top: Int64 = 0
    var pi: Int64 = 0
    var bi: Int64 = 0

    var i: Int64 = 0

    while (i < npix) {
        if (top == 0) {
            if (bits < code_size) {
                if (data.size > bi) {
                    datum += Int32(data[bi]) << bits
                }
                bits += 8
                bi++
                continue
            }

            code = Int64(datum & code_mask)
            datum = datum >> code_size
            bits -= code_size

            if (code > Int64(available) || code == Int64(end_of_information)) {
                break
            }

            if (code == Int64(clear)) {
                code_size = Int32(data_size) + 1
                code_mask = (1 << code_size) - 1
                available = clear + 2
                old_code = nullCode
                continue
            }

            if (old_code == nullCode) {
                pixelStack[top] = suffix[code]
                top++
                old_code = code
                first = code
                continue
            }

            in_code = code

            if (code == Int64(available)) {
                pixelStack[top] = UInt8(first)
                top++
                code = old_code
            }

            while (code > Int64(clear)) {
                pixelStack[top] = suffix[code]
                top++
                code = Int64(prefix[code])
            }

            first = Int64(suffix[code] & 0xff)

            pixelStack[top] = UInt8(first)
            top++

            if (Int64(available) < MAX_STACK_SIZE) {
                prefix[Int64(available)] = Int32(old_code)
                suffix[Int64(available)] = UInt8(first)
                available++

                if ((available & code_mask) == 0 && Int64(available) < MAX_STACK_SIZE) {
                    code_size++
                    code_mask += available
                }
            }

            old_code = in_code
        }

        top--
        dstPixels[pi] = pixelStack[top]
        pi++
        i++
    }

    for (j in pi..npix) {
        dstPixels[j] = 0
    }

    return dstPixels
}
