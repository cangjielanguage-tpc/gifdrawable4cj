/*
 * Copyright (c) Cangjie Library Team 2023-2023. All rights reserved.
 */

package gifdrawable4cj

/**
 * Abstract class, ensure uniform parameter types
 */
public abstract class Schema {
    /**
     * Empty construction method
     */
    public init() {}

    /**
     * Obtain constants corresponding to subtypes
     *
     * @return UInt8 Constants corresponding to subtypes
     */
    public func getTypeCode(): UInt8
}

/**
 * GIF data structure class
 */
public class GIFSchema <: Schema {
    let TYPT_CODE: UInt8 = 0

    var mUnit8: GIFUnit8
    var mStream: UInt8TypedArray

    /**
     * Construction method
     * 
     * @param buffer UInt8 array
     */
    public init(buffer: Array<UInt8>) {
        mUnit8 = GIFUnit8(buffer)
        this.mStream = mUnit8.getStream()
    }

    /**
     * Obtain constants corresponding to subtypes
     *
     * @return UInt8 Constants corresponding to subtypes, GIFSchema is 0
     */
    public func getTypeCode(): UInt8 {
        return TYPT_CODE
    }
}