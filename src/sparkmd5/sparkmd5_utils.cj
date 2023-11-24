package sparkmd5

from std import math.*
import utils.*

/*
 * 无符号右移的函数
 *
 * 参数 src - 源数据
 * 参数 right - 右移位数
 * 返回值 Int64 - value值
 */
@OverflowWrapping
func URS(src: Int64, right: Int64): Int64 {
    return Int64(UInt64(src) >> (right & 63) & ((1 << (64 - (right & 63))) - 1))
}

@OverflowWrapping
func URS(src: Int64, right: Int32): Int64 {
    return Int64(UInt64(src) >> (right & 63) & ((1 << (64 - (right & 63))) - 1))
}

@OverflowWrapping
func URS(src: Int64, right: Int16): Int64 {
    return Int64(UInt64(src) >> (right & 63) & ((1 << (64 - (right & 63))) - 1))
}

@OverflowWrapping
func URS(src: Int32, right: Int64): Int32 {
    return Int32(UInt64(src) >> (right & 31) & ((1 << (32 - (right & 31))) - 1))
}

@OverflowWrapping
func URS(src: Int32, right: Int32): Int32 {
    return Int32(UInt64(src) >> (right & 31) & ((1 << (32 - (right & 31))) - 1))
}

@OverflowWrapping
func URS(src: Int32, right: Int16): Int32 {
    return Int32(UInt64(src) >> (right & 31) & ((1 << (32 - (right & 31))) - 1))
}

let UINT32_MAX: Int64 = 4294967295
let INT32_MAX: Int64 = 2147483647
let INT32_MIN: Int64 = -2147483648

//Correcting the difference between bitwise or (|) operators, Cangjie, and JS
func handleNum(num: Int64): Int64 {
	let absNum: Int64 = abs(num)
	var isNegative: Bool = true
	if(num < 0) {
		isNegative = false
	}

	let multiple: Int64 = absNum / UINT32_MAX

	var res: Int64 = num
	if(isNegative) {
		if(multiple >= 1) {
			res = num - (UINT32_MAX + 1) * multiple
		}
		if(res > INT32_MAX) {
			res = res - (UINT32_MAX + 1)
		}
	} else {
		if(multiple >= 1) {
			res = (UINT32_MAX + 1) * multiple - absNum
		}
		if(res < INT32_MIN) {
			res = (UINT32_MAX + 1) + res
		}
	}
	return res
}

func add32(a: Int64, b: Int64): Int64 {
    return (a + b) & 0xFFFFFFFF
}

let hex_chr: Array<String> = ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "a", "b", "c", "d", "e", "f"]

func cmn(q: Int64, a: Int64, b: Int64, x: Int64, s: Int64, t: Int64): Int64 {
    let a2: Int64 = add32(add32(a, q), add32(x, t))
    return add32((a2 << s) | URS(a2, (32 - s)), b)
}

@OverflowWrapping
func md5cycle(x: Array<Int32>, k: Array<Int32>): Unit {
    var a: Int32 = x[0]
    var b: Int32 = x[1]
    var c: Int32 = x[2]
    var d: Int32 = x[3]

    a += (b & c | !b & d) + k[0] - 680876936 | 0
    a  = (a << 7 | a >> 25) + b | 0
    d += (a & b | !a & c) + k[1] - 389564586 | 0
    d  = (d << 12 | d >> 20) + a | 0
    c += (d & a | !d & b) + k[2] + 606105819 | 0
    c  = (c << 17 | c >> 15) + d | 0
    b += (c & d | !c & a) + k[3] - 1044525330 | 0
    b  = (b << 22 | b >> 10) + c | 0
    a += (b & c | !b & d) + k[4] - 176418897 | 0
    a  = (a << 7 | a >> 25) + b | 0
    d += (a & b | !a & c) + k[5] + 1200080426 | 0
    d  = (d << 12 | d >> 20) + a | 0
    c += (d & a | !d & b) + k[6] - 1473231341 | 0
    c  = (c << 17 | c >> 15) + d | 0
    b += (c & d | !c & a) + k[7] - 45705983 | 0
    b  = (b << 22 | b >> 10) + c | 0
    a += (b & c | !b & d) + k[8] + 1770035416 | 0
    a  = (a << 7 | a >> 25) + b | 0
    d += (a & b | !a & c) + k[9] - 1958414417 | 0
    d  = (d << 12 | d >> 20) + a | 0
    c += (d & a | !d & b) + k[10] - 42063 | 0
    c  = (c << 17 | c >> 15) + d | 0
    b += (c & d | !c & a) + k[11] - 1990404162 | 0
    b  = (b << 22 | b >> 10) + c | 0
    a += (b & c | !b & d) + k[12] + 1804603682 | 0
    a  = (a << 7 | a >> 25) + b | 0
    d += (a & b | !a & c) + k[13] - 40341101 | 0
    d  = (d << 12 | d >> 20) + a | 0
    c += (d & a | !d & b) + k[14] - 1502002290 | 0
    c  = (c << 17 | c >> 15) + d | 0
    b += (c & d | !c & a) + k[15] + 1236535329 | 0
    b  = (b << 22 | b >> 10) + c | 0

    a += (b & d | c & !d) + k[1] - 165796510 | 0
    a  = (a << 5 | a >> 27) + b | 0
    d += (a & c | b & !c) + k[6] - 1069501632 | 0
    d  = (d << 9 | d >> 23) + a | 0
    c += (d & b | a & !b) + k[11] + 643717713 | 0
    c  = (c << 14 | c >> 18) + d | 0
    b += (c & a | d & !a) + k[0] - 373897302 | 0
    b  = (b << 20 | b >> 12) + c | 0
    a += (b & d | c & !d) + k[5] - 701558691 | 0
    a  = (a << 5 | a >> 27) + b | 0
    d += (a & c | b & !c) + k[10] + 38016083 | 0
    d  = (d << 9 | d >> 23) + a | 0
    c += (d & b | a & !b) + k[15] - 660478335 | 0
    c  = (c << 14 | c >> 18) + d | 0
    b += (c & a | d & !a) + k[4] - 405537848 | 0
    b  = (b << 20 | b >> 12) + c | 0
    a += (b & d | c & !d) + k[9] + 568446438 | 0
    a  = (a << 5 | a >> 27) + b | 0
    d += (a & c | b & !c) + k[14] - 1019803690 | 0
    d  = (d << 9 | d >> 23) + a | 0
    c += (d & b | a & !b) + k[3] - 187363961 | 0
    c  = (c << 14 | c >> 18) + d | 0
    b += (c & a | d & !a) + k[8] + 1163531501 | 0
    b  = (b << 20 | b >> 12) + c | 0
    a += (b & d | c & !d) + k[13] - 1444681467 | 0
    a  = (a << 5 | a >> 27) + b | 0
    d += (a & c | b & !c) + k[2] - 51403784 | 0
    d  = (d << 9 | d >> 23) + a | 0
    c += (d & b | a & !b) + k[7] + 1735328473 | 0
    c  = (c << 14 | c >> 18) + d | 0
    b += (c & a | d & !a) + k[12] - 1926607734 | 0
    b  = (b << 20 | b >> 12) + c | 0

    a += (b ^ c ^ d) + k[5] - 378558 | 0
    a  = (a << 4 | a >> 28) + b | 0
    d += (a ^ b ^ c) + k[8] - 2022574463 | 0
    d  = (d << 11 | d >> 21) + a | 0
    c += (d ^ a ^ b) + k[11] + 1839030562 | 0
    c  = (c << 16 | c >> 16) + d | 0
    b += (c ^ d ^ a) + k[14] - 35309556 | 0
    b  = (b << 23 | b >> 9) + c | 0
    a += (b ^ c ^ d) + k[1] - 1530992060 | 0
    a  = (a << 4 | a >> 28) + b | 0
    d += (a ^ b ^ c) + k[4] + 1272893353 | 0
    d  = (d << 11 | d >> 21) + a | 0
    c += (d ^ a ^ b) + k[7] - 155497632 | 0
    c  = (c << 16 | c >> 16) + d | 0
    b += (c ^ d ^ a) + k[10] - 1094730640 | 0
    b  = (b << 23 | b >> 9) + c | 0
    a += (b ^ c ^ d) + k[13] + 681279174 | 0
    a  = (a << 4 | a >> 28) + b | 0
    d += (a ^ b ^ c) + k[0] - 358537222 | 0
    d  = (d << 11 | d >> 21) + a | 0
    c += (d ^ a ^ b) + k[3] - 722521979 | 0
    c  = (c << 16 | c >> 16) + d | 0
    b += (c ^ d ^ a) + k[6] + 76029189 | 0
    b  = (b << 23 | b >> 9) + c | 0
    a += (b ^ c ^ d) + k[9] - 640364487 | 0
    a  = (a << 4 | a >> 28) + b | 0
    d += (a ^ b ^ c) + k[12] - 421815835 | 0
    d  = (d << 11 | d >> 21) + a | 0
    c += (d ^ a ^ b) + k[15] + 530742520 | 0
    c  = (c << 16 | c >> 16) + d | 0
    b += (c ^ d ^ a) + k[2] - 995338651 | 0
    b  = (b << 23 | b >> 9) + c | 0

    a += (c ^ (b | !d)) + k[0] - 198630844 | 0
    a  = (a << 6 | a >> 26) + b | 0
    d += (b ^ (a | !c)) + k[7] + 1126891415 | 0
    d  = (d << 10 | d >> 22) + a | 0
    c += (a ^ (d | !b)) + k[14] - 1416354905 | 0
    c  = (c << 15 | c >> 17) + d | 0
    b += (d ^ (c | !a)) + k[5] - 57434055 | 0
    b  = (b << 21 |b >> 11) + c | 0
    a += (c ^ (b | !d)) + k[12] + 1700485571 | 0
    a  = (a << 6 | a >> 26) + b | 0
    d += (b ^ (a | !c)) + k[3] - 1894986606 | 0
    d  = (d << 10 | d >> 22) + a | 0
    c += (a ^ (d | !b)) + k[10] - 1051523 | 0
    c  = (c << 15 | c >> 17) + d | 0
    b += (d ^ (c | !a)) + k[1] - 2054922799 | 0
    b  = (b << 21 |b >> 11) + c | 0
    a += (c ^ (b | !d)) + k[8] + 1873313359 | 0
    a  = (a << 6 | a >> 26) + b | 0
    d += (b ^ (a | !c)) + k[15] - 30611744 | 0
    d  = (d << 10 | d >> 22) + a | 0
    c += (a ^ (d | !b)) + k[6] - 1560198380 | 0
    c  = (c << 15 | c >> 17) + d | 0
    b += (d ^ (c | !a)) + k[13] + 1309151649 | 0
    b  = (b << 21 |b >> 11) + c | 0
    a += (c ^ (b | !d)) + k[4] - 145523070 | 0
    a  = (a << 6 | a >> 26) + b | 0
    d += (b ^ (a | !c)) + k[11] - 1120210379 | 0
    d  = (d << 10 | d >> 22) + a | 0
    c += (a ^ (d | !b)) + k[2] + 718787259 | 0
    c  = (c << 15 | c >> 17) + d | 0
    b += (d ^ (c | !a)) + k[9] - 343485551 | 0
    b  = (b << 21 | b >> 11) + c | 0

    x[0] = a + x[0] | 0
    x[1] = b + x[1] | 0
    x[2] = c + x[2] | 0
    x[3] = d + x[3] | 0
}


func md5blk(s: String): Array<Int32> {
    var md5blks: Array<Int32> = Array<Int32>(15, item: 0)

    for (i in 0..64:4) {
        md5blks[i >> 2] =  Int32(UInt32(s[i])) + (Int32(UInt32(s[i + 1])) << 8) + (Int32(UInt32(s[i + 2])) << 16) + (Int32(UInt32(s[i + 3])) << 24)
    }
    return md5blks
}

func md5blk_array(a: Array<UInt8>): Array<Int32> {
    var md5blks: Array<Int32> = Array<Int32>(15, item: 0)
    for (i in 0..64:4) {
        md5blks[i >> 2] = Int32(a[i]) + (Int32(a[i + 1]) << 8) + (Int32(a[i + 2]) << 16) + (Int32(a[i + 3]) << 24)
    }
    return md5blks
}

func md51(str: String): Array<Int32> {
    var src: String = str
    var n: Int64 = src.toRuneArray().size
    var state: Array<Int32> = [1732584193, -271733879, -1732584194, 271733878]
    var i: Int64 = 64

    while (i <= n) {
        md5cycle(state, md5blk(src[(i - 64)..i]))
        i += 64
    }
    src = src[(i - 64)..n]
    var length: Int64 = src.toRuneArray().size
    var tail: Array<Int32> = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]

    i = 0
    while (i < length) {
        tail[i >> 2] |= Int32(UInt32(src[i])) << (Int32(i % 4) << 3)
        i += 1
    }

    tail[i >> 2] = Int32(tail[i >> 2]) | (Int32(0x80) << (Int32(i % 4) << 3))

    if (i > 55) {
        md5cycle(state, tail)
        for (j in 0..16) {
            tail[j] = 0
        }
    }

    var tmp: Int64 = n * 8

    var matcher: Matcher = Regex("(.*?)(.{0,8})$").matcher(tmp.format("x"))
    let res: Option<Array<MatchData>> = matcher.findAll()

    var lo: Int32 = 0
    var hi: Int32 = 0
    match (res) {
        case Some(mds) =>
            if (mds.size >= 3) {
                let loStr: String = mds[2].matchStr(0)
                if (!loStr.isEmpty()) {
                    lo = Int32.parse(loStr)
                }
            }
            if (mds.size >= 2) {
                let hiStr: String = mds[1].matchStr(0)
                if (!hiStr.isEmpty()) {
                    hi = Int32.parse(hiStr)
                }
            }
        case None => ()
    }

    tail[14] = lo
    tail[15] = hi

    md5cycle(state, tail)
    return state
}

func md51_array(a: Array<UInt8>): Array<Int32> {
    var src: Array<UInt8> = a
    var n: Int64 = src.size
    var state: Array<Int32> = [1732584193, -271733879, -1732584194, 271733878]
    var i: Int64 = 64

    while (i <= n) {
        md5cycle(state, md5blk_array(src[(i - 64)..i]))
        i += 64
    }

    if ((i - 64) < n) {
        src = src.slice(i - 64, src.size)
    } else {
        src = Array<UInt8>()
    }

    var length: Int64 = src.size
    var tail: Array<Int32> = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
    i = 0
    while (i < length) {
        let index: Int64 = i >> 2
        tail[index] |= Int32(src[i]) << ((i % 4) << 3)
        i += 1
    }

    tail[i >> 2] |= 0x80 << ((i % 4) << 3)
    if (i > 55) {
        md5cycle(state, tail)
        for (j in 0..16) {
            tail[j] = 0
        }
    }

    var tmp: Int64 = n * 8

    var matcher: Matcher = Regex("(.*?)(.{0,8})$").matcher(tmp.format("x"))
    let sum: Int64 = matcher.allCount()
    let res: Option<Array<MatchData>> = matcher.findAll()

    var lo: Int32 = 0
    var hi: Int32 = 0
    match (res) {
        case Some(mds) =>
            if (sum >= 3) {
                lo = Int32.parse(mds[2].matchStr(0))
            }
            if (sum >= 2) {
                hi = Int32.parse(mds[1].matchStr(0))
            }
        case None => ()
    }

    tail[14] = lo
    tail[15] = hi

    md5cycle(state, tail)

    return state
}

func rhex(n: Int32): String {
    var s: String = ""
    for (j in 0..4) {
        s += hex_chr[Int64((n >> (j * 8 + 4)) & 0x0F)] + hex_chr[Int64((n >> (j * 8)) & 0x0F)]
    }
    return s
}

func hex(x: Array<Int32>): String {
    let len: Int64 = x.size
    let res: Array<String> = Array<String>(len, item: "")
    for (i in 0..len) {
        res[i] = rhex(x[i])
    }
    return String.join(res)
}

func testRegExp(regex: String, input: String): Bool {
    let r: Matcher = Regex(regex).matcher(input)
    let matchData: Option<MatchData> = r.find()
    match (matchData) {
        case Some(md) => return true
        case None => return false
    }
}

//Helpers.
func toUtf8(src: String) {
    var str: String = src
    if (testRegExp("[\u{0080}-\u{FFFF}]", str)) {
        str = String(UnescapeBuffer.unescapeBuffer(encodeURIComponent(str), false))
    }
    return str
}

func utf8Str2ArrayBuffer(str: String, returnUInt8Array: Bool): Array<UInt8> {

    var buff: Array<Rune> = str.toRuneArray()
    var length: Int64 = buff.size
    var arr: Array<UInt8> = Array<UInt8>(length, item: 0)

    for (i in 0..length) {
        arr[i] = changUInt32ToUInt8(UInt32(str[i]))
    }

    return arr
}

func changUInt32ToUInt8(num: UInt32) {
    return UInt8(num & 0xFF)
}

func arrayBuffer2Utf8Str(buff: Array<UInt8>): String {
    return String.fromUtf8(buff)
}

func concatenateArrayBuffers(first: Array<UInt8>, second: Array<UInt8>, returnUInt8Array: Bool): Array<UInt8> {
    var result: Array<UInt8> = Array<UInt8>(first.size + second.size, item: 0)

    first.copyTo(result, 0, 0, first.size)
    second.copyTo(result, 0, first.size, second.size)

    return result
}

func hexToBinaryString(hex: String): String {
    var bytes: ArrayList<Rune> = ArrayList<Rune>()
    var length: Int64 = hex.toRuneArray().size

    for (x in 0..(length - 1):2) {
        bytes.append(Char(UInt32.parse("0X" + hex[x..(x + 2)])))
    }
    return String(bytes.toArray())
}

