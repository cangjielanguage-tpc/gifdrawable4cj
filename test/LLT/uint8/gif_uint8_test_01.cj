// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from gifdrawable4cj import gifdrawable4cj.*

let GIFData: Array<UInt8> = Array<UInt8>([
    0x00u8, 0x01u8, 0x02u8, 0x03u8, 0x04u8, 0x05u8, 0x06u8, 0x07u8, 0x08u8, 0x09u8,
    0x10u8, 0x11u8, 0x12u8, 0x13u8, 0x14u8, 0x15u8, 0x16u8, 0x17u8, 0x18u8, 0x19u8,
    0x20u8, 0x21u8, 0x22u8, 0x23u8, 0x24u8, 0x25u8, 0x26u8, 0x27u8, 0x28u8, 0x29u8,
    0x30u8, 0x31u8, 0x32u8, 0x33u8, 0x34u8, 0x35u8, 0x36u8, 0x37u8, 0x38u8, 0x39u8,
    0x40u8, 0x41u8, 0x42u8, 0x43u8, 0x44u8, 0x45u8, 0x46u8, 0x47u8, 0x48u8, 0x49u8,
    0x50u8, 0x51u8, 0x52u8, 0x53u8, 0x54u8, 0x55u8, 0x56u8, 0x57u8, 0x58u8, 0x59u8,
    0x60u8, 0x61u8, 0x62u8, 0x63u8, 0x64u8, 0x65u8, 0x66u8, 0x67u8, 0x68u8, 0x69u8,
    0x70u8, 0x71u8, 0x72u8, 0x73u8, 0x74u8, 0x75u8, 0x76u8, 0x77u8, 0x78u8, 0x79u8,
    0x80u8, 0x81u8, 0x82u8, 0x83u8, 0x84u8, 0x85u8, 0x86u8, 0x87u8, 0x88u8, 0x89u8,
    0x90u8, 0x91u8, 0x92u8, 0x93u8, 0x94u8, 0x95u8, 0x96u8, 0x97u8, 0x98u8, 0x99u8
])

// test init() and getStream()
public func testGIFUnit8_01():Int32 {
    var mUint8: GIFUnit8 = GIFUnit8(GIFData)
    var array = mUint8.getStream() 
    if (GIFData != array.getData()) {
        return -1
    }

    var mUint8_01: GIFUnit8 = GIFUnit8(Array<UInt8>())
    var array_01 = mUint8_01.getStream()
    if (array_01.getData().size != 0) {
        return -1
    } 
    
    return 0
}

// test readByte() 读取一位数据, 索引位置加1
public func testGIFUnit8_02():Int32 {
    var mUint8: GIFUnit8 = GIFUnit8(GIFData)
    var mStream = mUint8.getStream() 

    var readByteFunc = mUint8.readByte()
    var returnByte: UInt8 = readByteFunc(mStream)
    println(returnByte)
    if (returnByte != 0x00u8) {
        return -1
    }
    if (mStream.getPosition() != 1) {
        return -1
    }
    readByteFunc(mStream) // 0x01u8
    readByteFunc(mStream) // 0x02u8
    readByteFunc(mStream) // 0x03u8

    returnByte = readByteFunc(mStream)
    println(returnByte)
    if (returnByte != 0x04u8) {
        return -1
    }
    if (mStream.getPosition() != 5) {
        return -1
    }
    return 0
}

// test peekByte() 查看一位数据, 索引位置不变
public func testGIFUnit8_03():Int32 {
    var mUint8: GIFUnit8 = GIFUnit8(GIFData)
    var mStream = mUint8.getStream() 

    var peekByteFunc = mUint8.peekByte()
    var returnByte: UInt8 = peekByteFunc(mStream)
    if (returnByte != 0x00u8) {
        return -1
    }
    if (mStream.getPosition() != 0) {
        return -1
    }

    // 用 readByte() 改变索引位置
    var readByteFunc = mUint8.readByte()
    readByteFunc(mStream) // 0x00u8 1
    readByteFunc(mStream) // 0x01u8 2
    readByteFunc(mStream) // 0x02u8 3

    returnByte = peekByteFunc(mStream)
    if (returnByte != 0x03u8) {
        return -1
    }
    if (mStream.getPosition() != 3) {
        return -1
    }
    return 0
}

// test readBytes(length: Int64) 读取length位数据, 索引位置加length
public func testGIFUnit8_04(): Int32 {
    var mUint8: GIFUnit8 = GIFUnit8(GIFData)
    var mStream = mUint8.getStream() 

    var readByteFunc = mUint8.readBytes(3)
    var returnByte: Array<UInt8> = readByteFunc(mStream)
    var tmpData: Array<UInt8> = Array<UInt8>([0x00u8, 0x01u8, 0x02u8])
    if (returnByte != tmpData) {
        return -1
    }
    if (mStream.getPosition() != 3) {
        return -1
    }

    readByteFunc(mStream) // 0x03u8, 0x04u8, 0x05u8

    returnByte = readByteFunc(mStream)
    tmpData = Array<UInt8>([0x06u8, 0x07u8, 0x08u8])
    if (returnByte != tmpData) {
        return -1
    }
    if (mStream.getPosition() != 9) {
        return -1
    }

    readByteFunc = mUint8.readBytes(2)
    returnByte = readByteFunc(mStream)
    tmpData = Array<UInt8>([0x09u8, 0x10u8])
    if (returnByte != tmpData) {
        return -1
    }
    if (mStream.getPosition() != 11) {
        return -1
    }

    return 0
}

// test peekBytes(length: Int64) 查看length位数据, 索引位置不变
public func testGIFUnit8_05():Int32 {
    var mUint8: GIFUnit8 = GIFUnit8(GIFData)
    var mStream = mUint8.getStream() 

    var peekBytesFunc = mUint8.peekBytes(3)
    var returnByte: Array<UInt8> = peekBytesFunc(mStream)
    var tmpData: Array<UInt8> = Array<UInt8>([0x00u8, 0x01u8, 0x02u8])
    if (returnByte != tmpData) {
        return -1
    }
    if (mStream.getPosition() != 0) {
        return -1
    }

    // 用 readBytes() 改变索引位置
    var readByteFunc = mUint8.readBytes(2)
    readByteFunc(mStream) // 0x00u8, 0x01u8
    readByteFunc(mStream) // 0x02u8, 0x03u8

    returnByte = peekBytesFunc(mStream)
    tmpData = Array<UInt8>([0x04u8, 0x05u8, 0x06u8])
    if (returnByte != tmpData) {
        return -1
    }
    if (mStream.getPosition() != 4) {
        return -1
    }
    return 0
}


main() {
    var test_01 = testGIFUnit8_01()
    var test_02 = testGIFUnit8_02()
    var test_03 = testGIFUnit8_03()
    var test_04 = testGIFUnit8_04()
    var test_05 = testGIFUnit8_05()

    var sum = test_01+test_02+test_03+test_04+test_05
    println(sum)
    println("test_01=${test_01}, test_02=${test_02}, test_03=${test_03}, test_04=${test_04}, test_05=${test_05}")
    return sum
}