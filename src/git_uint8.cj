/*
 * Copyright (c) Cangjie Library Team 2023-2023. All rights reserved.
 */

package gifdrawable4cj

from std import collection.*
from std import math.*

/**
 * UInt8 array and position information 
 */
public class UInt8TypedArray {
    let data: Array<UInt8>
    var pos: Int64

    /**
     * Construction method
     * 
     * @param data UInt8 array
     * @param pos Array position information
     */
    public init(data: Array<UInt8>, pos: Int64) {
        this.data = data
        if (pos < 0) {
            this.pos = 0
        } else {
            this.pos = pos
        }
    }

    /**
     * Get array data
     * 
     * @return Array<UInt8> UInt8 array data
     */    
    public func getData(): Array<UInt8> {
        return data
    }

    /**
     * Set current position
     * 
     * @param pos Current position number
     */
    public func setPosition(pos: Int64): Unit {
        this.pos = pos
    }

    /**
     * Get current position
     * 
     * @return Int64 Current position number
     */
    public func getPosition(): Int64 {
        return pos
    }
}

/**
 * UInt8 array parser
 */
public class GIFUnit8 {
    var mStream: UInt8TypedArray

    /**
     * Construction method
     * 
     * @param buffer UInt8 array
     */
    public init(buffer: Array<UInt8>) {
        mStream = UInt8TypedArray(buffer, 0)
    }

    /**
     * Get current UInt8TypedArray instance
     * 
     * @return UInt8TypedArray Current UInt8TypedArray instance
     */
    public func getStream(): UInt8TypedArray {
        return mStream
    }

    /**
     * Read data for the next position
     * 
     * @param stream UInt8TypedArray instance
     * @return UInt8 Data for the next position
     */
    public func readByte() {
        func readByteF(stream: UInt8TypedArray): UInt8 {
            var pos: Int64 = stream.getPosition()
            var buffer: UInt8 = stream.data[pos]
            stream.setPosition(pos + 1)
            return buffer
        }
        return readByteF
    }

    /**
     * Peek data at next position or specified offset position
     * 
     * @param offset Specified offset position, the default value is 0
     * @param stream UInt8TypedArray instance
     * @return UInt8 Data for the next position
     */
    public func peekByte(offset!: Int64 = 0) {
        func peekByteF(stream: UInt8TypedArray): UInt8 {
            var pos: Int64 = stream.getPosition()
            return stream.data[pos + offset]
        }
        return peekByteF
    }

    /**
     * Read data of a specified length
     * 
     * @param length The length to be read
     * @param stream UInt8TypedArray instance
     * @return Array<UInt8> Data read
     */
    public func readBytes(length: Int64) {
        func readBytesF(stream: UInt8TypedArray): Array<UInt8> {
            var pos: Int64 = stream.getPosition()
            var buffer: Array<UInt8> = stream.data[pos..(pos + length)]
            stream.setPosition(pos + length)
            return buffer
        }
        return readBytesF
    }

    /**
     * Peek data of a specified length
     * 
     * @param length The length to be peek
     * @param stream UInt8TypedArray instance
     * @return Array<UInt8> Data peek
     */
    public func peekBytes(length: Int64) {
        func peekBytesF(stream: UInt8TypedArray): Array<UInt8> {
            var pos: Int64 = stream.getPosition()
            return stream.data[pos..(pos + length)]
        }
        return peekBytesF
    }

    /**
     * Read data of a specified length and convert to string format
     * 
     * @param length The length to be read
     * @param stream UInt8TypedArray instance
     * @return String Data read
     */
    public func readString(length: Int64) {
        func readStringF(stream: UInt8TypedArray): String {
            var stringArray: String = ""
            var readBytesfunc = readBytes(length)
            var mData: Array<UInt8> = readBytesfunc(stream)
            for (i in 0..mData.size) {
                stringArray = stringArray + Char(UInt32(mData[i])).toString()
            }
            return stringArray.toString()
        }
        return readStringF
    }

    /**
     * Read Unsigned format data
     * Synthesize two bytes of data into a 16 bit binary number
     * 
     * @param littleEndian Is little endian(the meaning is low priority or small byte order)
     * @param stream UInt8TypedArray instance
     * @return UInt16 Data read
     */
    public func readUnsigned(littleEndian: Bool) {
        func readUnsignedF(stream: UInt8TypedArray): UInt16 {
            var readBytesFunc = readBytes(2)
            var bytes: Array<UInt8> = readBytesFunc(stream)
            if (littleEndian) {
                return (UInt16(bytes[1]) << 8) + UInt16(bytes[0])
            } else {
                return (UInt16(bytes[0]) << 8) + UInt16(bytes[1])
            }
        }
        return readUnsignedF
    }

    /**
     * Read array data
     * 
     * @param byteSize The size of one read
     * @param totalFunc Func type, calculate the number of reads
     * @param stream UInt8TypedArray instance
     * @param result Schema instance currently being parsed
     * @param parent Schema instance parsed last time
     * @return ArrayList<UInt8> Data read
     */
    public func readArray(byteSize: Int64, totalFunc: (UInt8TypedArray, Schema, Schema) -> Int64) {
        func readArrayF(stream: UInt8TypedArray, result: Schema, parent: Schema): ArrayList<Array<UInt8>> {
            var total: Int64 = totalFunc(stream, result, parent)
            var buffer: ArrayList<Array<UInt8>> = ArrayList<Array<UInt8>>()
            for (i in 0..total) {
                var readBytesFunc = readBytes(byteSize)
                var bytes: Array<UInt8> = readBytesFunc(stream)
                buffer.append(bytes)
            }
            return buffer
        }
        return readArrayF
    }
    
    /**
     * Read every bit of a byte
     * 
     * @param params Store starting position and cutting length in order, for example: Array<Int64>([0, 3, 3, 5])
     *               starting from 0, take 3 bits(0, 1, 2), from 3, take 5 bits(3, 4, 5, 6, 7, 8), 8 bits in total
     * @param stream UInt8TypedArray instance
     * @return Array<UInt8> Data read
     */
    public func readBits(params: Array<Int64>) {
        func readBitsF(stream: UInt8TypedArray): Array<UInt8> {
            var readByteFunc = readByte()
            var _byte = readByteFunc(stream)
            var bits = Array<UInt8>(8, item: 0)
            for (i in 0..8) {
                bits[7 - i] = !!(_byte & 1 << i)
            }
            var returnSize = params.size / 2
            var returnArray: Array<UInt8> = Array<UInt8>(returnSize, item: 0)
            var m = 0
            for (n in 0..returnSize) {
                var startIndex = params[m]
                var length = params[m + 1]
                if (length > 1) {
                    returnArray[n] = subBitsTotal(bits, startIndex, length)
                } else {
                    returnArray[n] = bits[startIndex]
                }
                m += 2
            }
            return returnArray
        }
        return readBitsF
    }

    /**
     * Specify the start position and length to recombine into binary numbers
     * calculate the decimal value corresponding to binary
     * 
     * @param bits Bit array to split
     * @param startIndex Start position
     * @param length Length to split
     * @return UInt8 Calculated value
     */
    public func subBitsTotal(bits: Array<UInt8>, startIndex: Int64, length: Int64): UInt8 {
        var result: UInt8 = 0
        for (i in 0..length) {
            var bitsData = bits[startIndex + i]
            if (bitsData > 0) {
                result += UInt8(exp2(Float16(length - i - 1)))
            } else {
                result += bitsData
            }
        }
        return result
    }
}
