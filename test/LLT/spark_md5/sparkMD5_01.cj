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

    //sum = tesSparkMD5_03()
    //if (sum != 0) {
    //    println(sum)
    //    return sum
    //}
    sum = tesSparkMD5_04()
    if (sum != 0) {
        println(sum)
        return sum
    }

    sum = tesSparkMD5_05()
    if (sum != 0) {
        println(sum)
        return sum
    }

    return 0
}

//测试[]：append(str: String): SparkMD5
func tesSparkMD5_01(): Int64 {
    let sparkMD5: SparkMD5 = SparkMD5()
    sparkMD5.append("123456789")
    let str: String = sparkMD5.buff
    println(str)
    println(sparkMD5.length)
    if (str == "123456789" && sparkMD5.length == 9) {
        return 0
    }
    return 1
}

//测试[文件已经存在]：appendBinary(contents: String)
func tesSparkMD5_02(): Int64 {
    let hash: Array<Int32> = [1732584193, -271733879, -1732584194, 271733878]
    let sparkMD5: SparkMD5 = SparkMD5("20231121:", 9, hash)
    sparkMD5.appendBinary("123456789")
    let str: String = sparkMD5.buff
    if (str == "20231121:123456789" && sparkMD5.length == 18) {
        return 0
    }
    return 2
}


//测试[文件已经存在]：end(raw: Bool): String
func tesSparkMD5_03(): Int64 {
    let sparkMD5: SparkMD5 = SparkMD5()
    sparkMD5.appendBinary("123456789")

    println(sparkMD5.buff)
    println(sparkMD5.length)

    var str: String = sparkMD5.end(true)
    println(str)

    return 0
}

//测试[文件存在,但未关闭]：end(raw: Bool): String
func tesSparkMD5_04(): Int64 {
    let sparkMD5: SparkMD5 = SparkMD5()
    sparkMD5.appendBinary("123456789")
    var str: String = sparkMD5.end(false)
    println(str)

    return 0
}

//测试[正常、异常]：reset(): SparkMD5
func tesSparkMD5_05(): Int64 {
    let hash1: Array<Int32> = [123, -123, -256, 256]
    let sparkMD5: SparkMD5 = SparkMD5("20231121:", 9, hash1)
    sparkMD5.appendBinary("123456789")
    if (sparkMD5.buff != "20231121:123456789" || sparkMD5.length != 18) {
        return 5
    }

    sparkMD5.reset()
    if (sparkMD5.buff.isEmpty() && sparkMD5.length == 0) {
        return 0
    }

    return 51
}



