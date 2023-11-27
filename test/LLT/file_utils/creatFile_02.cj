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

    return 0
}

//测试[文件不存在]：clearFile(path: String): File
func createFile01(): Int64 {
    let path: String = "testClearFile.json"
    let fileUtils: FileUtils = FileUtils.getInstance()

    var flag: Bool = fileUtils.exist(path)
    if (flag) {
        fileUtils.deleteFile(path)
    }

    let file: File = fileUtils.createFile(path)
    let str: String = "ceshi 20231121"
    let str2: String = "write bytes"

    fileUtils.writeData(path, str)
    fileUtils.writeData(path, str2.toArray())

    var len: Int64 = fileUtils.getFileSize(path)
    var num: Int64 = 0
    if (len <= 0) {
        num = 1
    }

    let arr: Array<Byte> = fileUtils.readFile(path)
    if (String.fromUtf8(arr) != (str + str2)) {
        num += 11
    }

    fileUtils.clearFile(path)
    len = fileUtils.getFileSize(path)
    if (len != 0) {
        num += 12
    }

    fileUtils.deleteFile(path)
    return num
}

//测试[文件不存在]：clearFile(path: String): File
func createFile02(): Int64 {
    let fileUtils: FileUtils = FileUtils()
    try {
        fileUtils.clearFile("test3.json")
    } catch (e: Exception){
        e.printStackTrace()
        return 0
    }
    return 2
}


//测试[文件不存在]：writeData(path: String, content: String | Array<Byte>)
func createFile03(): Int64 {
    let path: String = "test.json"
    let fileUtils: FileUtils = FileUtils.getInstance()
    //let file: File = fileUtils.createFile(path)

    if (fileUtils.exist(path)) {
        fileUtils.deleteFile(path)
    }

    let str: String = "ceshi 20231121"
    let str2: String = "write bytes"
    fileUtils.writeData(path, str)
    fileUtils.writeData(path, str2.toArray())

    var num: Int64 = 0
    if (!fileUtils.exist(path)) {
        return 3
    }
    return 0
}

//测试[文件存在]：writeDataAsync(path: String, content: String): Future<Unit>
func createFile04(): Int64 {
    let path: String = "testCreateFile04.json"
    let fileUtils: FileUtils = FileUtils.getInstance()

    var flag: Bool = fileUtils.exist(path)
    if (flag) {
        fileUtils.deleteFile(path)
    }

    let file: File = fileUtils.createFile(path)

    let res: Future<Unit> = fileUtils.writeDataAsync(path, "ceshi 20231121")
    res.get(1000*1000*1000)

    var len: Int64 = fileUtils.getFileSize(path)
    var num: Int64 = 0
    if (len <= 0) {
        num = 4
    }

    fileUtils.deleteFile(path)
    return num
}

//测试[异常-文件不存在]：exist(path: String): Bool
func createFile05(): Int64 {
    let path: String = "testExist.json"
    let fileUtils: FileUtils = FileUtils.getInstance()
    var flag: Bool = fileUtils.exist(path)
    if (!flag) {
        return 0
    }
    return 5
}



