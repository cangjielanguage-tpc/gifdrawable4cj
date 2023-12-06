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
    var headerSignature: String
    var headerVersion: String

    var LSDWidth: UInt16
    var LSDHeight: UInt16

    var LSDGCTExists: Bool
    var LSDGCTResolution: UInt8
    var LSDGCTSort: Bool
    var LSDGCTSize: UInt8

    var LSDBackgroundColorIndex: UInt8
    var LSDPixelAspectRatio: UInt8

    var mUnit8: GIFUnit8
    var mStream: UInt8TypedArray

    public init(buffer: Array<UInt8>) {
        mUnit8 = GIFUnit8(buffer)
        this.mStream = mUnit8.getStream()

        var signatureFunc = mUnit8.readString(3) 
        headerSignature = signatureFunc(mStream)

        var versionFunc = mUnit8.readString(3) 
        headerVersion = versionFunc(mStream)

        var widthFunc = mUnit8.readUnsigned(true)
        LSDWidth = widthFunc(mStream)

        var heightFunc = mUnit8.readUnsigned(true)
        LSDHeight = heightFunc(mStream)

        var paramArray: Array<Int64> = Array<Int64>([0, 1, 1, 3, 4, 1, 5, 3])
        var bitArrayFunc = mUnit8.readBits(paramArray)

        var bitArray: Array<UInt8> = bitArrayFunc(mStream)
        if (bitArray.size != 4) {
            throw IllegalArgumentException("Read gif array data error: sub bits fail, return array size wrong")
        }

        if (bitArray[0] == 1) {
            LSDGCTExists = true
        } else {
            LSDGCTExists = false
        }

        LSDGCTResolution = bitArray[1]

        if (bitArray[2] == 1) {
            LSDGCTSort = true
        } else {
            LSDGCTSort = false
        }

        LSDGCTSize = bitArray[3]

        var colorFunc = mUnit8.readByte()
        LSDBackgroundColorIndex = colorFunc(mStream)

        var ratioFunc = mUnit8.readByte()
        LSDPixelAspectRatio = ratioFunc(mStream)

        func totalFunc(stream: UInt8TypedArray, result: Schema, parent: Schema): Int64 {
            var resultSchema = (result as GIFSchema).getOrThrow()
            var total: Int64 = Int64(exp2(Float64(resultSchema.LSDGCTSize + 1)))
            return total
        }
        var gctFunc = mUnit8.readArray(3, totalFunc)

        func conditionFunc(stream: UInt8TypedArray, result: Schema, parent: Schema): Bool {
            var resultSchema = (result as GIFSchema).getOrThrow()
            return resultSchema.LSDGCTExists
        }
    }

    public func getTypeCode(): UInt8 {
        return TYPT_CODE
    }
}

class BlockArray <: Schema {
    let TYPT_CODE: UInt8 = 6
    var blockArray: Array<UInt8>
    var length: Int64
    var byteLength: Int64
    var byteOffset: Int64

    public init(blockArray: Array<UInt8>, length: Int64, byteLength: Int64, byteOffset: Int64) {
        this.blockArray = blockArray
        this.length = length
        this.byteLength = byteLength
        this.byteOffset = byteOffset
    }

    public func getTypeCode(): UInt8 {
        return TYPT_CODE
    }
}

class SubBlocksSchema <: Schema {
    let TYPT_CODE: UInt8 = 7
    public func blocks() {
        func initBlocks(mUnit8: GIFUnit8) {
            var mStream: UInt8TypedArray = mUnit8.getStream()
            var terminator: UInt8 = 0x00u8
            var streamSize: Int64 = mStream.data.size
            var total: Int64 = 0

            var chunks: ArrayList<Array<UInt8>> = ArrayList<Array<UInt8>>() 

            var readByteStartFunc = mUnit8.readByte()
            var nextData: UInt8 = readByteStartFunc(mStream)

            while (nextData != terminator) {
                var nextDataSize = Int64(nextData)
                if (mStream.pos + nextDataSize >= streamSize) {
                    var availableSize = streamSize - mStream.pos
                    var readBytesEndFunc = mUnit8.readBytes(availableSize)
                    chunks.append(readBytesEndFunc(mStream))
                    total += availableSize
                    break
                }

                var readBytesFunc = mUnit8.readBytes(nextDataSize)
                chunks.append(readBytesFunc(mStream)) 

                var readByteFunc = mUnit8.readByte()
                nextData = readByteFunc(mStream)
            }

            var result: ArrayList<BlockArray> = ArrayList<BlockArray>()
            var offset: Int64 = 0
            return result
        }

        return initBlocks
    }

    public func getTypeCode(): UInt8 {
        return TYPT_CODE
    }
}

class GCESchema <: Schema {
    let TYPT_CODE: UInt8 = 1
    var GCECodes: Array<UInt8>
    var GCEByteSize: UInt8
    var GCEExtrasFuture: UInt8
    var GCEExtrasDisposal: UInt8
    var GCEExtrasUserInput: Bool
    var GCEExtrasTransparentColorGiven: Bool
    var GCEDelay: UInt16
    var GCETransparentColorIndex: Bool
    var GCETerminator: UInt8

    var mUnit8: GIFUnit8
    var mStream: UInt8TypedArray
    
    public init(mUnit8: GIFUnit8) {
        this.mUnit8 = mUnit8
        this.mStream = mUnit8.getStream()

        var codesFunc = mUnit8.readBytes(2) 
        GCECodes = codesFunc(mStream)

        var sizeFunc = mUnit8.readByte() 
        GCEByteSize = sizeFunc(mStream)

        var paramArray: Array<Int64> = Array<Int64>([0, 3, 3, 3, 6, 1, 7, 1])
        var bitArrayFunc = mUnit8.readBits(paramArray)

        var bitArray: Array<UInt8> = bitArrayFunc(mStream)
        if (bitArray.size != 4) {
            throw IllegalArgumentException("Read GCESchema array data error: sub bits fail, return array size wrong")
        }

        GCEExtrasFuture = bitArray[0]

        GCEExtrasDisposal  = bitArray[1]
        if (bitArray[2] == 1) {
            GCEExtrasUserInput = true
        } else {
            GCEExtrasUserInput = false
        }
        
        if (bitArray[3] == 1) {
            GCEExtrasTransparentColorGiven = true
        } else {
            GCEExtrasTransparentColorGiven = false
        }
        
        var delayFunc = mUnit8.readUnsigned(true) 
        GCEDelay = delayFunc(mStream)

        var colorIndexFunc = mUnit8.readByte() 
        var colorIndexFlag = colorIndexFunc(mStream)
        if (colorIndexFlag == 1) {
            GCETransparentColorIndex = true
        } else {
            GCETransparentColorIndex = false
        }

        var terminatorFunc = mUnit8.readByte() 
        GCETerminator = terminatorFunc(mStream)
    }

    public func getTypeCode(): UInt8 {
        return TYPT_CODE
    }
}

class ImageSchema <: Schema {
    let TYPT_CODE: UInt8 = 4
    var imageCode: UInt8

    var descriptorLeft: UInt16
    var descriptorTop: UInt16
    var descriptorWidth: UInt16
    var descriptorHeight: UInt16

    var descriptorLCTExists: Bool
    var descriptorLCTInterlaced: Bool
    var descriptorLCTSort: Bool
    var descriptorLCTFuture: UInt8
    var descriptorLCTSize: UInt8
    var dataMinCodeSize: UInt8 = 0x3Bu8
    var dataSubBlocksSchema: SubBlocksSchema = SubBlocksSchema()

    var mUnit8: GIFUnit8
    var mStream: UInt8TypedArray
    
    public init(mUnit8: GIFUnit8) {
        this.mUnit8 = mUnit8
        this.mStream = mUnit8.getStream()

        var imageCodeFunc = mUnit8.readByte() 
        imageCode = imageCodeFunc(mStream)

        var leftFunc = mUnit8.readUnsigned(true) 
        descriptorLeft = leftFunc(mStream)

        var topFunc = mUnit8.readUnsigned(true) 
        descriptorTop = topFunc(mStream)

        var widthFunc = mUnit8.readUnsigned(true) 
        descriptorWidth = widthFunc(mStream)

        var heightFunc = mUnit8.readUnsigned(true) 
        descriptorHeight = heightFunc(mStream)

        var paramArray: Array<Int64> = Array<Int64>([0, 1, 1, 1, 2, 1, 3, 2, 5, 3])
        var bitArrayFunc = mUnit8.readBits(paramArray)

        var bitArray: Array<UInt8> = bitArrayFunc(mStream)
        if (bitArray.size != 5) {
            throw IllegalArgumentException("Read ImageSchema array data error: sub bits fail, return array size wrong")
        }

        if (bitArray[0] == 1) {
            descriptorLCTExists = true
        } else {
            descriptorLCTExists = false
        }

        if (bitArray[1] == 1) {
            descriptorLCTInterlaced = true
        } else {
            descriptorLCTInterlaced = false
        }

        if (bitArray[2] == 1) {
            descriptorLCTSort = true
        } else {
            descriptorLCTSort = false
        }

        descriptorLCTFuture = bitArray[3]

        descriptorLCTSize = bitArray[5]

        var dataMinCodeSizeFunc = mUnit8.readByte() 
        dataMinCodeSize = dataMinCodeSizeFunc(mStream)
    }

    public func conditionalColorTable() {

        func totalFunc(stream: UInt8TypedArray, result: Schema, parent: Schema): Int64 {
            var parentSchema = (parent as ImageSchema).getOrThrow()
            var total: Int64 = Int64(exp2(Float64(parentSchema.descriptorLCTSize + 1)))
            return total
        }
        var lctFunc = mUnit8.readArray(3, totalFunc)

        func conditionFunc(stream: UInt8TypedArray, result: Schema, parent: Schema): Bool {
            var parentSchema = (parent as ImageSchema).getOrThrow()
            return parentSchema.descriptorLCTExists
        }
    }

    public func getTypeCode(): UInt8 {
        return TYPT_CODE
    }
}

class TextSchema <: Schema {
    let TYPT_CODE: UInt8 = 5
    var textCodes: Array<UInt8>
    var textBlockSize: UInt8

    var mUnit8: GIFUnit8
    var mStream: UInt8TypedArray
    
    public init(mUnit8: GIFUnit8) {
        this.mUnit8 = mUnit8
        this.mStream = mUnit8.getStream()

        var textCodesFunc = mUnit8.readBytes(2) 
        textCodes = textCodesFunc(mStream)

        var textBlockSizeFunc = mUnit8.readByte() 
        textBlockSize = textBlockSizeFunc(mStream)
    }
    
    public func getPreData(stream: UInt8TypedArray, result: Schema, parent: Schema) {
        var parentSchema = (parent as TextSchema).getOrThrow()
        var preDataFunc = mUnit8.readBytes(Int64(parentSchema.textBlockSize)) 
        return preDataFunc(mStream)
    }

    public func getTypeCode(): UInt8 {
        return TYPT_CODE
    }
}

class ApplicationSchema <: Schema {
    let TYPT_CODE: UInt8 = 2
    var applicationCodes: Array<UInt8>
    var applicationBlockSize: UInt8

    var mUnit8: GIFUnit8
    var mStream: UInt8TypedArray
    
    public init(mUnit8: GIFUnit8) {
        this.mUnit8 = mUnit8
        this.mStream = mUnit8.getStream()

        var applicationCodesFunc = mUnit8.readBytes(2) 
        applicationCodes = applicationCodesFunc(mStream)

        var blockSizeFunc = mUnit8.readByte() 
        applicationBlockSize = blockSizeFunc(mStream)
    }

    public func getId(stream: UInt8TypedArray, result: Schema, parent: Schema) {
        var parentSchema = (parent as ApplicationSchema).getOrThrow()
        var idFunc = mUnit8.readBytes(Int64(parentSchema.applicationBlockSize))
        return idFunc(mStream)
    }

    public func getTypeCode(): UInt8 {
        return TYPT_CODE
    }

}

class CommentSchema <: Schema {
    let TYPT_CODE: UInt8 = 3
    var commentCodes: Array<UInt8>

    var mUnit8: GIFUnit8
    var mStream: UInt8TypedArray
    
    public init(mUnit8: GIFUnit8) {
        this.mUnit8 = mUnit8
        this.mStream = mUnit8.getStream()

        var commentCodesFunc = mUnit8.readBytes(2) 
        commentCodes = commentCodesFunc(mStream)
    }

    public func getTypeCode(): UInt8 {
        return TYPT_CODE
    }
}