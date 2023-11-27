<div align="center">
<h1>gifdrawable4cj</h1>
</div>

<p align="center">
<img alt="" src="https://img.shields.io/badge/release--brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/build-pass-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/cjc-v0.45.2-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/cjcov-85.1%25-yellow" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/project-open-brightgreen" style="display: inline-block;" />
</p>

## 介绍

基于cangjie的GIF图像渲染库

### 特性

- 🚀 支持播放GIF图片

- 💪 支持控制GIF播放/暂停

- 🛠️ 支持调节GIF播放速率

- 🌍 支持设置显示大小和区域背景颜色

- 💡  支持不同的展示类型

## 软件架构

### 架构图

GIF图片内部结构图（主要部分）
<p align="center">
<img src="./doc/assets/gif_structure.png" width="60%" >
</p>

解析GIF图片流程图
<p align="center">
<img src="./doc/assets/framework.png" width="100%" >
</p>

### 源码目录

```shell
├── README.md              #整体介绍
├── doc                    #文档目录
│   ├── assets             #文档资源目录
│   └── feature_api.md     #API接口文档
├── src                    #源码目录
└── test                   #测试代码目录
```

### 接口说明

主要类和函数接口说明详见 [API](./doc/feature_api.md)


## 使用说明

### 编译构建

具体的编译过程：

拉取代码后执行命令
```shell
cjpm update
cjpm build
```

### 功能示例
#### GIF数据流解析 功能示例

功能示例描述: 
    读取数据流的一个字节, 按照指定的截取方式, 把该字节的8个bit分成多组, 每组分别表示一个新的数组, 按照顺序存入数组后返回

示例代码如下：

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

## 约束与限制
暂无

## 开源协议
Apache License 2.0 License

## 参与贡献

欢迎给我们提交PR，欢迎给我们提交Issue，欢迎参与任何形式的贡献。