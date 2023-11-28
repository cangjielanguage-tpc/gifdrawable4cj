/*
 * Copyright (c) Cangjie Library Team 2023-2023. All rights reserved.
 */

package gifdrawable4cj

public enum ScaleType {
    | FIT_START
    | FIT_END
    | FIT_CENTER
    | CENTER
    | CENTER_CROP
    | FIT_XY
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