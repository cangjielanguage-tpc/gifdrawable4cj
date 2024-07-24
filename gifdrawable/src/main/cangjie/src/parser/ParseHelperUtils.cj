/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2023-2024. All rights resvered.
 */

/**
 * @file This file implements the data processing function in GIF frames.
 */
package gifdrawable.parser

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
    var newFrames: Array<GIFFrame> = Array<GIFFrame>(frames.size, item: emptyImage)
    var index: Int64 = 0

    for(i in 0..frames.size) {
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
