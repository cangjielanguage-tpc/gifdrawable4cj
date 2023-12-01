
## GIF图像渲染库

### 介绍
基于cangjie的GIF图像渲染库，支持播放GIF图片，支持控制GIF播放/暂停，支持调节GIF播放速率，支持设置显示大小和区域背景颜色，支持不同的展示类型

### 1 GIF解码器

#### 1.1 gif数据流解析

##### 1.1.1 主要接口
```cangjie
/**
 * 数据流封装类
 */
public class UInt8TypedArray {
    /**
     * 构造方法
     * 
     * @参数 data 数据流数组
     * @参数 pos 当前索引位置
     */
    public init(data: Array<UInt8>, pos: Int64)

    /**
     * 获取数据流数组
     * 
     * @返回值 Array<UInt8> 数据流数组
     */    
    public func getData(): Array<UInt8>

    /**
     * 设置当前索引位置
     * 
     * @参数 pos 要设置的索引位置
     */
    public func setPosition(pos: Int64): Unit

    /**
     * 获取当前索引位置
     * 
     * @返回值 Int64 当前索引位置
     */
    public func getPosition(): Int64
}
```

```cangjie
/**
 * GIF数据流解析类
 */
public class GIFUnit8 {
    /**
     * 构造方法
     * 
     * @参数 buffer 数据流数组
     */
    public init(buffer: Array<UInt8>) 

    /**
     * 获取当前数据流封装实例
     * 
     * @返回值 UInt8TypedArray 当前数据流封装实例
     */
    public func getStream(): UInt8TypedArray

    /**
     * 读取一个字节
     * 
     * @返回值 func (UInt8TypedArray) -> UInt8 方法类型
     *          参数 UInt8TypedArray 数据流封装实例
     *          返回值 UInt8 读取的字节数据
     */
    public func readByte() {
        func readByteF(stream: UInt8TypedArray): UInt8 
        return readByteF
    }

    /**
     * 查看下一个位置或者指定偏移量位置的数据
     * 
     * @参数 offset 偏移量 默认为0
     * @返回值 func (UInt8TypedArray) -> UInt8 方法类型
     *          参数 UInt8TypedArray 数据流封装实例
     *          返回值 UInt8 查看的字节数据    
     */
    public func peekByte(offset!: Int64 = 0) {
        func peekByteF(stream: UInt8TypedArray): UInt8
        return peekByteF
    }

    /**
     * 读取指定长度的数据
     * 
     * @参数 length 要读取的长度
     * @返回值 func (UInt8TypedArray) -> Array<UInt8> 方法类型
     *          参数 UInt8TypedArray 数据流封装实例
     *          返回值 Array<UInt8> 读取的字节数据数组   
     */
    public func readBytes(length: Int64) {
        func readBytesF(stream: UInt8TypedArray): Array<UInt8>
        return readBytesF
    }

    /**
     * 查看指定长度的数据
     * 
     * @参数 length 要查看的长度
     * @返回值 func (UInt8TypedArray) -> Array<UInt8> 方法类型
     *          参数 UInt8TypedArray 数据流封装实例
     *          返回值 Array<UInt8> 查看的字节数据数组  
     */
    public func peekBytes(length: Int64) {
        func peekBytesF(stream: UInt8TypedArray): Array<UInt8>
        return peekBytesF
    }

    /**
     * 读取指定长度的数据并转换成字符串格式
     * 
     * @参数 length 要读取的长度
     * @返回值 func (UInt8TypedArray) -> String 方法类型
     *          参数 UInt8TypedArray 数据流封装实例
     *          返回值 String 读取的字节数据转换成的字符串 
     */
    public func readString(length: Int64) {
        func readStringF(stream: UInt8TypedArray): String 
        return readStringF
    }

    /**
     * 读取无符号类型数据
     * GIF文件读取中一种固定的读取方式, 将两个字节的数据合成一个16位二进制数
     * 
     * @参数 littleEndian 是否使用低位优先模式, 即在合成时顺序排列还是逆序(低位优先)排列
     * @返回值 func (UInt8TypedArray) -> UInt16 方法类型
     *          参数 UInt8TypedArray 数据流封装实例
     *          返回值 UInt16 读取的字节数据转换成的UInt16数据
     */
    public func readUnsigned(littleEndian: Bool) {
        func readUnsignedF(stream: UInt8TypedArray): UInt16
        return readUnsignedF
    }

    /**
     * 分组读取数据
     * 
     * @参数 byteSize 一次读取的数据长度
     * @参数 totalFunc 方法类型, 用于计算读取次数
     * @返回值 func (UInt8TypedArray, Schema, Schema) -> ArrayList<Array<UInt8>> 方法类型
     *          参数 UInt8TypedArray 数据流封装实例
     *          参数 Schema 当前正在解析的Schema实例
     *          参数 Schema 上次解析的Schema实例
     *          返回值 ArrayList<Array<UInt8>> 读取的分组数据
     */
    public func readArray(byteSize: Int64, totalFunc: (UInt8TypedArray, Schema, Schema) -> Int64) {
        func readArrayF(stream: UInt8TypedArray, result: Schema, parent: Schema): ArrayList<Array<UInt8>>
        return readArrayF
    }
    
    /**
     * 读取一个字节的8个bit并重新组合计算
     * 
     * @参数 params 按顺序存储起始位置和切割长度, 例如: Array<Int64>([0, 3, 3, 5])
     *               从0开始截取3bits(0, 1, 2), 从3开始截取5bits(3, 4, 5, 6, 7, 8), 共计8bit
     * @返回值 func (UInt8TypedArray) -> Array<UInt8> 方法类型
     *          参数 UInt8TypedArray 数据流封装实例
     *          返回值 Array<UInt8> 读取的字节分组数据
     */
    public func readBits(params: Array<Int64>) {
        func readBitsF(stream: UInt8TypedArray): Array<UInt8>
        return readBitsF
    }

    /**
     * 指定要重新组合为二进制数的起始位置和长度, 然后计算二进制对应的十进制值
     * 
     * @参数 bits 要计算的Bit数组
     * @参数 startIndex 开始位置
     * @参数 length 截取长度
     * @返回值 UInt8 计算结果
     */
    public func subBitsTotal(bits: Array<UInt8>, startIndex: Int64, length: Int64): UInt8
}
```

##### 1.1.2 示例

```cangjie
from ini4cj import gifdrawable4cj.*

let GIFData: Array<UInt8> = Array<UInt8>([0x87u8, 0x88u8, 0x89u8])

main (){
    var mUint8: GIFUnit8 = GIFUnit8(GIFData)
    var mStream = mUint8.getStream() 

    // 分割参数, 2个一组分别为起始位置和切割长度
    // 分组数量不限, 注意参数正确性(单独调用可以随意传参, 实际解析中参数是按照GIF格式传递的)
    var param: Array<Int64> = Array<Int64>([0, 2, 2, 1, 3, 4, 7, 1])
    var readBitsFunc = mUint8.readBits(param) // 0x87u8 = 1000 0111
    var returnBits: Array<UInt8> = readBitsFunc(mStream)
    
    if (mStream.getPosition() != 1) {
        return -1
    }
    if (returnBits.size != 4) {
        return -1
    }
    println(returnBits[0])
    if (returnBits[0] != 2) { // 1000 0111 从0位截取2个 10
        return -1
    }
    println(returnBits[1])
    if (returnBits[1] != 0) { // 1000 0111 从2位截取1个 0
        return -1
    }
    println(returnBits[2])
    if (returnBits[2] != 3) { // 1000 0111 从3位截取4个 0011
        return -1
    }
    println(returnBits[3])
    if (returnBits[3] != 1) { // 1000 0111 从7位截取2个 1
        return -1
    }
    return 0
}
```

执行结果如下：

```shell
2
0
3
1
```
#### 1.2 文件工具类

##### 1.2.1 主要接口
```cangjie
public class FileUtils {
    /**
     * 构造方法
     */    
    public init() {}

    /**
     * 单例实现FileUtils类
     */
    public static func getInstance(): FileUtils

    /**
     * 新建文件.
     * 以读写方式打开文件，如果文件不存在，创建具备读写权限的文件。
     *
     * @参数 path 文件绝对路径及文件名
     * @返回值 File 返回创建的文件。
     * 备注：创建的 File 对象会默认打开对应的文件，当使用结束后需要及时调用 close 函数关闭文件, 否则会造成资源泄露。
     */
    public func createFile(path: String): File

    /**
     * 删除文件
     *
     * @参数 path 文件绝对路径及文件名
     */
    public func deleteFile(path: String): Unit

    /**
     * 拷贝文件
     *
     * @参数 src 文件绝对路径及文件名
     * @参数 dest 拷贝到对应的路径
     */
    public func copyFile(src: String, dest: String): Unit

    /**
     * 异步拷贝文件
     *
     * @参数 src 文件绝对路径及文件名
     * @参数 dest 拷贝到对应的路径
     * @返回值 Future<Unit> - 返回异步调用的结果。
     */
    public func copyFileAsync(src: String, dest: String): Future<Unit>

    /**
     * 清空已有文件数据
     *
     * @参数 path 文件绝对路径
     * @返回值 File 清空后的文件对象
     * 备注：清空的 File 对象会默认打开，当使用结束后需要及时调用 close 函数关闭文件, 否则会造成资源泄露。
     */
    public func clearFile(path: String): File

    /**
     * 向path写入数据
     *
     * @参数 path 文件绝对路径
     * @参数 content 要写入文件中的内容
     */
    public func writeData(path: String, content: String): Unit

    /**
     * 向path写入数据
     *
     * @参数 path 文件绝对路径
     * @参数 content 要写入文件中的内容
     */
    public func writeData(path: String, content: Array<Byte>): Unit

    /**
     * 异步向path写入数据
     *
     * @参数 path 文件绝对路径
     * @参数 content 要写入文件中的内容
     * @返回值 Future<Unit> - 返回异步调用的结果。
     */
    public func writeDataAsync(path: String, content: String): Future<Unit> {
        return writeDataAsync(path, content.toArray())
    }

    /**
     * 异步向path写入数据
     *
     * @参数 path 文件绝对路径
     * @参数 content 要写入文件中的内容
     * @返回值 Future<Unit> - 返回异步调用的结果。
     */
    public func writeDataAsync(path: String, content: Array<Byte>): Future<Unit>

    /**
     * 判断path文件是否存在
     *
     * @参数 path 文件绝对路径
     * @返回值 Bool 文件是否存在
     */
    public func exist(path: String): Bool

    /**
     * 创建文件并写入数据。
     * 
     * @参数 path 文件绝对路径
     * @参数 data 要写入文件中的内容
     * 备注：创建新文件，如果此文件已存在，则会将其覆盖。该文件具备读写权限。将数据写入文件后，会关闭该文件。
     */
    public func writeNewFile(path: String, data: String): Unit

    /**
     * 创建文件并写入数据
     *
     * @参数 path 文件绝对路径
     * @参数 data 要写入文件中的内容
     * 备注：创建新文件，如果此文件已存在，则会将其覆盖。该文件具备读写权限。将数据写入文件后，会关闭该文件。
     */
    public func writeNewFile(path: String, data: Array<Byte>): Unit

    /**
     * 异步创建文件并写入数据
     *
     * @参数 path 文件绝对路径
     * @参数 data 要写入文件中的内容
     * @返回值 Future<Unit> - 返回异步调用的结果。
     */
    public func writeNewFileAsync(path: String, data: String): Future<Unit>

    /**
     * 异步创建文件并写入数据
     *
     * @参数 path 文件绝对路径
     * @参数 data 要写入文件中的内容
     * @返回值 Future<Unit> - 返回异步调用的结果。
     */
    public func writeNewFileAsync(path: String, data: Array<Byte>): Future<Unit>

    /**
     * 获取path的文件大小
     *
     * @参数 path 文件绝对路径
     * @返回值 Int64 文件大小
     */
    public func getFileSize(path: String): Int64 

    /**
     * 读取路径path的文件
     *
     * @参数 path 文件绝对路径
     * @返回值 Array<Byte> 文件内容数组数据
     */
    public func readFile(path: String): Array<Byte>

    /**
     * 读取路径path的文件
     *
     * @参数 path 文件绝对路径
     * @返回值 Future<Array<Byte>> 返回异步调用，封装的文件内容数组数据
     */
    public func readFileAsync(path: String): Future<Array<Byte>>

    /**
     * 创建文件夹
     *
     * @参数 path 文件夹绝对路径，只有是权限范围内的路径，可以生成
     * @参数 recursive 是否递归创建所有子文件夹
     */
    public func createFolder(path: String, recursive!: Bool = false): Unit

    /**
     * 判断文件夹是否存在
     *
     * @参数 path 文件夹绝对路径
     * @返回值 Bool 文件夹是否存在
     */
    public func existFolder(path: String): Bool
}
```

##### 1.2.2 示例
```cangjie
from std import fs.*
from std import sync.*
from gifdrawable4cj import gifutils.*

main (){
    let path: String = "test.json"
    let fileUtils: FileUtils = FileUtils.getInstance()
    let file: File = fileUtils.createFile(path)
    let flag: Bool = fileUtils.exist(path)
    if (flag) {
        println("Create file success")
        return 0
    }
    return 1
}
```

执行结果如下：

```shell
Create file success
```
#### 1.3 图片缩放类型枚举

##### 1.3.1 主要接口

```cangjie
/**
 * 图片缩放类型
 */
public enum ScaleType {
    | FIT_START
    | FIT_END
    | FIT_CENTER
    | CENTER
    | CENTER_CROP
    | FIT_XY
    | CENTER_INSIDE

    /**
     * 获取类型对应字符串
     *
     * @返回值 String 类型对应字符串
     */
    public func getTypeString(): String
}
```

##### 1.3.2 示例

```cangjie
from ini4cj import gifdrawable4cj.*

main (){
    var tmpType: ScaleType = ScaleType.FIT_START
    println(tmpType.getTypeString())
    if (tmpType.getTypeString() != "fix_start") {
        return -1
    }
    return 0
}
```

执行结果如下：

```cangjie
fix_start
```


#### 2 二进制数据解析器

#### 2.1 MD5计算

##### 2.1.1 主要接口

```cangjie
/**
 * MD5计算类
 */
public open class SparkMD5 {
    /**
     * 构造方法
     * 
     * @参数 buff 二进制字符串
     * @参数 length 字符串长度
     * @参数 hash 哈希码数组
     */
    public init(buff: String, length: Int64, hash: Array<Int64>)

    /**
     * 构造方法
     */
    public init() 
    
    /**
     * 追加字符串
     *
     * @参数 str 要追加的字符串
     * @返回值 SparkMD5 SparkMD5实例
     */
    public func append(str: String): SparkMD5

    /**
     * 追加一个二进制字符串
     *
     * @参数 contents 要追加的二进制字符串
     * @返回值 SparkMD5 SparkMD5实例
     */
    public func appendBinary(contents: String): SparkMD5

    /**
     * 完成增量计算，重新设定内部状态并返回结果
     *
     * @参数 raw true获取原始字符串，false获取十六进制字符串
     * @返回值 String 完成计算和设定后的字符串
     * 备注：本次不转测。
     */
    public func end(raw: Bool): String

    /**
     * 重置计算的内部状态
     *
     * @返回值 SparkMD5 SparkMD5实例
     */
    public func reset(): SparkMD5

    /**
     * 获取计算的内部状态
     *
     * @返回值 SparkMD5 SparkMD5实例
     */
    public func getState(): SparkMD5

    /**
     * 设置SparkMD5实例的参数
     *
     * @参数 state 另一个SparkMD5实例
     * @返回值 SparkMD5 SparkMD5实例
     */
    public func setState(state: SparkMD5): SparkMD5

    /**
     * 释放增量缓冲区和其他附加资源使用的内存。如果您计划再次使用该实例，请改用重置
     */
    public open func destroy(): Unit

    /**
     * 根据尾部完成最终计算
     *
     * @参数 tail tail尾部（将被修改）
     * @参数 length 剩余缓冲区的长度
     * 备注：本次不转测。
     */
    public func _finish(tail: Array<Int64>, length: Int64): Unit

    /**
     * 对字符串执行md5哈希
     *
     * @参数 str 要进行计算的字符串
     * @参数 raw true获取原始字符串，false获取十六进制字符串
     * @返回值 String 计算后的字符串
     * 备注：本次不转测。
     */
    public static func hashSparkMD5(str: String, raw: Bool): String

    /**
     * 对二进制字符串执行md5哈希
     *
     * @参数 content 二进制字符串
     * @参数 raw true获取原始字符串，false获取十六进制字符串
     * @返回值 String 计算后的字符串
     * 备注：本次不转测。
     */
    public static func hashBinary(content: String, raw: Bool): String
}

/**
 * MD5计算库封装类
 */
public class SparkMD5ArrayBuffer <: SparkMD5 {

    /**
     * 构造方法
     * 
     * @参数 buff 二进制字符串
     * @参数 length 字符串长度
     * @参数 hash 哈希码数组
     */
    public init(buff: Array<UInt8>, length: Int64, hash: Array<Int64>)

    /**
     * 构造方法
     */
    public init()

    /**
     * 追加数组缓冲区
     *
     * @参数 arr 要追加的数组
     * @返回值 SparkMD5ArrayBuffer SparkMD5ArrayBuffer实例
     */
    public func appendOfArrayBuffer(arr: Array<UInt8>): SparkMD5ArrayBuffer

    /**
     * 完成增量计算，重新设定内部状态并返回结果
     *
     * @参数 raw true获取原始字符串，false获取十六进制字符串
     * @返回值 String 执行计算和重新设定后的字符串
     * 备注：本次不转测。
     */
    public func endOfArrayBuffer(raw: Bool): String

    /**
     * 重置计算的内部状态
     *
     * @返回值 SparkMD5ArrayBuffer SparkMD5ArrayBuffer实例
     */
    public func resetOfArrayBuffer(): SparkMD5ArrayBuffer

    /**
     * 获取SparkMD5实例
     *
     * @返回值 SparkMD5 SparkMD5实例
     */
    public func getStateOfArrayBuffer(): SparkMD5

    /**
     * 设置SparkMD5实例
     *
     * @参数 state 另一个SparkMD5实例
     * @返回值 SparkMD5ArrayBuffer SparkMD5ArrayBuffer实例
     */
    public func setStateOfArrayBuffer(state: SparkMD5): SparkMD5ArrayBuffer

    /**
     * 释放增量缓冲区和其他附加资源使用的内存。如果您计划再次使用该实例，请改用重置
     */
    public override func destroy(): Unit

    /**
     * 对数组缓冲区执行md5哈希
     *
     * @参数 arr 数组缓冲区
     * @参数 raw true获取原始字符串，false获取十六进制字符串
     * @返回值 String 计算后的字符串
     * 备注：本次不转测。
     */
    public static func hashSparkMD5ArrayBuffer(arr: Array<UInt8>, raw: Bool): String
}
```

##### 2.2.2 示例

```cangjie
from std import fs.*
from std import sync.*
from ini4cj import gifdrawable4cj.*

main (){
    let hash: Array<Int32> = [1732584193, -271733879, -1732584194, 271733878]
    let sparkMD5: SparkMD5 = SparkMD5("20231121:", 9, hash)
    sparkMD5.appendBinary("123456789")
    let str: String = sparkMD5.buff
    println(str)
    if (str == "20231121:123456789" && sparkMD5.length == 18) {
        return 0
    }
    return -1
}
```

执行结果如下：

```shell
20231121:123456789
```