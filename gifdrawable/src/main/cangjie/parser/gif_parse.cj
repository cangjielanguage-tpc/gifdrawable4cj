/**
 * @file This file implements decoder related functions.
 */
package gifdrawable.parser

/**
 * Parse the dynamic graph binary array and encapsulate it into a Schema structure.
 *
 * @param byteData - Type of Array<UInt8>. GIF dynamic image binary source data..
 *
 * @return Type of Schema. Encapsulation and parsing of binary source data for dynamic graphs.
 */
public func parseGIF(byteData: Array<UInt8>): Schema {
    let stream: UInt8TypedArray = UInt8TypedArray(byteData, 0)
    let schema: GIFSchema = GIFSchema()
    return parse(stream, schema, schema, schema)
}

/**
 * Generate patch.
 *
 * @param image - Type of GIFFrame.
 * @param flagSwapRB - Type of Bool, Swap R & B when generating patches.
 *
 * @return Type of Array<UInt8>. Patch information after color conversion, used for drawing.
 */
public func generatePatch(image: GIFFrame, flagSwapRB!: Bool = false): Array<UInt8> {
    var pixels: Array<UInt8> = image.pixels

    var totalPixels: Int64 = pixels.size
    var patchData: Array<UInt8> = Array<UInt8>(totalPixels * 4, repeat: 0)

    var colorTable: Array<UInt8> = image.colorTable
    let colorTableLen: Int64 = colorTable.size

    for (i in 0..totalPixels) {
        let pos: Int64 = i * 4
        let colorIndex: Int64 = Int64(pixels[i])

        var color0: UInt8 = 0
        var color1: UInt8 = 0
        var color2: UInt8 = 0
        if (colorTableLen > colorIndex * 3) {
            color0 = colorTable[colorIndex * 3]
        }
        if (colorTableLen > (colorIndex * 3 + 1)) {
            color1 = colorTable[colorIndex * 3 + 1]
        }
        if (colorTableLen > (colorIndex * 3 + 2)) {
            color2 = colorTable[colorIndex * 3 + 2]
        }

        if (flagSwapRB) {
            patchData[pos] = color2
            patchData[pos + 1] = color1
            patchData[pos + 2] = color0
        } else {
            patchData[pos] = color0
            patchData[pos + 1] = color1
            patchData[pos + 2] = color2
        }

        var num: UInt8 = 0
        if (colorIndex != Int64(image.transparentIndex)) {
            num = 255
        }
        patchData[pos + 3] = num
    }

    return patchData
}

/**
 * Parse ImageSchema and GCESchema, encapsulate them as GIFFrame data types.
 *
 * @param gceSchema - Type of Schema. Graphic Control Extension.
 * @param imageSchema - Type of Schema. Image Descriptor.
 * @param gct - Type of Array<UInt8>. Global Color Table.
 * @param buildImagePatch - Type of Bool. Whether to build Image Patch.
 *
 * @return Type of GIFFrame.
 */
public func decompressFrame(gceSchema: Schema, imageSchema: Schema, gct: Array<UInt8>, buildImagePatch: Bool): GIFFrame {
    var hasImageSchema: Bool = false
    var hasGceSchema: Bool = false
    var gce: GCESchema = GCESchema()
    var image: ImageSchema = ImageSchema()

    if (gceSchema.getTypeCode() == 1) {
        hasGceSchema = true
        gce = (gceSchema as GCESchema).getOrThrow()
    }
    if (imageSchema.getTypeCode() == 4) {
        hasImageSchema = true
        image = (imageSchema as ImageSchema).getOrThrow()
    }

    var resultImage: GIFFrame = GIFFrame()
    if (!hasImageSchema) {
        return resultImage
    }

    var totalPixels: Int64 = Int64(image.descriptor_width) * Int64(image.descriptor_height)

    var pixels: Array<UInt8> = lzw(image.data_minCodeSize, image._data_blocks, totalPixels)

    if (image.descriptor_lct_interlaced) {
        pixels = deinterlace(pixels, Int64(image.descriptor_width))
    }

    resultImage.pixels = pixels
    resultImage.dims = Dims(
        width: Int32(image.descriptor_width),
        height: Int32(image.descriptor_height),
        top: Int32(image.descriptor_top),
        left: Int32(image.descriptor_left)
    )

    if (image.descriptor_lct_exists) {
        resultImage.colorTable = image._lct
    } else {
        resultImage.colorTable = gct
    }

    if (hasGceSchema) {
        if (gce.gce_delay == 0) {
            resultImage.delay = 100
        } else {
            resultImage.delay = Int64(gce.gce_delay) * 10
        }

        resultImage.disposalType = Int32(gce.gce_extras_disposal)

        if (gce.gce_extras_transparentColorGiven) {
            resultImage.transparentIndex = Int32(gce.gce_transparentColorIndex)
        }
    }

    if (buildImagePatch) {
        resultImage.patch = generatePatch(resultImage)
    }

    return resultImage
}

/**
 * Parse the Schema structure and encapsulate it into a GIFFrame array.
 *
 * @param parsedGif - Type of GIFSchema. Encapsulated data structure after parsing binary source data of dynamic graphs.
 * @param buildImagePatches - Type of Bool. Whether to build Image Patches.
 *
 * @return Type of Array<GIFFrame>.
 */
public func decompressFrames(parsedGif: GIFSchema, buildImagePatches: Bool): Array<GIFFrame> {
    let len: Int64 = parsedGif._frames.size
    if (len <= 0) {
        return Array<GIFFrame>()
    }

    let frames: Array<Schema> = parsedGif._frames
    let gct: Array<UInt8> = parsedGif._gct

    let res: ArrayList<GIFFrame> = ArrayList<GIFFrame>()
    var index: Int64 = 0

    var i: Int64 = 0
    var schema: Schema = Schema()
    while (i < len) {
        let frame: Schema = frames[i]
        if (frame.getTypeCode() == 1 && (i + 1) < len) {
            for (next in (i + 1)..len) {
                if (frames[next].getTypeCode() == 4) {
                    res.add(decompressFrame(frame, frames[next], gct, buildImagePatches))
                    i = next
                    break
                }
            }
        } else if (frame.getTypeCode() == 4) {
            res.add(decompressFrame(schema, frame, gct, buildImagePatches))
        }
        i++
    }

    return res.toArray()
}

/**
 * Parse the dynamic graph binary array and encapsulate it as an Array<GIFFrame>.
 *
 * @param arraybuffer - Type of Array<UInt8>. GIF dynamic image binary source data..
 * @param patchRule - Type of Option<Func>. Can allow users to manipulate pixels.
 *
 * @return Type of Array<GIFFrame>.
 */
public func parseBufferToFrame(arraybuffer: Array<UInt8>, patchRule: ?(Array<GIFFrame>) -> Array<GIFFrame>): Array<GIFFrame> {
    let schema: Schema = parseGIF(arraybuffer)
    let gif: GIFSchema = (schema as GIFSchema).getOrThrow()

    let origins: Array<GIFFrame> = decompressFrames(gif, false)

    match (patchRule) {
        case Some(patchRuleFunc) =>
            // If users have requirements for pixel operations, they can replace them themselves
            return patchRuleFunc(origins)
        case None => ()
    }
    return prePatchGIF(origins, Option<(GIFFrame) -> Array<UInt8>>.None)
}

/**
 * Crop the pixels array according to its width and concatenate it according to special requirements [length unchanged, order changed].
 *
 * @param pixels - Type of Array<UInt8>. Pixel array data.
 * @param width - Type of Int64. Crop pixel width.
 *
 * @return Type of Array<UInt8>. Cropped pixel array.
 */
public func deinterlace(pixels: Array<UInt8>, width: Int64): Array<UInt8> {
    var newPixels: Array<UInt8> = Array<UInt8>(pixels.size, repeat: 0)
    var rows: Int64 = pixels.size / width

    var quyu: Int64 = pixels.size % width
    if (quyu > 0) {
        rows += 1
    }

    func cpRow(toRow: Int64, fromRow: Int64) {
        var len: Int64 = ((fromRow + 1) * width) - (fromRow * width)
        if (len > (pixels.size - (fromRow * width))) {
            len = pixels.size - (fromRow * width)
        }

        let fromPixels: Array<UInt8> = pixels.slice(fromRow * width, len)
        fromPixels.copyTo(newPixels, 0, toRow * width, len)
    }

    var offsets: Array<Int64> = [0, 4, 2, 1]
    var steps: Array<Int64> = [8, 8, 4, 2]
    var fromRow: Int64 = 0

    for (pass in 0..4) {
        var toRow: Int64 = offsets[pass]
        while (toRow < rows) {
            // Crop the pixels array according to its width and
            // concatenate it according to special requirements [length unchanged, order changed]
            cpRow(toRow, fromRow)
            fromRow++
            toRow += steps[pass]
        }
    }

    return newPixels
}
