/**
 * @file The file declars the BitSet class.
 */
package gifdrawable.parser

type UInt8Stream = UInt8TypedArray

public open class Schema <: ToString {
    var framesArray: ArrayList<Schema> = ArrayList<Schema>()

    /**
     * Create a Schema instance.
     */
    public init() {}

    /**
     * Return to convert the instance into a string and return.
     *
     * @return Type of String, converted String.
     */
    public open func toString(): String {
        "[Schema]"
    }

    /**
     * Parse the data in the binary stream of gif according to the data processing method in the current schema's actual type.
     *
     * @param str - Type of UInt8TypedArray, GIF image data stream encapsulation instance to be parsed.
     * @param str - Type of Schema, The currently parsed schema object.
     * @param str - Type of Schema, Last parsed schema object.
     */
    public open func parse(mStream: UInt8TypedArray, result: Schema, parent: Schema): Unit {
        let str: String = "[Schema:parse]: mStream.size = ${mStream.size}, " +
            "result.getTypeCode() = ${result.getTypeCode()}, parent.getTypeCode() = ${parent.getTypeCode()}"
    }

    /**
     * Get the constant corresponding to the actual type of the current schema.
     *
     * @return Type of Int8, The constant corresponding to the current schema type.
     */
    public open func getTypeCode(): Int8 {
        return -1
    }
}

public class GIFSchema <: Schema {
    let TYPT_CODE: Int8 = 0
    var header_signature: String = ""
    var header_version: String = ""

    var lsd_width: UInt16 = 0
    var lsd_height: UInt16 = 0

    var lsd_gct_exists: Bool = false
    var lsd_gct_resolution: UInt8 = 0
    var lsd_gct_sort: Bool = false
    var lsd_gct_size: UInt8 = 0

    var lsd_backgroundColorIndex: UInt8 = 0
    var lsd_pixelAspectRatio: UInt8 = 0

    var _gct: Array<UInt8> = Array<UInt8>()
    var _frames: Array<Schema> = Array<Schema>()

    var mStream: UInt8TypedArray = UInt8TypedArray()
    var mUnit8: GIFUnit8 = GIFUnit8(mStream)

    /**
     * Obtain the frames of GIFSchema.
     */
    public prop frames: Array<Schema> {
        get() {
            this._frames.clone()
        }
    }

    /**
     * Obtain the gct data of GIFSchema.
     */
    public prop gct: Array<UInt8> {
        get() {
            this._gct.clone()
        }
    }

    /**
     * Return to convert the instance into a string and return.
     *
     * @return Type of String, converted String.
     */
    public func toString(): String {
        var str: String = "\n[0-GIFSchema] = " + "{frames.size: ${_frames.size}}, \n" +
            "{header_signature: ${header_signature}}, {header_version: ${header_version}}, \n" +
            "{lsd_width: ${lsd_width}}, {lsd_height: ${lsd_height}}, \n" +
            "{lsd_gct_exists: ${lsd_gct_exists}}, {lsd_gct_resolution: ${lsd_gct_resolution}}, {lsd_gct_sort: ${lsd_gct_sort}}, {lsd_gct_size: ${lsd_gct_size}}, \n" +
            "{lsd_backgroundColorIndex: ${lsd_backgroundColorIndex}}, {lsd_pixelAspectRatio: ${lsd_pixelAspectRatio}}, \n" +
            "{gct.size: ${_gct.size}}}\n\n\n"
        return str
    }

    /**
     * Parse the data in the binary stream of gif according to the data processing method in the current schema's actual type.
     *
     * @param str - Type of UInt8TypedArray, GIF image data stream encapsulation instance to be parsed.
     * @param str - Type of Schema, The currently parsed schema object.
     * @param str - Type of Schema, Last parsed schema object.
     */
    public func parse(mStream: UInt8TypedArray, result: Schema, parent: Schema) {
        this.mUnit8 = GIFUnit8(mStream)
        this.mStream = mStream

        var signatureFunc = mUnit8.readString(3)
        header_signature = signatureFunc(mStream)

        var versionFunc = mUnit8.readString(3)
        header_version = versionFunc(mStream)

        var widthFunc = mUnit8.readUnsigned(true)
        lsd_width = widthFunc(mStream)

        var heightFunc = mUnit8.readUnsigned(true)
        lsd_height = heightFunc(mStream)

        var paramArray: Array<Int64> = [0, 0, 1, 3, 4, 0, 5, 3]
        var bitArrayFunc = mUnit8.readBits(paramArray)

        var bitArray: Array<UInt8> = bitArrayFunc(mStream)
        if (bitArray.size != 4) {
            throw IllegalArgumentException("Read gif array data error: sub bits fail, return array size wrong")
        }

        if (bitArray[0] == 0) {
            lsd_gct_exists = false
        } else {
            lsd_gct_exists = true
        }

        lsd_gct_resolution = bitArray[1]

        if (bitArray[2] == 0) {
            lsd_gct_sort = false
        } else {
            lsd_gct_sort = true
        }

        lsd_gct_size = bitArray[3]

        var colorFunc = mUnit8.readByte()
        lsd_backgroundColorIndex = colorFunc(mStream)

        var ratioFunc = mUnit8.readByte()
        lsd_pixelAspectRatio = ratioFunc(mStream)

        var gctFunc: (UInt8Stream, Schema, Schema) -> Array<UInt8> = mUnit8.readArray(3, totalOrFunc, isImage: false)
        let conditional_inside: (UInt8Stream, Schema, Schema) -> Unit = conditional(gctFunc, conditionFunc_gct,
            isImage: false)
        conditional_inside(mStream, result, parent)

        let schemas: Array<UInt8> = [1, 2, 3, 4, 5]

        let loop_inside: (UInt8Stream, Schema) -> Unit = loop(schemas, continueFunc_loop)
        loop_inside(mStream, this)

        this._frames = this.framesArray.toArray()
    }

    func totalOrFunc(result: Schema): Int64 {
        var resultSchema = (result as GIFSchema).getOrThrow()
        var total: Int64 = Int64(exp2(Float64(resultSchema.lsd_gct_size + 1)))
        return total
    }

    func conditionFunc_gct(result: Schema): Bool {
        if (result.getTypeCode() == 0) {
            let resultSchema: GIFSchema = (result as GIFSchema).getOrThrow()
            return resultSchema.lsd_gct_exists
        }
        return false
    }

    func continueFunc_loop(stream: UInt8Stream): Bool {
        let peekByteFunc: (UInt8Stream) -> UInt8 = mUnit8.peekByte()
        var nextCode: UInt8 = peekByteFunc(stream)
        return nextCode == 0x21 || nextCode == 0x2c
    }

    /**
     * Get the constant corresponding to the actual type of the current schema.
     *
     * @return Type of Int8, The constant corresponding to the current schema type.
     */
    public func getTypeCode(): Int8 {
        return TYPT_CODE
    }
}

class SubBlocksSchema {
    public static func blocks(mStream: UInt8TypedArray): Array<UInt8> {
        var mUnit8: GIFUnit8 = GIFUnit8(mStream)

        var terminator: UInt8 = 0x00
        var streamSize: Int64 = mStream.size
        var total: Int64 = 0

        var chunks: ArrayList<UInt8> = ArrayList<UInt8>()

        var readByteStartFunc = mUnit8.readByte()
        var nextData: UInt8 = readByteStartFunc(mStream)

        while (nextData != terminator) {
            if ((mStream.pos >= streamSize) || nextData == 0) {
                break
            }

            var nextDataSize = Int64(nextData)
            if (mStream.pos + nextDataSize >= streamSize) {
                var availableSize = streamSize - mStream.pos
                var readBytesEndFunc = mUnit8.readBytes(availableSize)
                chunks.add(all: readBytesEndFunc(mStream))
                total += availableSize
                break
            }

            var readBytesFunc = mUnit8.readBytes(nextDataSize)

            chunks.add(all: readBytesFunc(mStream))
            total += nextDataSize

            var readByteFunc = mUnit8.readByte()
            nextData = readByteFunc(mStream)
        }

        return chunks.toArray()
    }
}

class GCESchema <: Schema {
    let TYPT_CODE: Int8 = 1

    var gce_codes: Array<UInt8> = Array<UInt8>()

    var gce_byteSize: UInt8 = 0

    var gce_extras_future: UInt8 = 0
    var gce_extras_disposal: UInt8 = 0
    var gce_extras_userInput: Bool = false
    var gce_extras_transparentColorGiven: Bool = false

    var gce_delay: UInt16 = 0
    var gce_transparentColorIndex: UInt8 = 0

    var gce_terminator: UInt8 = 0

    var mStream: UInt8TypedArray = UInt8TypedArray()
    var mUnit8: GIFUnit8 = GIFUnit8(mStream)

    var hasCallConditional: Bool = false
    var hasCallConditionalInside: Bool = false

    func conditionFunc(stream: UInt8TypedArray): Bool {
        let peekBytesFunc: (UInt8TypedArray) -> Array<UInt8> = mUnit8.peekBytes(2)
        let codes: Array<UInt8> = peekBytesFunc(stream)
        return codes[0] == 0x21 && codes[1] == 0xf9
    }

    /**
     * Return to convert the instance into a string and return.
     *
     * @return Type of String, converted String.
     */
    public func toString(): String {
        return "\n[1-GCESchema] = " + "{gce_codes: ${gce_codes}}, {gce_byteSize: ${gce_byteSize}}, \n" +
            "{gce_extras_future: ${gce_extras_future}}, {gce_extras_disposal: ${gce_extras_disposal}}, {gce_extras_userInput: ${gce_extras_userInput}}, {gce_extras_transparentColorGiven: ${gce_extras_transparentColorGiven}}, \n" +
            "{gce_delay: ${gce_delay}}, {gce_transparentColorIndex: ${gce_transparentColorIndex}}, \n" +
            "{gce_terminator: ${gce_terminator}}}\n"
    }

    /**
     * Parse the data in the binary stream of gif according to the data processing method in the current schema's actual type.
     *
     * @param str - Type of UInt8TypedArray, GIF image data stream encapsulation instance to be parsed.
     * @param str - Type of Schema, The currently parsed schema object.
     * @param str - Type of Schema, Last parsed schema object.
     */
    public func parse(mStream: UInt8TypedArray, result: Schema, parent: Schema): Unit {
        this.mUnit8 = GIFUnit8(mStream)
        this.mStream = mStream

        if (!hasCallConditional) {
            let conditional_inside: (UInt8Stream, Schema, Schema) -> Unit = conditional(this, conditionFunc)
            hasCallConditional = true
            conditional_inside(mStream, result, this)
            return
        }

        this.hasCallConditionalInside = true

        var codesFunc = mUnit8.readBytes(2)
        this.gce_codes = codesFunc(mStream)

        var sizeFunc = mUnit8.readByte()
        this.gce_byteSize = sizeFunc(mStream)

        var paramArray: Array<Int64> = [0, 3, 3, 3, 6, 0, 7, 0]
        var bitArrayFunc = mUnit8.readBits(paramArray)

        var bitArray: Array<UInt8> = bitArrayFunc(mStream)
        if (bitArray.size != 4) {
            throw IllegalArgumentException("Read GCESchema array data error: sub bits fail, return array size wrong")
        }

        this.gce_extras_future = bitArray[0]

        this.gce_extras_disposal = bitArray[1]

        if (bitArray[2] == 0) {
            this.gce_extras_userInput = false
        } else {
            this.gce_extras_userInput = true
        }

        if (bitArray[3] == 0) {
            this.gce_extras_transparentColorGiven = false
        } else {
            this.gce_extras_transparentColorGiven = true
        }

        var delayFunc = mUnit8.readUnsigned(true)
        this.gce_delay = delayFunc(mStream)

        var colorIndexFunc = mUnit8.readByte()
        this.gce_transparentColorIndex = colorIndexFunc(mStream)

        var terminatorFunc = mUnit8.readByte()
        this.gce_terminator = terminatorFunc(mStream)

        result.framesArray.add(this)
    }

    /**
     * Get the constant corresponding to the actual type of the current schema.
     *
     * @return Type of Int8, The constant corresponding to the current schema type.
     */
    public func getTypeCode(): Int8 {
        return TYPT_CODE
    }
}

public class ImageSchema <: Schema {
    let TYPT_CODE: Int8 = 4

    var image_code: UInt8 = 0

    var descriptor_left: UInt16 = 0
    var descriptor_top: UInt16 = 0
    var descriptor_width: UInt16 = 0
    var descriptor_height: UInt16 = 0

    var descriptor_lct_exists: Bool = false
    var descriptor_lct_interlaced: Bool = false
    var descriptor_lct_sort: Bool = false
    var descriptor_lct_future: UInt8 = 0
    var descriptor_lct_size: UInt8 = 0

    var data_minCodeSize: UInt8 = 0x3Bu8
    var _data_blocks: Array<UInt8> = Array<UInt8>()

    var _lct: Array<UInt8> = Array<UInt8>()

    var mStream: UInt8TypedArray = UInt8TypedArray()
    var mUnit8: GIFUnit8 = GIFUnit8(mStream)

    var hasCallConditional: Bool = false

    /**
     * Obtain the data_blocks data of ImageSchema.
     */
    public prop data_blocks: Array<UInt8> {
        get() {
            this._data_blocks.clone()
        }
    }

    /**
     * Obtain the gct data of ImageSchema.
     */
    public prop lct: Array<UInt8> {
        get() {
            this._lct.clone()
        }
    }

    func conditionFunc(stream: UInt8TypedArray): Bool {
        let peekByteFunc: (UInt8TypedArray) -> UInt8 = mUnit8.peekByte()
        return peekByteFunc(stream) == 0x2c
    }

    /**
     * Return to convert the instance into a string and return.
     *
     * @return Type of String, converted String.
     */
    public func toString(): String {
        return "\n[4-ImageSchema] = " + "{image_code: ${image_code}}, \n" +
            "{descriptor_left: ${descriptor_left}}, {descriptor_top: ${descriptor_top}}, {descriptor_width: ${descriptor_width}}, {descriptor_height: ${descriptor_height}}, \n" +
            "{descriptor_lct_exists: ${descriptor_lct_exists}}, {descriptor_lct_interlaced: ${descriptor_lct_interlaced}}, {descriptor_lct_sort: ${descriptor_lct_sort}}, {descriptor_lct_future: ${descriptor_lct_future}}, {descriptor_lct_size: ${descriptor_lct_size}}, \n" +
            "{lct.size: ${_lct.size}}, \n" +
            "{data_minCodeSize: ${data_minCodeSize}}, {data_blocks.size: ${_data_blocks.size}}\n\n\n"
    }

    /**
     * Parse the data in the binary stream of gif according to the data processing method in the current schema's actual type.
     *
     * @param str - Type of UInt8TypedArray, GIF image data stream encapsulation instance to be parsed.
     * @param str - Type of Schema, The currently parsed schema object.
     * @param str - Type of Schema, Last parsed schema object.
     */
    public func parse(mStream: UInt8TypedArray, result: Schema, parent: Schema): Unit {
        this.mUnit8 = GIFUnit8(mStream)
        this.mStream = mStream

        if (!hasCallConditional) {
            let conditional_inside: (UInt8Stream, Schema, Schema) -> Unit = conditional(this, conditionFunc)
            hasCallConditional = true
            conditional_inside(mStream, result, this)
            return
        }

        var imageCodeFunc = mUnit8.readByte()
        this.image_code = imageCodeFunc(mStream)

        var leftFunc = mUnit8.readUnsigned(true)
        this.descriptor_left = leftFunc(mStream)

        var topFunc = mUnit8.readUnsigned(true)
        this.descriptor_top = topFunc(mStream)

        var widthFunc = mUnit8.readUnsigned(true)
        this.descriptor_width = widthFunc(mStream)

        var heightFunc = mUnit8.readUnsigned(true)
        this.descriptor_height = heightFunc(mStream)

        var paramArray: Array<Int64> = [0, 0, 1, 0, 2, 0, 3, 2, 5, 3]
        var bitArrayFunc = mUnit8.readBits(paramArray)

        var bitArray: Array<UInt8> = bitArrayFunc(mStream)

        if (bitArray.size != 5) {
            throw IllegalArgumentException("Read ImageSchema array data error: sub bits fail, return array size wrong")
        }

        if (bitArray[0] == 0) {
            this.descriptor_lct_exists = false
        } else {
            this.descriptor_lct_exists = true
        }

        if (bitArray[1] == 0) {
            this.descriptor_lct_interlaced = false
        } else {
            this.descriptor_lct_interlaced = true
        }

        if (bitArray[2] == 0) {
            this.descriptor_lct_sort = false
        } else {
            this.descriptor_lct_sort = true
        }

        this.descriptor_lct_future = bitArray[3]

        this.descriptor_lct_size = bitArray[4]

        var lctFunc: (UInt8Stream, Schema, Schema) -> Array<UInt8> = mUnit8.readArray(3, totalOrFunc, isImage: true)
        let conditional_inside: (UInt8Stream, Schema, Schema) -> Unit = conditional(lctFunc, conditionFunc_lct,
            isImage: true)

        conditional_inside(mStream, result, parent)

        var dataMinCodeSizeFunc = mUnit8.readByte()
        this.data_minCodeSize = dataMinCodeSizeFunc(mStream)

        this._data_blocks = SubBlocksSchema.blocks(mStream)

        result.framesArray.add(this)
    }

    func totalOrFunc(parent: Schema): Int64 {
        var imageSchema = (parent as ImageSchema).getOrThrow()
        var total: Int64 = Int64(exp2(Float64(imageSchema.descriptor_lct_size + 1)))
        return total
    }
    func conditionFunc_lct(parent: Schema): Bool {
        if (parent.getTypeCode() == 4) {
            var imageSchema = (parent as ImageSchema).getOrThrow()
            return imageSchema.descriptor_lct_exists
        }
        return false
    }

    /**
     * Get the constant corresponding to the actual type of the current schema.
     *
     * @return Type of Int8, The constant corresponding to the current schema type.
     */
    public func getTypeCode(): Int8 {
        return TYPT_CODE
    }
}

class TextSchema <: Schema {
    let TYPT_CODE: Int8 = 5

    var text_codes: Array<UInt8> = Array<UInt8>()
    var text_blockSize: UInt8 = 0

    var text_preData: Array<UInt8> = Array<UInt8>()

    var text_blocks: Array<UInt8> = Array<UInt8>()

    var mStream: UInt8TypedArray = UInt8TypedArray()
    var mUnit8: GIFUnit8 = GIFUnit8(mStream)

    var hasCallConditional: Bool = false

    func conditionFunc(stream: UInt8TypedArray): Bool {
        let peekBytesFunc: (UInt8TypedArray) -> Array<UInt8> = mUnit8.peekBytes(2)
        let codes: Array<UInt8> = peekBytesFunc(stream)

        if (codes.size <= 0) {
            return false
        } else if (codes.size == 1) {
            return codes[0] == 0x21
        }

        return codes[0] == 0x21 && codes[1] == 0x01
    }

    /**
     * Return to convert the instance into a string and return.
     *
     * @return Type of String, converted String.
     */
    public func toString(): String {
        return "\n[4-ImageSchema] = " + "{text_codes.size: ${text_codes.size}}, {text_blockSize: ${text_blockSize}}, \n" +
            "{text_preData.size: ${text_preData.size}}, {text_blocks.size: ${text_blocks.size}}\n\n\n"
    }

    /**
     * Parse the data in the binary stream of gif according to the data processing method in the current schema's actual type.
     *
     * @param str - Type of UInt8TypedArray, GIF image data stream encapsulation instance to be parsed.
     * @param str - Type of Schema, The currently parsed schema object.
     * @param str - Type of Schema, Last parsed schema object.
     */
    public func parse(mStream: UInt8TypedArray, result: Schema, parent: Schema): Unit {
        this.mUnit8 = GIFUnit8(mStream)
        this.mStream = mStream

        if (!hasCallConditional) {
            let conditional_inside: (UInt8Stream, Schema, Schema) -> Unit = conditional(this, conditionFunc)
            hasCallConditional = true
            conditional_inside(mStream, result, this)
            return
        }

        var textCodesFunc = mUnit8.readBytes(2)
        this.text_codes = textCodesFunc(mStream)

        var textBlockSizeFunc = mUnit8.readByte()
        this.text_blockSize = textBlockSizeFunc(mStream)

        this.text_preData = preDataFunc(mStream, parent)

        this.text_blocks = SubBlocksSchema.blocks(mStream)

        result.framesArray.add(this)
    }

    func preDataFunc(stream: UInt8TypedArray, parent: Schema) {
        var textSchema = (parent as TextSchema).getOrThrow()
        var readBytesFunc = mUnit8.readBytes(Int64(textSchema.text_blockSize))
        return readBytesFunc(stream)
    }

    /**
     * Get the constant corresponding to the actual type of the current schema.
     *
     * @return Type of Int8, The constant corresponding to the current schema type.
     */
    public func getTypeCode(): Int8 {
        return TYPT_CODE
    }
}

class ApplicationSchema <: Schema {
    let TYPT_CODE: Int8 = 2

    var application_codes: Array<UInt8> = Array<UInt8>()
    var application_blockSize: UInt8 = 0

    var application_id: String = ""

    var application_blocks: Array<UInt8> = Array<UInt8>()

    var mStream: UInt8TypedArray = UInt8TypedArray()
    var mUnit8: GIFUnit8 = GIFUnit8(mStream)

    var hasCallConditional: Bool = false

    /**
     * Return to convert the instance into a string and return.
     *
     * @return Type of String, converted String.
     */
    public func toString(): String {
        return "\n[2-ApplicationSchema] = " + "{application_codes.size: ${application_codes.size}}, \n" +
            "{application_blockSize: ${application_blockSize}}, {application_id: ${application_id}}, \n" +
            "{application_blocks.size: ${application_blocks.size}\n"
    }

    func conditionFunc(stream: UInt8TypedArray): Bool {
        let peekBytesFunc: (UInt8TypedArray) -> Array<UInt8> = mUnit8.peekBytes(2)
        let codes: Array<UInt8> = peekBytesFunc(stream)
        return codes[0] == 0x21 && codes[1] == 0xff
    }

    /**
     * Parse the data in the binary stream of gif according to the data processing method in the current schema's actual type.
     *
     * @param str - Type of UInt8TypedArray, GIF image data stream encapsulation instance to be parsed.
     * @param str - Type of Schema, The currently parsed schema object.
     * @param str - Type of Schema, Last parsed schema object.
     */
    public func parse(mStream: UInt8TypedArray, result: Schema, parent: Schema): Unit {
        this.mUnit8 = GIFUnit8(mStream)
        this.mStream = mStream

        if (!hasCallConditional) {
            let conditional_inside: (UInt8Stream, Schema, Schema) -> Unit = conditional(this, conditionFunc)
            hasCallConditional = true
            conditional_inside(mStream, result, this)
            return
        }

        var applicationCodesFunc = mUnit8.readBytes(2)
        this.application_codes = applicationCodesFunc(mStream)

        var blockSizeFunc = mUnit8.readByte()
        this.application_blockSize = blockSizeFunc(mStream)

        this.application_id = idFunc(mStream, parent)

        this.application_blocks = SubBlocksSchema.blocks(mStream)

        result.framesArray.add(this)
    }

    func idFunc(stream: UInt8TypedArray, parent: Schema): String {
        var parentSchema = (parent as ApplicationSchema).getOrThrow()
        let readStringFunc: (UInt8TypedArray) -> String = mUnit8.readString(Int64(parentSchema.application_blockSize))
        return readStringFunc(stream)
    }

    /**
     * Get the constant corresponding to the actual type of the current schema.
     *
     * @return Type of Int8, The constant corresponding to the current schema type.
     */
    public func getTypeCode(): Int8 {
        return TYPT_CODE
    }
}

class CommentSchema <: Schema {
    let TYPT_CODE: Int8 = 3

    var comment_codes: Array<UInt8> = Array<UInt8>()
    var comment_blocks: Array<UInt8> = Array<UInt8>()

    var mStream: UInt8TypedArray = UInt8TypedArray()
    var mUnit8: GIFUnit8 = GIFUnit8(mStream)

    var hasCallConditional: Bool = false

    func conditionFunc(stream: UInt8TypedArray): Bool {
        let peekBytesFunc: (UInt8TypedArray) -> Array<UInt8> = mUnit8.peekBytes(2)
        let codes: Array<UInt8> = peekBytesFunc(stream)
        return codes[0] == 0x21 && codes[1] == 0xfe
    }

    /**
     * Return to convert the instance into a string and return.
     *
     * @return Type of String, converted String.
     */
    public func toString(): String {
        return "\n[3-CommentSchema] = " +
            "{comment_codes.size: ${comment_codes.size}}, {comment_blocks.size: ${comment_blocks.size}}\n\n\n"
    }

    /**
     * Parse the data in the binary stream of gif according to the data processing method in the current schema's actual type.
     *
     * @param str - Type of UInt8TypedArray, GIF image data stream encapsulation instance to be parsed.
     * @param str - Type of Schema, The currently parsed schema object.
     * @param str - Type of Schema, Last parsed schema object.
     */
    public func parse(mStream: UInt8TypedArray, result: Schema, parent: Schema): Unit {
        this.mUnit8 = GIFUnit8(mStream)
        this.mStream = mStream

        if (!hasCallConditional) {
            let conditional_inside: (UInt8Stream, Schema, Schema) -> Unit = conditional(this, conditionFunc)
            hasCallConditional = true
            conditional_inside(mStream, result, this)
            return
        }

        var commentCodesFunc = mUnit8.readBytes(2)
        this.comment_codes = commentCodesFunc(mStream)

        this.comment_blocks = SubBlocksSchema.blocks(mStream)

        result.framesArray.add(this)
    }

    /**
     * Get the constant corresponding to the actual type of the current schema.
     *
     * @return Type of Int8, The constant corresponding to the current schema type.
     */
    public func getTypeCode(): Int8 {
        return TYPT_CODE
    }
}
