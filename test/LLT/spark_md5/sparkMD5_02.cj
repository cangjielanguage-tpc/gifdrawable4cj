// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from std import fs.*
from std import sync.*
from gifdrawable4cj import sparkmd5.*

main (){

    var sum: Int64 = tesSparkMD5_01()
    if (sum != 0) {
        println(sum)
        return sum
    }
    sum = tesSparkMD5_02()
    if (sum != 0) {
        println(sum)
        return sum
    }

    sum = tesSparkMD5_03()
    if (sum != 0) {
        println(sum)
        return sum
    }
    //sum = tesSparkMD5_04()
    //if (sum != 0) {
    //    println(sum)
    //    return sum
    //}

    sum = tesSparkMD5_05()
    if (sum != 0) {
        println(sum)
        return sum
    }

    return 0
}

//测试[]：getState(): SparkMD5
func tesSparkMD5_01(): Int64 {
    let hash: Array<Int32> = [1732584193, -271733879, -1732584194, 271733878]
    let sparkMD5: SparkMD5 = SparkMD5("20231121:", 9, hash)
    sparkMD5.append("123456789")

    let sparkMD5_2: SparkMD5 = sparkMD5.getState()
    if (sparkMD5_2.buff == sparkMD5.buff && sparkMD5_2.length == sparkMD5.length && sparkMD5_2.hash == sparkMD5.hash) {
        return 0
    }
    return 1
}

//测试[文件已经存在]：setState(state: SparkMD5): SparkMD5
func tesSparkMD5_02(): Int64 {
    let hash: Array<Int32> = [1732584193, -271733879, -1732584194, 271733878]
    let sparkMD5: SparkMD5 = SparkMD5("20231121:", 9, hash)
    sparkMD5.appendBinary("123456789")

    let sparkMD5_2: SparkMD5 = SparkMD5()
    sparkMD5_2.setState(sparkMD5)
    if (sparkMD5_2.buff == sparkMD5.buff && sparkMD5_2.length == sparkMD5.length && sparkMD5_2.hash == sparkMD5.hash) {
        return 0
    }
    return 2
}


//测试[文件已经存在]：destroy(): Unit
func tesSparkMD5_03(): Int64 {
    let hash: Array<Int32> = [1732584193, -271733879, -1732584194, 271733878]
    let sparkMD5: SparkMD5 = SparkMD5("20231121:", 9, hash)
    sparkMD5.appendBinary("123456789")

    sparkMD5.destroy()
    if (sparkMD5.buff.isEmpty() && sparkMD5.length == 0 && sparkMD5.hash.size == 0) {
        return 0
    }
    return 3
}

//测试[文件存在,但未关闭]：hashSparkMD5(str: String, raw: Bool): String
func tesSparkMD5_04(): Int64 {
    let str: String = "vmawpeokg[pawe76aw6"
    let res: String = SparkMD5.hashSparkMD5(str, true)
    println(res)
    println(str == res)

    return 0
}

//测试[正常、异常]：hashSparkMD5(str: String, raw: Bool): String
func tesSparkMD5_05(): Int64 {
    let str: String = "vmawpeokg[pawe76aw6"
    let res: String = SparkMD5.hashSparkMD5(str, false)
    println(res)
    println(str == res)

    return 0
}



