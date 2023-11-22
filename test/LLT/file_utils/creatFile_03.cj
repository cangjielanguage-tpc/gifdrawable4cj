// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from std import fs.*
from std import sync.*
from gifdrawable4cj import gifutils.*

main (){

    var sum: Int64 = createFile01()
    if (sum != 0) {
        println(sum)
        return sum
    }

    sum = createFile02()
    if (sum != 0) {
        println(sum)
        return sum
    }

    sum = createFile03()
    if (sum != 0) {
        println(sum)
        return sum
    }

    sum = createFile04()
    if (sum != 0) {
        println(sum)
        return sum
    }
    sum = createFile05()
    if (sum != 0) {
        println(sum)
        return sum
    }

    sum = createFile06()
    if (sum != 0) {
        println(sum)
        return sum
    }
    sum = createFile07()
    if (sum != 0) {
        println(sum)
        return sum
    }

    return 0
}

//测试[文件不存在]：writeNewFile(path: String, data: String | Array<Byte>)
func createFile01(): Int64 {
    let path: String = "testWriteNewFile.json"
    let fileUtils: FileUtils = FileUtils.getInstance()
    fileUtils.writeNewFile(path, "123456789")

    var len: Int64 = fileUtils.getFileSize(path)
    var num: Int64 = 0
    if (len <= 0) {
        num = 1
    }

    let res: Future<Unit> = fileUtils.writeNewFileAsync(path, "123456789")
    len = fileUtils.getFileSize(path)
    if (len <= 0) {
        num = 11
    }
    fileUtils.deleteFile(path)

    return 0
}

//测试[文件不存在]：getFileSize(path: String): Int64
func createFile02(): Int64 {
    let path: String = "test.json"
    let fileUtils: FileUtils = FileUtils()
    var len: Int64 = fileUtils.getFileSize(path)
    if (len < 0) {
        return 0
    }
    return 2
}


//测试[文件不存在]：readFile(path: String): Array<Byte>
func createFile03(): Int64 {
    let path: String = "test031.json"
    let fileUtils: FileUtils = FileUtils.getInstance()

    if (fileUtils.exist(path)) {
        fileUtils.deleteFile(path)
    }

    let arr: Array<Byte> = fileUtils.readFile(path)
    println(arr)
    println(String.fromUtf8(arr))
    if (arr.size != 0) {
        return 3
    }

    let res: Future<Array<Byte>> = fileUtils.readFileAsync(path)
    let arr2: Array<Byte> = res.get(1000) ?? Array<Byte>()
    if (arr2.size != 0) {
        return 31
    }
    return 0
}

//测试[不递归创建]：createFolder(path: String, recursive!: Bool = false): Unit
func createFile04(): Int64 {
    let path: String = "test4"
    let fileUtils: FileUtils = FileUtils.getInstance()
    fileUtils.createFolder(path, recursive: false)

    var flag: Bool = Directory.exists(path)
    var num: Int64 = 0
    if (!flag) {
        num = 4
    }

    Directory.delete(path)
    return num
}

//测试[递归创建]：createFolder(path: String, recursive!: Bool = false): Unit
func createFile05(): Int64 {
    let path: String = "test2/test3"
    let fileUtils: FileUtils = FileUtils.getInstance()
    fileUtils.createFolder(path, recursive: true)

    var flag: Bool = Directory.exists("test2")
    var num: Int64 = 0
    if (!flag) {
        num = 5
    }
    flag = Directory.exists(path)
    if (!flag) {
        num += 51
    }
    Directory.delete(path, recursive: true)
    return num
}

//测试[异常]：createFolder(path: String, recursive!: Bool = false): Unit
func createFile06(): Int64 {
    let path: String = "test06"
    let fileUtils: FileUtils = FileUtils.getInstance()
    fileUtils.createFolder(path, recursive: false)

    var flag: Bool = Directory.exists(path)
    var num: Int64 = 0
    if (!flag) {
        num = 6
    }

    fileUtils.createFolder(path, recursive: false)
    Directory.delete(path, recursive: false)
    return num
}

//测试[异常-路径不存在]：existFolder(path: String): Bool
func createFile07(): Int64 {
    let path: String = ""
    let fileUtils: FileUtils = FileUtils.getInstance()
    let flag: Bool = fileUtils.existFolder(path)
    if (flag) {
        return 7
    }
    return 0
}



