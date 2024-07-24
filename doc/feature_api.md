
## GIF图像渲染库

### 介绍
基于cangjie的GIF图像渲染库，支持播放GIF图片，支持控制GIF播放/暂停，支持调节GIF播放速率，支持设置显示大小和区域背景颜色，支持不同的展示类型

### 1 GIF解码器

#### 1.1 gif数据流解析

##### 1.1.1 流结构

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

##### 1.1.1 数据流解析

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
     * @返回值 func (UInt8TypedArray, Schema, Schema) -> Array<UInt8> 方法类型
     *          参数 UInt8TypedArray 数据流封装实例
     *          参数 Schema 当前正在解析的Schema实例
     *          参数 Schema 上次解析的Schema实例
     *          返回值 Array<UInt8> 读取的分组数据
     */
    public func readArray(byteSize: Int64, totalFunc: (UInt8TypedArray, Schema, Schema) -> Int64) {
        func readArrayR(stream: UInt8TypedArray, result: Schema, parent: Schema): Array<UInt8>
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

#### 1.2 文件工具类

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
     * @异常 FSException：如果进行操作时文件不存在、文件的父目录不存在，或其他原因导致无法打开文件，则抛异常。
     * @异常 IllegalArgumentException：如果文件路径为空字符串或包含空字符，则抛出异常。
     * 备注：创建的 File 对象会默认打开对应的文件，当使用结束后需要及时调用 close 函数关闭文件, 否则会造成资源泄露。
     */
    public func createFile(path: String): File

    /**
     * 新建文件.
     * 以读写方式打开文件，如果文件不存在，创建具备读写权限的文件。
     *
     * @参数 path 文件绝对路径及文件名
     * @返回值 Int32 文件描述符。
     * @异常 FSException：如果进行操作时文件不存在、文件的父目录不存在，或其他原因导致无法打开文件，则抛异常。
     * @异常 IllegalArgumentException：如果文件路径为空字符串或包含空字符，则抛出异常。
     * 备注：创建的 File 对象会默认打开对应的文件，当使用结束后需要及时调用 close 函数关闭文件, 否则会造成资源泄露。
     */
    public func createFileToID(path: String): Int32

    /**     * 删除文件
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
     * @异常 FSException：如果文件不存在，则将引发异常。
     * @异常 IllegalArgumentException：如果文件路径为空字符串或包含空字符，则抛出异常。
     * 备注：清空的 File 对象会默认打开，当使用结束后需要及时调用 close 函数关闭文件, 否则会造成资源泄露。
     */
    public func clearFile(path: String): File

    /**
     * 清空已有文件数据
     *
     * @参数 path 文件绝对路径
     * @返回值 Int32 文件描述符。
     * @异常 FSException：如果文件不存在，则将引发异常。
     * @异常 IllegalArgumentException：如果文件路径为空字符串或包含空字符，则抛出异常。
     * 备注：清空的 File 对象会默认打开，当使用结束后需要及时调用 close 函数关闭文件, 否则会造成资源泄露。
     */
    public func clearFileToID(path: String): Int32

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

#### 1.3 图片缩放类型枚举

```cangjie
/**
 * 图片缩放类型
 */
public enum ScaleType {
    | FIT_START      // 0 - 图像位于用户设置组件左上角显示，图像会缩放至全部展示
    | FIT_END        // 1 - 图像位于用户设置组件右下角显示，图像会缩放至全部展示
    | FIT_CENTER     // 2 - 图像位于用户设置组件居中显示，图像会缩放至全部展示
    | CENTER         // 3 - 图像绝对居中显示，不缩放
    | CENTER_CROP    // 4 - 小端，缩放至组件大小，大端裁剪超出位置
    | FIT_XY         // 5 - 图像拉伸至组件大小
    | CENTER_INSIDE  // 6 - 如果图像大于组件则缩放执行FIT_CENTER,如果图像小于组件 则居中执行CENTER

    /**
     * 获取类型对应字符串
     *
     * @返回值 String 类型对应字符串
     */
    public func getTypeString(): String
}
```

#### 1.4 lzw解压缩算法

```cangjie
/**
 * LZW算法
 *
 * @参数 minCodeSize 最小编解码长度
 * @参数 data 要编解码的字符串
 * @参数 pixelCount 图片帧数量
 * @返回值 Array<UInt8> 计算后的字符串
 */
public func lzw(minCodeSize: UInt8, data: Array<UInt8>, pixelCount: Int64): Array<UInt8>
```

#### 1.5 gif帧数据

```cangjie
/**
 * GIF帧结构
 */
public class GIFFrame {
    /**
     * 存储GIF帧的宽度、高度、上边距和左边距
     */
    public var dims: Dims

    /**
     * 当前GIF帧指向的颜色数组 3个连续值表示一个颜色
     */
    public var colorTable: Array<UInt8>

    /**
     * 从当前帧到下一帧的间隔持续时间
     */
    public var delay: Int32

    /**
     * 当前帧的绘制要求
     * 0 - 保留参数
     * 1 - 在上一帧中绘制此帧
     * 2 - 恢复画布背景
     * 3 - 在绘制当前图像之前，将画布恢复到以前的状态
     */
    public var disposalType: Int32

    /**
     * 颜色转换后的补片信息 用于绘制
     */
    public var patch: Array<UInt8>

    /**
     * 由patch生成的pixelmap图像，PixelMap
     */
    public var drawPixelMap: ?PixelMap = None

    /**
     * 当前帧每个像素的颜色表查找索引
     */
    public var pixels: Array<UInt8>

    /**
     * 透明度的可选颜色索引
     */
    public var transparentIndex: Int32

    /**
     * 返回当前帧的信息
     * 
     * @返回值 String 当前帧信息的字符串形式
     */
    public func toString(): String 
}

/**
 * GIF帧位置数据结构
 */
public class Dims {
    /**
     * GIF帧的宽度
     */
    public var width: Int32

    /**
     * GIF帧的高度
     */
    public var height: Int32

    /**
     * GIF帧的上边距
     */
    public var top: Int32

    /**
     * GIF帧的左边距
     */
    public var left: Int32

    /**
     * 构造方法
     */
    public init()

    /**
     * 构造方法
     * 
     * @参数 width GIF帧的宽度
     * @参数 height GIF帧的高度
     * @参数 top GIF帧的上边距
     * @参数 left GIF帧的左边距
     */
    public init(width!: Int32, height!: Int32, top!: Int32, left!: Int32)

    /**
     * 返回当前帧的宽度、高度、上边距和左边距
     * 
     * @返回值 String 当前帧信息的字符串形式
     */
    public func toString(): String
}
```

#### 1.6 提取gif帧数据

##### 1.6.1 deinterlace 像素数组的宽度裁剪

```
/**
 * 根据像素数组的宽度裁剪，总长度不变，并根据特殊要求改变排列顺序
 *
 * @参数 pixels 要裁剪的像素数组
 * @参数 width 像素数组宽度
 *
 * @返回值 Array<UInt8> 修改后的数据
 */
public func deinterlace(pixels: Array<UInt8>, width: Int64): Array<UInt8> 
```

##### 1.6.2 解压缩帧

```
/**
 * 数据流解析成Schema对象
 * 
 * @参数 byteData 要解析的数据流
 * @返回值 Schema 解析生成的Schema对象
 */
public func parseGIF(byteData: Array<UInt8>): Schema 

/**
 * 根据颜色表生成可绘制的数据流
 * 
 * @参数 image GIFFrame对象
 * @参数 flagSwapRB 生成可绘制数据流时，是否需要交换R和B
 * @返回值 Array<UInt8> 颜色转换后的数据流方法
 */
public func generatePatch(image: GIFFrame): Array<UInt8>

/**
 * 解析Schema对象, 生成GIFFrame对象
 *
 * @参数 gceSchema Schema对象, 图形控制扩展块结构
 * @参数 imageSchema Schema对象, 图形描绘块结构
 * @参数 gct 颜色表
 * @参数 buildImagePatch 是否根据颜色表生成可绘制的数据流
 * @返回值 GIFFrame GIFFrame对象
 */
public func decompressFrame(gceSchema: Schema, imageSchema: Schema, gct: Array<UInt8>, buildImagePatch: Bool): GIFFrame 

/**
 * 解析Schema对象, 生成GIFFrame对象数组
 *
 * @参数 parsedGif Schema对象, 包含所有GIF块结构
 * @参数 buildImagePatchs 是否根据颜色表生成可绘制的数据流, 包括全局颜色表和各个局部颜色表
 * @返回值 Array<GIFFrame> GIFFrame对象数组
 */
public func decompressFrames(parsedGif: GIFSchema, buildImagePatches: Bool): Array<GIFFrame>

```

#### 1.7 帧处理类型

```cangjie
public enum FrameDisposalType {
    | DISPOSE_Nothing           // 0 - 没有指定处置。解码器不需要采取任何动作。
    | DISPOSE_NotResolve        // 1 - 不处置图形，把图形从当前位置移去  //请勿丢弃。图形要留在原处。
    | DISPOSE_RestoreBackground // 2 - 还原为背景色。图形所使用的区域必须恢复为背景色。
    | DISPOSE_PreviousStatus    // 3 - 恢复为上一个
}
```
 
### 2 二进制数据解析器

#### 2.1 MD5计算

##### 2.1.1 SparkMD5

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
    public init(buff: String, length: UInt64, hash: Array<Int32>)

    /**
     * 构造方法
     */
    public init() 
    
    /**
     * 获取或设置SparkMD5的buff数据。
     */
    public mut prop buff: String
    
    /**
     * 获取或设置SparkMD5的长度。
     */
    public mut prop length: UInt64
    
    /**
     * 获取或设置SparkMD5的哈希数据。
     */
    public mut prop hash: Array<Int32>
    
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
     */
    public func _finish(tail: Array<Int32>, len: UInt64): Unit

    /**
     * 对字符串执行md5哈希
     *
     * @参数 str 要进行计算的字符串
     * @参数 raw true获取原始字符串，false获取十六进制字符串
     * @返回值 String 计算后的字符串
     */
    public static func hashSparkMD5(str: String, raw: Bool): String

    /**
     * 对二进制字符串执行md5哈希
     *
     * @参数 content 二进制字符串
     * @参数 raw true获取原始字符串，false获取十六进制字符串
     * @返回值 String 计算后的字符串
     */
    public static func hashBinary(content: String, raw: Bool): String
}
```

##### 2.1.2 SparkMD5ArrayBuffer

```cangjie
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
    public init(buff: Array<UInt8>, length: UInt64, hash: Array<Int32>)

    /**
     * 构造方法
     */
    public init()
    
    /**
     * 获取或设置SparkMD5ArrayBuffer的buffer数据。
     */
    public mut prop buffer: Array<UInt8>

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
     */
    public static func hashSparkMD5ArrayBuffer(arr: Array<UInt8>, raw: Bool): String
}
```


#### 2.2 Schema结构及其子结构

##### 2.2.1 Schema

```cangjie
public open class Schema <: ToString {
    /**
     * 构造方法
     */
    public init()

    /**
     * 将实例转换为字符串并返回。
     * 
     * @返回值 String - 转换后的字符串。
     */
    public open func toString(): String

    /**
     * 根据当前架构的实际类型中的数据处理方法解析gif的二进制流中的数据。
     * 
     * @参数 mStream 要解析的GIF图片数据流封装实例
     * @参数 result 当前解析的Schema对象
     * @参数 parent 上次解析的Schema对象
     */
    public open func parse(mStream: UInt8TypedArray, result: Schema, parent: Schema): Unit
    
    /**
     * 获取当前Schema子类型对应的常量
     *
     * @返回值 Int8 与子类型对应的常量
     */
    public open func getTypeCode(): Int8
}
```

##### 2.2.2 GIFSchema

```cangjie
public class GIFSchema <: Schema {
    /**
     * 构造方法
     */
    public init()
    
    /**
     * 获取GIFSchema的帧。
     */
    public prop frames: Array<Schema>

    /**
     * 获取GIFSchema的gct数据。
     */
    public prop gct: Array<UInt8>

    /**
     * 将实例转换为字符串并返回。
     * 
     * @返回值 String - 转换后的字符串。
     */
    public func toString(): String 

    /**
     * 根据当前架构的实际类型中的数据处理方法解析gif的二进制流中的数据。
     * 
     * @参数 mStream 要解析的GIF图片数据流封装实例
     * @参数 result 当前解析的Schema对象
     * @参数 parent 上次解析的Schema对象
     */
    public func parse(mStream: UInt8TypedArray, result: Schema, parent: Schema): Unit

    /**
     * 获取当前Schema子类型对应的常量
     *
     * @返回值 Int8 与子类型对应的常量
     */
    public func getTypeCode(): Int8 
}

```

##### 2.2.3 ImageSchema

```cangjie
public class ImageSchema <: Schema {
    /**
     * 构造方法
     */
    public init()
    
    /**
     * 获取ImageSchema的data_blocks数据。
     */
    public prop data_blocks: Array<UInt8>
    
    /**
     * 获取ImageSchema的gct数据。
     */
    public prop lct: Array<UInt8>

    /**
     * 将实例转换为字符串并返回。
     * 
     * @返回值 String - 转换后的字符串。
     */
    public func toString(): String 

    /**
     * 根据当前架构的实际类型中的数据处理方法解析gif的二进制流中的数据。
     * 
     * @参数 mStream 要解析的GIF图片数据流封装实例
     * @参数 result 当前解析的Schema对象
     * @参数 parent 上次解析的Schema对象
     */
    public func parse(mStream: UInt8TypedArray, result: Schema, parent: Schema): Unit

    /**
     * 获取当前Schema子类型对应的常量
     *
     * @返回值 Int8 与子类型对应的常量
     */
    public func getTypeCode(): Int8 
}

```

#### 2.3 Schema数据解析

```
/**
 * 解析gif的二进制流中的数据，封装成Schema结构。解析数据流，配合循环解析方法使用。
 * 
 * @参数 stream 要解析的GIF图片数据流封装实例
 * @参数 loops  代表循环处理流中数据时，Schema中5个子类数据处理流程的处理排序方式。
 * @参数 result 当前解析的Schema对象
 * @参数 par 上次解析的Schema对象
 * @返回值 Schema 解析gif的二进制流中的数据，封装成Schema结构。
 */
public func parse(stream: UInt8TypedArray, loops: Array<UInt8>, result: Schema, par: Schema): Schema

/**
 * 解析gif的二进制流中的数据，封装成Schema结构。解析数据流, 配合循环解析方法使用。
 * 
 * @参数 stream 要解析的GIF图片数据流封装实例
 * @参数 schema 根据当前Schema的实际类型中的数据处理流程，处理gif的二进制流中的数据。
 * @参数 result 当前解析的Schema对象
 * @参数 par 上次解析的Schema对象
 * @返回值 Schema 解析gif的二进制流中的数据，封装成Schema结构。
 */
public func parse(stream: UInt8TypedArray, schema: Schema, result: Schema, par: Schema): Schema 

/**
 * 解析gif的二进制流中的数据，封装成Schema结构。解析数据流, 配合循环解析方法使用。
 * 
 * @参数 stream 要解析的GIF图片数据流封装实例
 * @参数 schema 颜色表读取方法
 *          UInt8TypedArray 要解析的GIF图片数据流封装实例
 *          Schema 当前解析的Schema对象
 *          Schema 上次解析的Schema对象
 *          Array<UInt8> 颜色表(全局/局部)
 * @参数 res 当前解析的Schema对象
 * @参数 par 上次解析的Schema对象
 * @返回值 Schema 解析gif的二进制流中的数据，封装成Schema结构。
 */
public func parse(stream: UInt8TypedArray, schema: (UInt8TypedArray, Schema, Schema) -> Array<UInt8>, res: Schema, par: Schema): Schema

/**
 * 解析条件判断, 判断是否以Schema数据处理流程，处理gif的二进制流中的数据。
 * 
 * @参数 schema 按照此Schema中逻辑处理流中数据，并封装成此Schema类型
 * @参数 continueFunc 判断是否按照当前Schema中处理逻辑处理流中数据。
 *          UInt8TypedArray 要解析的GIF图片数据流封装实例
 *          Bool 是否继续执行
 * @返回值 (UInt8TypedArray, Schema, Schema) -> Array<Schema> 循环解析方法
 *          UInt8TypedArray 要解析的GIF图片数据流封装实例
 *          Schema 当前解析的Schema对象
 *          Schema 上次解析的Schema对象
 */
public func conditional(schema: Schema, conditionFunc: (UInt8TypedArray) -> Bool): (UInt8TypedArray, Schema, Schema) -> Unit

/**
 * 解析条件判断, 判断是否以Schema数据处理流程，处理gif的二进制流中的数据。
 * 
 * @参数 schema 按照此Schema中逻辑处理流中数据，并封装成此Schema类型
 * @参数 continueFunc 判断是否按照当前Schema中处理逻辑处理流中数据
 *          UInt8TypedArray 要解析的GIF图片数据流封装实例
 *          Schema 当前解析的Schema对象
 *          Schema 上次解析的Schema对象
 *          Bool 是否继续执行
 * @返回值 (UInt8TypedArray, Schema, Schema) -> Array<Schema> 循环解析方法
 *          UInt8TypedArray 要解析的GIF图片数据流封装实例
 *          Schema 当前解析的Schema对象
 *          Schema 上次解析的Schema对象
 */
public func conditional(schema: Schema, conditionFunc: (UInt8TypedArray, Schema, Schema) -> Bool): (UInt8TypedArray, Schema, Schema) -> Unit


/**
 * 解析条件判断, 判断是否以Schema数据处理流程，处理gif的二进制流中的数据。
 * 
 * @参数 gct 获取全局/局部颜色表方法
 *          UInt8TypedArray 要解析的GIF图片数据流封装实例
 *          Schema 当前解析的Schema对象
 *          Schema 上次解析的Schema对象
 *          Array<UInt8> 全局颜色表数据
 * @参数 continueFunc 判断是否处理流中数据
 *          Schema Schema对象
 *          Bool 是否处理
 * @参数 isImage 是否是ImageSchema调用的的此函数
 * @返回值 (UInt8TypedArray, Schema, Schema) -> Array<Schema> 循环解析方法
 *          UInt8TypedArray 要解析的GIF图片数据流封装实例
 *          Schema 当前解析的Schema对象
 *          Schema 上次解析的Schema对象
 */
public func conditional(gct: (UInt8TypedArray, Schema, Schema) -> Array<UInt8>, conditionFunc: (Schema) -> Bool, isImage!: Bool = false): (UInt8TypedArray, Schema, Schema) -> Unit 

/**
 * 以Schema中5个子类数据处理流程，循环处理gif的二进制流中的数据。
 * 
 * @参数 schema 代表循环处理流中数据时，Schema中5个子类数据处理流程的处理排序方式。
 * @参数 continueFunc 判断是否继续循环处理流中数据，避免无限循环。 返回true继续循环解析, 返回false循环解析结束
 *          UInt8TypedArray 要解析的GIF图片数据流封装实例
 *          Bool 是否继续循环
 * @返回值 (UInt8TypedArray, Schema, Schema) -> Array<Schema> 循环解析方法
 *          UInt8TypedArray 要解析的GIF图片数据流封装实例
 *          Schema 当前解析的Schema对象
 */
public func loop(schema: Array<UInt8>, continueFunc: (UInt8TypedArray) -> Bool): (UInt8TypedArray, Schema) -> Unit
```


### 3 提取gif帧数据

#### 3.1 动图数据流解码为gif帧数组

```cangjie
public func parseBufferToFrame(arraybuffer: Array<UInt8>, patchRule: ?(Array<GIFFrame>) -> Array<GIFFrame>): Array<GIFFrame>
```

#### 3.2 gif帧中数据处理转换

```cangjie
/**
 * GIFFrame重组方法, 根据颜色表和其索引生成数据流
 * 
 * @参数 frames GIFFrame帧对象数组
 * @参数 patchFrame 根据颜色表生成可绘制的数据流方法
 *          GIFFrame 当前帧对象
 *          Array<UInt8> 帧对象转换的数据流
 * @返回值 Array<GIFFrame> 重组后的GIFFrame帧对象数组
 */
public func prePatchGIF(frames: Array<GIFFrame>, patchFrame: ?((GIFFrame) -> Array<UInt8>)): Array<GIFFrame>
```

#### 3.3 文件加载，读成数据流

```cangjie
public class ResourceLoader {
    /**
     * 读取路径path的文件
     *
     * @参数 path 文件绝对路径
     * @返回值 Array<Byte> 文件内容数组数据
     */
    public static func loadRawFile(filename: String): Array<UInt8>

    /**
     * 读取路径path的文件
     *
     * @参数 path 文件绝对路径
     * @返回值 Future<Array<Byte>> 返回异步调用，封装的文件内容数组数据
     */
    public static func loadString(path: String): Future<Array<Byte>>
    
    /**
     * 用户获取指定资源ID对应的媒体文件内容，返回字节数组。
     *
     * @参数 resId 资源ID值/文件句柄id
     * @返回值 Array<UInt8> 资源ID值对应的媒体文件内容
     */
    public static func loadMedia(resId: UInt32, context: Option<AbilityContext>): Array<UInt8>
    
    /**
     * 下载任务的处理
     * @参数 model 下载所需得数据源
     * @参数 context 下载所需上下文
     * @参数 onCompleteFunction 成功回调
     * @参数 onErrorFunction 失败回调
     */
    public static func downloadDataWithContext(model: Model, context: Option<AbilityContext>,
                    onCompleteFunction: (Array<Byte>) -> Unit, onErrorFunction: (String) -> Unit): Unit
    
    
    /**
     * 关闭下载任务得事件监听
     *
     * @参数 task 下载任务句柄
     */
    public static func setTaskOff(loadTask: Task): Unit
}
```

#### 3.4 下载任务所需的数据源

```cangjie
//下载任务所需的数据源
public class Model {
    //下载任务数据源路径
    public var url: String = ""
    //下载任务进度回调函数  [0%,100%]
    public var progressCallBack: ?((String) -> Unit) = None

    /**
     * 构造方法
     */  
    public init(){}

    /**
     * 构造方法
     * 
     * @参数 url 下载任务数据源路径
     * @参数 progressCallBack 下载任务进度回调函数
     */    
    public init(url: String, progressCallBack!: Option<(String) -> Unit> = None)
}
```


### 4 动图播放

#### 4.1 GIFComponent 自定义组件

```cangjie
/**
 * 自定义GIF渲染组件构造器
 *
 * @参数 model gif绘制组件用户属性设置
 * @参数 autoPlay 是否自动播放
 * @参数 resetGif 重置GIF播放，每次取反都能生效
 */
GIFComponent(model: ControllerOptions, autoPlay: Bool, resetGif: Bool)
```

#### 4.2 ControllerOptions自定义组件配置

```cangjie
public class ControllerOptions {


    /**
     * 构造方法
     */  
    public init() {}

    /**
     * 加载一个 buffer 数据，展示 GIF
     *
     * @参数 buffer 要加载的 buffer 数据
     * @参数 readyRender 渲染前准备工作完成的回调函数
     */
    public func loadBuffer(buffer: Array<UInt8>, readyRender: (err: Option<String>) -> Unit): Unit

    /**
     * 判断是否开启硬解码能力
     *
     * @返回值 Bool 判断是否开启硬解码能力，如果已开启，返回true。
     */
    public func getOpenHardware(): Bool

    /**
     * 设置开启或者关闭硬解码能力
     *
     * @参数 open 设置开启或者关闭硬解码能力
     * @返回值 ControllerOptions 自定义组件配置
     */
    public func setOpenHardware(open: Bool): ControllerOptions

    /**
     * 获取所有解析图像数据帧
     *
     * @返回值 Array<GIFFrame> 返回所有解析图像数据帧
     */
    public func getFrames(): Array<GIFFrame>

    /**
     * 设置解析图像数据帧集合
     *
     * @参数 images 要设置的解析图像数据帧集合
     * @返回值 ControllerOptions 自定义组件配置
     */
    public func setFrames(images: Option<Array<GIFFrame>>): ControllerOptions

    /**
     * 获取循环结束最后一帧的回调方法
     *
     * @返回值 (Option<Int64>) -> Unit, 循环结束最后一帧的回调方法
     */
    public func getLoopFinish(): (Option<Int64>) -> Unit

    /**
     * 设置循环结束最后一帧的回调方法
     *
     * @参数 fn 要设置的循环结束最后一帧的回调方法
     * @返回值 ControllerOptions 自定义组件配置
     */
    public func setLoopFinish(fn: (Option<Int64>) -> Unit): ControllerOptions

    /**
     * 获取帧回调方法
     *
     * @返回值 (Option<Int64>) -> Unit, 帧回调方法
     */
    public func getPositionFinish(): (Option<Int64>) -> Unit

    /**
     * 设置帧位置和回调方法
     *
     * @参数 position 帧位置
     * @参数 fn 回调方法
     * @返回值 ControllerOptions 自定义组件配置
     */
    public func setPositionFinish(position: Int64, fn: (Option<Int64>) -> Unit): ControllerOptions

    /**
     * 获取帧位置
     *
     * @返回值 Int64 帧位置
     */
    public func getPosition(): Int64

    /**
     * 设置组件展示类型
     *
     * @参数 scaletype 要设置的组件展示类型
     * @返回值 ControllerOptions 自定义组件配置
     */
    public func setScaleType(scaletype: ScaleType): ControllerOptions

    /**
     * 获取用户设置组件展示类型
     *
     * @返回值 ScaleType 返回用户设置的组件展示类型
     */
    public func getScaleType(): ScaleType

    /**
     * 设置播放速率
     *
     * @参数 speed 播放速率
     * @返回值 ControllerOptions 自定义组件配置
     */
    public func setSpeedFactor(speed: Int32): ControllerOptions

    /**
     * 获取当前播放速率
     *
     * @返回值 Int32 当前播放速率
     */
    public func getSpeedFactor(): Int32

    /**
     * 设置显示GIF某一静态帧
     *
     * @参数 gifPosition 显示GIF第 gifPosition 静态帧
     */
    public func setSeekTo(gifPosition: Int64): Unit

    /**
     * 获取当前播放某一静态帧
     *
     * @返回值 Int32 当前播放的静态帧数值
     */
    public func getSeekTo(): Int64

    /**
     * 销毁当前配置
     */
    public func destroy(): Unit

}
```

### 5 其他接口

#### 介绍
这些接口在内部流程中使用, 无需调用者操作, 也有可能随迭代修改其实现，请按需谨慎使用。

#### 接口

##### encodeURIComponent

```cangjie
/**
 * 使用特定的字符集将字符串转换为application/x-www -form-urlencoded格式。
 * 只支持UTF-8字符集。
 *
 * @参数 src 要编码的字符串。
 * @返回值 String 返回编码后的字符串。
 */
public func encodeURIComponent(src: String): String
```

##### class UnescapeBuffer

```cangjie
/**
 * 安全快速解码 uri
 */
public class UnescapeBuffer {
    /**
     * 一个安全，快速的替代解决方案解码 uri 组件。
     *
     * @参数 src 要解码的字符串
     * @参数 decodeSpaces Bool 数据类型, 解码空间
     * @返回值 Array<UInt32> 解码后返回的数组
     */
    public static func unescapeBuffer(s: String, decodeSpaces: Bool): Array<UInt32>
}
```

### 6 示例

```cangjie
from std import fs.*
from std import sync.*
from gifdrawable4cj import gifdrawable4cj.*

main (){
    let filename: String = "./dengdaitu.gif"
    let byteData: Array<UInt8> = ResourceLoader.loadRawFile(filename)

    let gifs: Array<GIFFrame> = parseBufferToFrame(byteData, None)
    println("gifs.size = ${gifs.size}")

    return 0
}
```

执行结果如下：

```shell
gifs.size = 24
```
