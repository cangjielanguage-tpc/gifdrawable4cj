/**
 * @file This file is parse the data in the binary stream of gif and encapsulate it into a schema structure.
 */
package gifdrawable.parser

/**
 * Parse the data in the binary stream of gif and encapsulate it into a schema structure.
 *
 * @param stream - Type of UInt8TypedArray. Gif's binary data stream.
 * @param loops - Type of Array<UInt8>. The processing sorting method of the 5 subclasses of data processing flow in the Scheme when representing the data in the loop processing flow.
 * @param result - Type of Schema.
 * @param par - Type of Schema.
 *
 * @return Type of Schema.Parse the data in the binary stream of gif and encapsulate it into a schema structure.
 */
public func parse(stream: UInt8TypedArray, loops: Array<UInt8>, result: Schema, par: Schema): Schema {
    var parent: Schema = par

    if (par.getTypeCode() == -1) {
        parent = result
    }
    let schemas: Array<Schema> = [GCESchema(), ApplicationSchema(), CommentSchema(), ImageSchema(), TextSchema()]

    for (i in 0..loops.size) {
        var schema = schemas[i]
        schema.parse(stream, result, schema)
    }

    return result
}

/**
 * Parse the data in the binary stream of gif and encapsulate it into a schema structure.
 *
 * @param stream - Type of UInt8TypedArray. Gif's binary data stream.
 * @param schema - Type of Schema. According to the data processing flow in the actual type of schema, process the data in the binary stream of gif.
 * @param result - Type of Schema.
 * @param par - Type of Schema.
 *
 * @return Type of Schema.Parse the data in the binary stream of gif and encapsulate it into a schema structure.
 */
public func parse(stream: UInt8TypedArray, schema: Schema, result: Schema, par: Schema): Schema {
    var parent: Schema = par
    if (par.getTypeCode() == -1) {
        parent = result
    }
    schema.parse(stream, result, parent)
    return result
}

func parseGIFSchema(stream: UInt8TypedArray, schema: (UInt8TypedArray, Schema, Schema) -> Array<UInt8>, result: Schema,
    par: Schema): Schema {
    var parent: GIFSchema = GIFSchema()
    if (par.getTypeCode() == 0) {
        parent = (par as GIFSchema).getOrThrow()
    } else if (par.getTypeCode() == -1 && result.getTypeCode() == 0) {
        parent = (result as GIFSchema).getOrThrow()
    }
    parent._gct = schema(stream, result, parent)
    return result
}

func parseImageSchema(stream: UInt8TypedArray, schema: (UInt8TypedArray, Schema, Schema) -> Array<UInt8>,
    result: Schema, par: Schema): Schema {
    var parent: ImageSchema = ImageSchema()
    if (par.getTypeCode() == 4) {
        parent = (par as ImageSchema).getOrThrow()
    } else if (par.getTypeCode() == -1 && result.getTypeCode() == 4) {
        parent = (result as ImageSchema).getOrThrow()
    }
    parent._lct = schema(stream, result, parent)
    return result
}

/**
 * Parse the data in the binary stream of gif and encapsulate it into a schema structure.
 *
 * @param stream - Type of UInt8TypedArray. Gif's binary data stream.
 * @param schema - Type of function (UInt8TypedArray, Schema, Schema) -> Array<UInt8>. The functional code for handling data in the binary stream of gif.
 * @param result - Type of Schema.
 * @param par - Type of Schema.
 *
 * @return Type of Schema. Parse the data in the binary stream of gif and encapsulate it into a schema structure.
 */
public func parse(stream: UInt8TypedArray, schema: (UInt8TypedArray, Schema, Schema) -> Array<UInt8>, res: Schema,
    par: Schema): Schema {
    var result: Schema = res
    var parent: Schema = par
    if (par.getTypeCode() == -1) {
        parent = result
    }

    if (result.getTypeCode() == 0) {
        parseGIFSchema(stream, schema, result, parent)
    } else if (result.getTypeCode() == 4) {
        parseImageSchema(stream, schema, result, parent)
    }
    return result
}

/**
 * Process the data in the binary stream of gif using the schema data processing flow.
 *
 * @param schema - Type of Schema. Process the data in the flow using the schema data processing flow.
 * @param continueFunc - Type of function (UInt8TypedArray) -> Bool. Determine whether to process data in the stream.
 *
 * @return Type of function (UInt8TypedArray, Schema, Schema) -> Unit. Represents the internal logic of data in the actual processing flow.
 *              @param stream - Type of UInt8TypedArray, The data in the stream to be processed in a loop.
 *              @param result - Type of Schema.
 *              @param parent - Type of Schema.
 */
public func conditional(schema: Schema, conditionFunc: (UInt8TypedArray) -> Bool): (UInt8TypedArray, Schema, Schema) -> Unit {
    func conditionalInside(stream: UInt8TypedArray, result: Schema, parent: Schema): Unit {
        if (conditionFunc(stream)) {
            parse(stream, schema, result, parent)
        }
    }
    return conditionalInside
}

/**
 * Process the data in the binary stream of gif using the schema data processing flow.
 *
 * @param schema - Type of Schema. Process the data in the flow using the schema data processing flow.
 * @param continueFunc - Type of function (UInt8TypedArray, Schema, Schema) -> Bool. Determine whether to process data in the stream.
 *
 * @return Type of function (UInt8TypedArray, Schema, Schema) -> Unit. Represents the internal logic of data in the actual processing flow.
 *              @param stream - Type of UInt8TypedArray, The data in the stream to be processed in a loop.
 *              @param result - Type of Schema.
 *              @param parent - Type of Schema.
 */
public func conditional(schema: Schema, conditionFunc: (UInt8TypedArray, Schema, Schema) -> Bool): (UInt8TypedArray,
    Schema, Schema) -> Unit {
    func conditionalInside(stream: UInt8TypedArray, result: Schema, parent: Schema): Unit {
        if (conditionFunc(stream, result, parent)) {
            parse(stream, schema, result, parent)
        }
    }
    return conditionalInside
}

/**
 * Process the data in the binary stream of gif using the schema data processing flow.
 *
 * @param schema - Type of function (UInt8TypedArray, Schema, Schema) -> Array<UInt8>. The functional code for handling data in the binary stream of gif.
 * @param continueFunc - Type of function (Schema) -> Bool. Determine whether to process data in the stream.
 *
 * @return Type of function (UInt8TypedArray, Schema, Schema) -> Unit. Represents the internal logic of data in the actual processing flow.
 *              @param stream - Type of UInt8TypedArray, The data in the stream to be processed in a loop.
 *              @param result - Type of Schema.
 *              @param parent - Type of Schema.
 */
public func conditional(gct: (UInt8TypedArray, Schema, Schema) -> Array<UInt8>, conditionFunc: (Schema) -> Bool,
    isImage!: Bool = false): (UInt8TypedArray, Schema, Schema) -> Unit {
    func conditionalInside(stream: UInt8TypedArray, result: Schema, parent: Schema): Unit {
        if (isImage && conditionFunc(parent)) {
            parse(stream, gct, parent, parent)
        } else if (!isImage && conditionFunc(result)) {
            parse(stream, gct, result, parent)
        }
    }
    return conditionalInside
}

/**
 * Using the data processing flow of 5 subclasses in the schema, loop through the data in the binary stream of gif.
 *
 * @param schema - Type of Array<UInt8>. The processing sorting method of the 5 subclasses of data processing flow in the Scheme when representing the data in the loop processing flow.
 * @param continueFunc - Type of function (UInt8TypedArray) -> Bool. Determine whether to continue looping through the data in the stream to avoid infinite loops.
 *
 * @return Type of function (UInt8TypedArray, Schema) -> Unit. Represents the internal logic of data in the actual processing flow.
 *              @param stream - Type of UInt8TypedArray, The data in the stream to be processed in a loop.
 *              @param result - Type of Schema. Parent level schema.
 */
public func loop(schema: Array<UInt8>, continueFunc: (UInt8TypedArray) -> Bool): (UInt8TypedArray, Schema) -> Unit {
    func loopInside(stream: UInt8TypedArray, result: Schema): Unit {
        var lastStreamPos: Int64 = stream.pos
        while (continueFunc(stream)) {
            var newParent: Schema = Schema()
            parse(stream, schema, result, newParent)

            if (stream.pos == lastStreamPos) {
                break
            }

            lastStreamPos = stream.pos
        }
    }
    return loopInside
}

/**
 * Process GIFFrame arrays, only handle GIFFrame with no value for patches, and generate patches after processing.
 * When the parameter patchFrame is passed into the GIFFrame processing function,
 * it is processed according to the incoming logic; Otherwise, the logic processing of the generatePatch function.
 *
 * @param frames - Type of Array<GIFFrame>. The GIFFrame array to be processed.
 * @param patchFrame - Type of Option<((GIFFrame) -> Array<UInt8>)>. Customized GIFFrame processing function.
 *
 * @return Type of Array<GIFFrame>. The processed result.
 */
public func prePatchGIF(frames: Array<GIFFrame>, patchFrame: ?((GIFFrame) -> Array<UInt8>)): Array<GIFFrame> {
    if (frames.size <= 0) {
        return frames
    }

    let emptyImage: GIFFrame = GIFFrame()
    var newFrames: Array<GIFFrame> = Array<GIFFrame>(frames.size, repeat: emptyImage)
    var index: Int64 = 0

    for (i in 0..frames.size) {
        let frame: GIFFrame = frames[i]
        if (frame.patch.size > 0) {
            continue
        }
        match (patchFrame) {
            case Some(v) =>
                frame.patch = v(frame)
                frame.colorTable = Array<UInt8>()
                frame.pixels = Array<UInt8>()
                frame.transparentIndex = -1
            case None =>
                frame.patch = generatePatch(frame, flagSwapRB: true)
                frame.colorTable = Array<UInt8>()
                frame.pixels = Array<UInt8>()
                frame.transparentIndex = -1
        }
        newFrames[index] = frame
        index++
    }
    return newFrames.slice(0, index)
}
