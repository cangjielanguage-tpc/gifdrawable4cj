/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2023-2024. All rights resvered.
 */

package gifdrawable.parser

public enum ScaleType {
    | FIT_START     // 0 - 图像位于用户设置组件左上角显示，图像会缩放至全部展示
    | FIT_END       // 1 - 图像位于用户设置组件右下角显示，图像会缩放至全部展示
    | FIT_CENTER    // 2 - 图像位于用户设置组件居中显示，图像会缩放至全部展示
    | CENTER        // 3 - 图像绝对居中显示，不缩放
    | CENTER_CROP   // 4 - 小端，缩放至组件大小，大端裁剪超出位置
    | FIT_XY        // 5 - 图像拉伸至组件大小
    | CENTER_INSIDE // 6 - 如果图像大于组件则缩放执行FIT_CENTER,如果图像小于组件 则居中执行CENTER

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

public enum FrameDisposalType {
    // 不使用处置方法
    | DISPOSE_Nothing           // 0 - No disposal specified. The decoder is not required to take any action.
    // 不处置图形，把图形从当前位置移去
    | DISPOSE_NotResolve        // 1 - Do not dispose. The graphic is to be left in place.
    // 2 - Restore to background color. The area used by the graphic must be restored to the background color.
    // 回复到背景色
    | DISPOSE_RestoreBackground // 2 - Restore to background color. The area used by the graphic must be restored to the background color.
    | DISPOSE_PreviousStatus    // 3 - Restore to previous
}
