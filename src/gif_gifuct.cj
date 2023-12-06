/*
 * Copyright (c) Cangjie Library Team 2023-2023. All rights reserved.
 * Description: 
 */

package gifdrawable4cj

public class Gifuct {

    public func deinterlace(pixels: Array<UInt8>, width: Int64): Array<UInt8> {
        var oldPixelList: HashMap<Int64, Array<UInt8>> = HashMap<Int64, Array<UInt8>>()
        var rows: Int64 = pixels.size / width

        for (i in 0..rows) {
            var rowData: Array<UInt8> = pixels.slice(i * width, width)
            oldPixelList.put(i, rowData)
        }

        var offsets: Array<Int64> = [0, 4, 2, 1]
        var steps: Array<Int64> = [8, 8, 4, 2]
        var fromRow: Int64 = 0

        for (pass in 0..4) {
            var toRow: Int64 = offsets[pass] 
            while (toRow < rows) {
                var newRows: Array<UInt8> = oldPixelList.get(fromRow).getOrThrow()
                oldPixelList.put(toRow, newRows)
                fromRow ++
                toRow += steps[pass]
            }
        }

        var newPixels: Array<UInt8> = Array<UInt8>(pixels.size, item: 0)

        for (i in 0..rows) {
            var rowData: Array<UInt8> = oldPixelList.get(i).getOrThrow()
            for (j in 0..width) {
                newPixels[i*width + j] = rowData[j]
            }
        }
        
        return newPixels
    }
}