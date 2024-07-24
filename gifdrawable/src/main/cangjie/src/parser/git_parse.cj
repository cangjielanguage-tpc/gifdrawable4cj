/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2023-2024. All rights resvered.
 */

/**
 * @file This file implements parse buffer to GIFFrame.
 */
package gifdrawable.parser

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
            //If users have requirements for pixel operations, they can replace them themselves
            return patchRuleFunc(origins)
        case None => ()
    }
    return prePatchGIF(origins, Option<(GIFFrame) -> Array<UInt8>>.None)
}
