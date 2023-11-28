// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from gifdrawable4cj import gifdrawable4cj.*
from std import collection.*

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

// test readString(length: Int64) 读取指定长度字节, 每个字节转换成字符格式返回
public func testGIFUnit8_01():Int32 {
    var mUint8: GIFUnit8 = GIFUnit8(GIFData)
    var mStream = mUint8.getStream() 

    mStream.setPosition(65) // 手动修改一下位置, ASCII前边的值表示一些按键
    var readStringFunc = mUint8.readString(3)
    var returnByte: String = readStringFunc(mStream)
    if (returnByte != "efg") {
        println(returnByte)
        return -1
    }
    if (mStream.getPosition() != 68) {
        return -1
    }
    
    return 0
}

// test readUnsigned(littleEndian: Bool) 是否按照地位优先的方式对2字节进行排序重组(固定读取2字节)
public func testGIFUnit8_02():Int32 {
    var mUint8: GIFUnit8 = GIFUnit8(GIFData)
    var mStream = mUint8.getStream() 
    
    var readUnsignedFunc = mUint8.readUnsigned(false)
    // 2字节重组后变成一个数组, 其取值范围扩大到UInt16
    var returnByte: UInt16 = readUnsignedFunc(mStream)
    // 0x00u8 = 0000 0000
    // 0x01u8 = 0000 0001
    // 不使用低位优先, 重新排列(0x00u8 0x01u8)之后数据为 0000 0000 0000 0001
    if (returnByte != 0x0001u16) {
        println(returnByte)
        return -1
    }

    if (mStream.getPosition() != 2) {
        return -1
    }
    
    readUnsignedFunc = mUint8.readUnsigned(true)
    returnByte = readUnsignedFunc(mStream)
    // 0x02u8 = 0000 0010
    // 0x03u8 = 0000 0011
    // 使用低位优先, 重新排列(0x03u8 0x02u8)之后数据为 0000 0011 0000 0010
    if (returnByte != 0x0302u16) {
        println(returnByte)
        return -1
    }

    if (mStream.getPosition() != 4) {
        return -1
    }

    return 0
}

// test readBits(params: Array<Int64>) 读取1字节, 然后把8个bit分割成不同长度, 重新按照二进制转十进制计算值后返回
public func testGIFUnit8_03():Int32 {
    var mUint8: GIFUnit8 = GIFUnit8(GIFData)
    var mStream = mUint8.getStream() 

    mStream.setPosition(87) // 手动修改一下位置, 让分割后的数值更明显

    // 分割参数, 2个一组分别为起始位置和切割长度
    // 分组数量不限, 注意参数正确性(单独调用可以随意传参, 实际解析中参数是按照GIF格式传递的)
    var param: Array<Int64> = Array<Int64>([0, 2, 2, 1, 3, 4, 7, 1])
    var readBitsFunc = mUint8.readBits(param) // 0x87u8 = 1000 0111
    var returnBits: Array<UInt8> = readBitsFunc(mStream)
    
    if (mStream.getPosition() != 88) {
        return -1
    }
    if (returnBits.size != 4) {
        return -1
    }
    if (returnBits[0] != 2) { // 1000 0111 从0位截取2个 10
        return -1
    }
    if (returnBits[1] != 0) { // 1000 0111 从2位截取1个 0
        return -1
    }
    if (returnBits[2] != 3) { // 1000 0111 从3位截取4个 0011
        return -1
    }
    if (returnBits[3] != 1) { // 1000 0111 从7位截取2个 1
        return -1
    }
    return 0
}

// test subBitsTotal(bits: Array<UInt8>, startIndex: Int64, length: Int64) 从指定位置开始截取指定长度, 进行二进制转十进制计算(非0值都按照1计算)
public func testGIFUnit8_04(): Int32 {
    var mUint8: GIFUnit8 = GIFUnit8(GIFData)

    var tmpData: Array<UInt8> = Array<UInt8>([12, 0, 3, 0, 0, 1, 99, 0]) 
    var returnData: UInt8 = mUint8.subBitsTotal(tmpData, 0, 3)
    if (returnData != 5) { // 12, 0, 3 => 0101
        return -1
    }

    returnData = mUint8.subBitsTotal(tmpData, 2, 6)
    if (returnData != 38) { // 3, 0, 0, 1, 99, 0 => 0010 0110
        return -1
    }
    
    return 0
}

// test readArray(byteSize: Int64, totalFunc: (UInt8TypedArray, Schema, Schema) -> Int64)
// 每次读取 byteSize 个字节, 共读取 totalFunc 次
public func testGIFUnit8_05():Int32 {
    var mUint8: GIFUnit8 = GIFUnit8(GIFData)
    var mStream = mUint8.getStream() 
     // 临时创建使用, 正常流程中是创建Schema, 其中包含了GIFUnit8
    var tmpSchema = GIFSchema(GIFData)
    var total = 3
    // 自定义方法, 返回值为Int64类型
    func totalFunc(stream: UInt8TypedArray, result: Schema, parent: Schema): Int64 {
        return 3
    }

    var readArrayFunc = mUint8.readArray(5, totalFunc)
    var returnList: ArrayList<Array<UInt8>> = readArrayFunc(mStream, tmpSchema, tmpSchema)
    if (returnList.size != total) { 
        return -1
    }
    var tmpData: Array<UInt8> = Array<UInt8>([0x00u8, 0x01u8, 0x02u8, 0x03u8, 0x04u8])
    if (returnList[0].size != 5) { // 每次读取5个字节
        return -1
    }
    if (returnList[0] != tmpData) {
        println("returnList[0] = ${returnList[0]}")
        return -1
    }
    tmpData = Array<UInt8>([0x05u8, 0x06u8, 0x07u8, 0x08u8, 0x09u8])
    if (returnList[1] != tmpData) {
        println("returnList[1] = ${returnList[1]}")
        return -1
    }
    tmpData = Array<UInt8>([0x10u8, 0x11u8, 0x12u8, 0x13u8, 0x14u8])
    if (returnList[2] != tmpData) {
        println("returnList[2] = ${returnList[2]}")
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