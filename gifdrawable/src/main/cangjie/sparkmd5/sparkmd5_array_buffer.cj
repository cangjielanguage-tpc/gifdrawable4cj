/**
 * @file This file implements SparkMD5ArrayBuffer class functionality.
 */
package gifdrawable.sparkmd5

public class SparkMD5ArrayBuffer <: SparkMD5 {
    var _buffer: Array<UInt8> = Array<UInt8>()

    /**
     * Create a SparkMD5ArrayBuffer instance.
     */
    public init() {}

    /**
     * Create a SparkMD5ArrayBuffer instance according to the parameters.
     *
     * @param buff of String
     * @param length of Int64
     * @param hash of Array<Int32>
     */
    public init(buff: Array<UInt8>, length: UInt64, hash: Array<Int32>) {
        this._buffer = buff
        this._length = length
        this._hash = hash
    }

    /**
     * Obtain or set the buffer data of SparkMD5ArrayBuffer.
     */
    public mut prop buffer: Array<UInt8> {
        get() {
            this._buffer
        }
        set(value) {
            this._buffer = value
        }
    }

    /**
     * Append array buffer.
     *
     * @param arr - Array to append.
     * @return Type of SparkMD5ArrayBuffer, return the instance itself.
     */
    @OverflowWrapping
    public func appendOfArrayBuffer(arr: Array<UInt8>): SparkMD5ArrayBuffer {
        var buff: Array<UInt8> = concatenateArrayBuffers(this._buffer, arr)
        var length: Int64 = buff.size
        var i: Int64 = 64

        this._length += UInt64(arr.size)

        while (i <= length) {
            md5cycle(this._hash, md5blk_array(buff[(i - 64)..i]))
            i += 64
        }

        if ((i - 64) < length) {
            this._buffer = buff.slice(i - 64, buff.size)
        } else {
            this._buffer = Array<UInt8>()
        }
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
    public func endOfArrayBuffer(raw: Bool): String {
        var buff: Array<UInt8> = this._buffer
        var length: Int64 = buff.size
        var tail: Array<Int32> = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]

        for (i in 0..length) {
            let index: Int64 = i >> 2
            tail[index] |= Int32(buff[i]) << (Int32(i % 4) << 3)
        }

        this._finish(tail, UInt64(length))
        var ret: String = hex(this._hash)

        if (raw) {
            ret = hexToBinaryString(ret)
        }

        this.reset()

        return ret
    }

    /**
     * Reset the internal state of the calculation.
     *
     * @return Type of SparkMD5ArrayBuffer, return the instance itself.
     */
    public func resetOfArrayBuffer(): SparkMD5ArrayBuffer {
        this._buffer = Array<UInt8>()
        this._length = 0
        this._hash = [1732584193, -271733879, -1732584194, 271733878]

        return this
    }

    /**
     * Obtain the internal state of the calculation.
     *
     * @return Type of SparkMD5ArrayBuffer, return the instance itself.
     */
    public func getStateOfArrayBuffer(): SparkMD5 {
        let buff: String = arrayBuffer2Utf8Str(this._buffer)
        var state: SparkMD5 = SparkMD5(buff, this._length, this._hash.clone())
        return state
    }

    /**
     * Set the internal state of the computation.
     *
     * @param state - state of SparkMD5
     *
     * @return Type of parkMD5ArrayBuffer, return the instance itself.
     */
    public func setStateOfArrayBuffer(state: SparkMD5): SparkMD5ArrayBuffer {
        let buff: Array<UInt8> = utf8Str2ArrayBuffer(state.buff)
        this._buffer = buff
        this._length = state.length
        this._hash = state.hash
        return this
    }

    /**
     * Release memory used by incremental buffers and other additional resources.
     * If you plan to use this instance again, please use reset instead.
     */
    public override func destroy(): Unit {
        this._buffer = Array<UInt8>()
        this._length = 0
        this._hash = Array<Int32>()
    }

    /**
     * Perform an MD5 hash on the array buffer.
     *
     * @param arr - The array buffer.
     * @param raw - True to obtain the original string, false to obtain the hexadecimal string
     *
     * @return Type of String, return the result.
     */
    public static func hashSparkMD5ArrayBuffer(arr: Array<UInt8>, raw: Bool): String {
        var hash = md51_array(arr)
        var ret: String = hex(hash)

        if (raw) {
            return hexToBinaryString(ret)
        }
        return ret
    }
}
