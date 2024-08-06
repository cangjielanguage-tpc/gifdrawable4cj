/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2023-2024. All rights resvered.
 */

package gifdrawable.parser

public enum ScaleType {
    // 0 - The image is displayed in the upper left corner of the user settings component
    //     and will be zoomed in to show it all
    | FIT_START
    // 1 - The image is displayed in the bottom right corner of the user settings component
    //     and will be zoomed in to display all of it
    | FIT_END
    // 2 - If the image is displayed in the center of the user settings component,
    //     it will be zoomed in and out for full display
    | FIT_CENTER
    // 3 - The image is displayed in absolute center without scaling
    | CENTER
    // 4 - The side that is wide, high, or short will be scaled to the size of the component,
    //     and the excess part of the longer side will be cropped
    | CENTER_CROP
    // 5 - Stretch the image to the size of the component
    | FIT_XY
    // 6 - If the image is larger than the component, perform FIT_CENTER for scaling;
    //     if the image is smaller than the component, perform CENTER for centering
    | CENTER_INSIDE

    /**
     * Get type string
     *
     * @return String Scale type string
     */
    public func getTypeString(): String {
        match (this) {
            case FIT_START => "fix_start"
            case FIT_END => "fix_end"
            case FIT_CENTER => "fix_center"
            case CENTER => "center"
            case CENTER_CROP => "center_crop"
            case FIT_XY => "fix_xy"
            case CENTER_INSIDE => "center_inside"
        }
    }
}

public enum DisposalType {
    // 0 - No disposal specified. The decoder is not required to take any action.
    | NOTHING
    // 1 - Do not dispose. The graphic is to be left in place.
    | NOTRESOLVE
    // 2 - Restore to background color. The area used by the graphic must be restored to the background color.
    | RESTOREBACKGROUND
    // 3 - Restore to previous.
    | PREVIOUSSTATUS

    /**
     * Get type int64
     *
     * @return Int64 Scale type int64
     */
    public func getIntValue(): Int32 {
        match (this) {
            case NOTHING => 0
            case NOTRESOLVE => 1
            case RESTOREBACKGROUND => 2
            case PREVIOUSSTATUS => 3
        }
    }
}
