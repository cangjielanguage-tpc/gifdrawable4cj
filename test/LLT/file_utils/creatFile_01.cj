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

//测试[文件不存在]：createFile(path: String): File
func createFile01(): Int64 {
    let path: String = "testCreateFile.json"
    let fileUtils: FileUtils = FileUtils.getInstance()
    let file: File = fileUtils.createFile(path)
    let flag: Bool = fileUtils.exist(path)
    //fileUtils.deleteFile(path)
    if (flag) {
        return 0
    }
    return 1
}

//测试[文件已经存在]：createFile(path: String): File
func createFile02(): Int64 {
    let path: String = "testCreateFile02.json"
    let fileUtils: FileUtils = FileUtils()
    try {
        let file: File = fileUtils.createFile(path)
        let file2: File = fileUtils.createFile(path)
        fileUtils.deleteFile(path)
    } catch (e: Exception){
        e.printStackTrace()
        return 0
    }
    return 2
}


//测试[文件已经存在]：copyFile(src: String, dest: String)
func createFile03(): Int64 {
    let path: String = "testCopyFile.json"
    let fileUtils: FileUtils = FileUtils.getInstance()
    let file: File = fileUtils.createFile(path)
    fileUtils.copyFile(path, "test2.json")

    var flag: Bool = fileUtils.exist("test2.json")
    var num: Int64 = 0
    if (!flag) {
        num = 3
    }
    fileUtils.deleteFile(path)
    fileUtils.deleteFile("test2.json")
    fileUtils.copyFile(path, "test2.json")

    return num
}

//测试[文件存在,但未关闭]：deleteFile(path: String)
func createFile04(): Int64 {
    let path: String = "testDeleteFile.json"
    let fileUtils: FileUtils = FileUtils.getInstance()

    var flag: Bool = fileUtils.exist(path)
    if (flag) {
        fileUtils.deleteFile(path)
    }

    let file: File = fileUtils.createFile(path)

    fileUtils.writeData(path, "ceshi 20231121")
    fileUtils.writeData(path, "write bytes".toArray())

    let arr: Array<Byte> = fileUtils.readFile(path)

    fileUtils.deleteFile(path)

    flag = fileUtils.exist(path)
    var num: Int64 = 0
    if (flag) {
        num = 4
    }
    file.close()
    fileUtils.deleteFile(path)

    return num
}

//测试[正常、异常]：copyFileAsync(src: String, dest: String): Future<Unit>
func createFile05(): Int64 {
    let path: String = "testCopyFileAsync.json"
    let fileUtils: FileUtils = FileUtils.getInstance()
    var flag: Bool = fileUtils.exist(path)
    if (flag) {
        fileUtils.deleteFile(path)
    }
    let file: File = fileUtils.createFile(path)

    let res: Future<Unit> = fileUtils.copyFileAsync(path, "test2.json")
    res.get(1000*1000*1000)
    flag = fileUtils.exist("test2.json")
    var num: Int64 = 0
    if (!flag) {
        num = 5
    }
    fileUtils.deleteFile(path)
    fileUtils.deleteFile("test2.json")


    let res2: Future<Unit> = fileUtils.copyFileAsync(path, "test2.json")
    res2.get(1000)

    flag = fileUtils.exist("test2.json")
    if (flag) {
        num = 51
    }

    return num
}



