// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from gifdrawable4cj import gifdrawable4cj.*

// test getTypeString(): String
public func testScaleType_01():Int32 {
    var tmpType: ScaleType = ScaleType.FIT_START
    if (tmpType.getTypeString() != "fix_start") {
        return -1
    }

    tmpType = ScaleType.FIT_END
    if (tmpType.getTypeString() != "fix_end") {
        return -1
    }

    tmpType = ScaleType.FIT_CENTER
    if (tmpType.getTypeString() != "fix_center") {
        return -1
    }

    tmpType = ScaleType.CENTER
    if (tmpType.getTypeString() != "center") {
        return -1
    }

    tmpType = ScaleType.CENTER_CROP
    if (tmpType.getTypeString() != "center_crop") {
        return -1
    }

    tmpType = ScaleType.FIT_XY
    if (tmpType.getTypeString() != "fix_xy") {
        return -1
    }

    tmpType = ScaleType.CENTER_INSIDE
    if (tmpType.getTypeString() != "center_inside") {
        return -1
    }

    return 0
}

main() {
    var test_01 = testScaleType_01()
    
    var sum = test_01
    
    println(sum)
    println("test_01=${test_01}")
    return sum
}