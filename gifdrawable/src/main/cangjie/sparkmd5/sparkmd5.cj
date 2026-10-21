/**
 * @file This file implements SparkMD5 class functionality.
 */
package gifdrawable.sparkmd5

public open class SparkMD5 {
    var _buff: String = ""
    var _length: UInt64 = 0
    var _hash: Array<Int32> = [1732584193, -271733879, -1732584194, 271733878]

    /**
     * Create a SparkMD5 instance.
     */
    public init() {}

    /**
     * Create a SparkMD5 instance according to the parameters.
     *
     * @param buff of String
     * @param length of Int64
     * @param hash of Array<Int32>
     */
    public init(buff: String, length: UInt64, hash: Array<Int32>) {
        this._buff = buff
        this._length = length
        this._hash = hash
    }

    /**
     * Obtain or set the buff data of SparkMD5.
     */
    public mut prop buff: String {
        get() {
            this._buff
        }
        set(value) {
            this._buff = value
        }
    }

    /**
     * Obtain or set the length of SparkMD5.
     */
    public mut prop length: UInt64 {
        get() {
            this._length
        }
        set(value) {
            this._length = value
        }
    }

    /**
     * Obtain or set the hash data of SparkMD5.
     */
    public mut prop hash: Array<Int32> {
        get() {
            this._hash
        }
        set(value) {
            this._hash = value
        }
    }

    /**
     * Append a string. If the utf8 string is detected, the conversion will be applied.
     *
     * @param str - The string to be appended.
     * @return Type of SparkMD5, return the instance itself.
     */
    public func append(str: String): SparkMD5 {
        this.appendBinary(toUtf8(str))
        return this
    }

    /**
     * Append a binary string.
     *
     * @param contents - The binary string to be appended.
     *
     * @return Type of SparkMD5, return the instance itself.
     */
    @OverflowWrapping
    public func appendBinary(contents: String): SparkMD5 {
        this._buff += contents

        let buf: Array<Rune> = this._buff.toRuneArray()
        var length: Int64 = buf.size
        this._length = UInt64(length)
        var i: Int64 = 64

        while (i <= length) {
            md5cycle(this._hash, md5blk(buf[(i - 64)..i]))
            i += 64
        }
        this._buff = String(buf[(i - 64)..length])

        return this
    }

    /**
     * Complete the incremental calculation, reset the internal state, and return the result.
     *
     * @param raw - True to obtain the original string, false to obtain the hexadecimal string.
     *
     * @return Type of String.
     */
    @OverflowWrapping
    public func end(raw: Bool): String {
        var buff: Array<Rune> = this._buff.toRuneArray()
        var length: Int64 = buff.size
        var tailSize: Int64 = (length >> 2) + 1
        if (tailSize < 16) {
            tailSize = 16
        }
        var tail: Array<Int32> = Array<Int32>(tailSize, repeat: 0)
        var ret: String = ""

        for (i in 0..length) {
            tail[i >> 2] |= Int32(UInt32(buff[i])) << (Int32(i % 4) << 3)
        }

        this._finish(tail, UInt64(length))
        ret = hex(this._hash)

        if (raw) {
            ret = hexToBinaryString(ret)
        }

        this.reset()
        return ret
    }

    /**
     * Reset the internal state of the calculation.
     *
     * @return Type of SparkMD5, return the instance itself.
     */
    public func reset(): SparkMD5 {
        this._buff = ""
        this._length = 0
        this._hash = [1732584193, -271733879, -1732584194, 271733878]
        return this
    }

    /**
     * Obtain the internal state of the calculation.
     *
     * @return Type of SparkMD5, return the instance itself.
     */
    public func getState(): SparkMD5 {
        return this.clone()
    }

    private func clone(): SparkMD5 {
        return SparkMD5(this._buff, this._length, this._hash.clone())
    }

    /**
     * Set the internal state of the computation.
     *
     * @param state - state of SparkMD5
     *
     * @return Type of SparkMD5, return the instance itself.
     */
    public func setState(state: SparkMD5): SparkMD5 {
        this._buff = state.buff
        this._length = state.length
        this._hash = state.hash
        return this
    }

    /**
     * Release memory used by incremental buffers and other additional resources.
     * If you plan to use this instance again, please use reset instead.
     */
    public open func destroy(): Unit {
        this._buff = ""
        this._length = 0
        this._hash = Array<Int32>()
    }

    /**
     * Complete the final calculation based on the tail.
     *
     * @param tail - tail of Array<Int32>
     * @param length - The length of the remaining buffer.
     */
    @OverflowWrapping
    public func _finish(tail: Array<Int32>, len: UInt64): Unit {
        if (tail.size <= 0) {
            throw Exception("tail can not be empty!")
        }
        var tmp: Int64 = 0
        let length: Int64 = Int64(len)

        tail[length >> 2] |= 0x80 << ((length % 4) << 3)
        if (length > 55) {
            md5cycle(this._hash, tail)
            for (i in 0..16) {
                tail[i] = 0
            }
        }

        tmp = Int64(this._length * 8)
        var matcher: Matcher = Regex("(.*?)(.{0,8})$").matcher(tmp.format("x"))
        let res: Option<MatchData> = matcher.find()

        var lo: Int32 = 0
        var hi: Int32 = 0
        match (res) {
            case Some(mds) =>
                let groupNumber: Int64 = mds.groupNumber()
                if (groupNumber >= 2) {
                    let loStr: String = mds.matchString(2)
                    if (!loStr.isEmpty()) {
                        lo = Int32.parse("0X" + loStr)
                    }
                }
                if (groupNumber >= 1) {
                    let hiStr: String = mds.matchString(1)
                    if (!hiStr.isEmpty()) {
                        hi = Int32.parse("0X" + hiStr)
                    }
                }
            case None => ()
        }

        tail[14] = lo
        tail[15] = hi
        md5cycle(this._hash, tail)
    }

    /**
     * Perform MD5 hashing on strings. If the utf8 string is detected, the conversion will be applied.
     *
     * @param str - The string
     * @param raw - True to obtain the original string, false to obtain the hexadecimal string
     *
     * @return Type of String, return the result.
     */
    public static func hashSparkMD5(str: String, raw: Bool): String {
        return SparkMD5.hashBinary(toUtf8(str), raw)
    }

    /**
     * Perform MD5 hashing on binary strings.
     *
     * @param content - The binary string
     * @param raw - True to obtain the original string, false to obtain the hexadecimal string
     *
     * @return Type of String, return the result.
     */
    public static func hashBinary(content: String, raw: Bool): String {
        var hash: Array<Int32> = md51(content)
        var ret: String = hex(hash)

        if (raw) {
            ret = hexToBinaryString(ret)
        }
        return ret
    }
}
