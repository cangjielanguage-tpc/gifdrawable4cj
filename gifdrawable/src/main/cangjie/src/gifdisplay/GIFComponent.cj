/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2023-2024. All rights resvered.
 */
package gifdrawable.gifdisplay

import ohos.state_manage.*
import ohos.state_macro_manage.*

//@Concurrent
public func parseByTaskpool(buffer: Array<UInt8>): Array<GIFFrame> {
    let images: Array<GIFFrame> = parseBufferToFrame(buffer, Option<(Array<GIFFrame>) -> Array<GIFFrame>>.None)
    return images
}

/**
 * GIFComponent A user-defined component.
 */
@Component
public class GIFComponent {
    @Watch[watchModel] @Link var model: ControllerOptions
    @Watch[watchAutoPlay] @Link var autoPlay: Bool
    @Watch[watchResetGif] @Link var resetGif: Bool

    var bindScroller: ?Bool = None

    private let canvasSettings: RenderingContextSettings = RenderingContextSettings(antialias: true)
    private let canvasContext: CanvasRenderingContext2D = CanvasRenderingContext2D(this.canvasSettings)

    // 当前帧数位置
    private var frameIndex: Int64 = 0
    // gif的帧长度
    private var frameLength: Int64 = 0

    // 当前用户设置组件宽
    @Link
    var canvasWidth: Float64 = 0.0
    // 当前用户设置组件高
    @Link
    var canvasHeight: Float64 = 0.0
    private var lastWidth: Float64 = 0.0
    private var lastHeight: Float64 = 0.0

    // 第一帧图片宽度
    private var g1Width: Float64 = 0.0
    // 第一帧图片高度
    private var g1Height: Float64 = 0.0

    // 定时器ID
    //private var timerId: Int64 = 0
    private var timer: ?Timer = None

    // 缩放 组件/图片 宽度比
    private var scaleW: Float64 = 1.0
    // 缩放 组件/图片 高度比
    private var scaleH: Float64 = 1.0

    // 完整gif播放时间
    private var gifLoopDuration: Int64 = 0
    private var startGifLoopTime: Int64 = 0
    private var endGifLoopTime: Int64 = 0

    // 开始到指定位置的播放时间
    private var gifPosFrameDuration: Int64 = 0
    private var startPosFrameTime: Int64 = 0
    private var endPosFrameTime: Int64 = 0

    private var canvasReady: Bool = false
    private var onReadyNext: () -> Unit = funcUnitToUnit
    private var firstDrawFlag: Bool = false

    func build() {
        Canvas(this.canvasContext)
          .width(canvasWidth)
          .height(canvasHeight)
          .onAreaChange({ oldValue, newValue =>
//            this.canvasWidth = newValue.width
//            this.canvasHeight = newValue.height
            // 宽或者高为0,无需绘制
            if (!(this.canvasWidth <= 0.0 || this.canvasHeight <= 0.0)) {
                if ((this.canvasWidth != this.lastWidth || this.canvasHeight != this.lastHeight) || this.firstDrawFlag) {
                    this.firstDrawFlag = false
                    this.lastWidth = this.canvasWidth
                    this.lastHeight = this.canvasHeight
                    this.readyParseGIF()
                }
            }
          })
        .onReady({ =>
            this.canvasReady = true
            //if (this.onReadyNext) {
                this.onReadyNext()
                this.onReadyNext = funcUnitToUnit
            //}
        })
    }

    func watchAutoPlay(): Unit {
        if (this.autoPlay) {
            this.renderFrames()
        }
    }

    func watchResetGif(): Unit {
        //clearTimeout(this.timerId)
        if (let Some(v) <- this.timer) {
            v.cancel()
        }
        this.canvasContext.clearRect(0.0, 0.0, this.canvasWidth, this.canvasHeight)
        this.frameIndex = 0
        this.gifPosFrameDuration = 0
        this.gifLoopDuration = 0
        this.renderFrames()
    }

    func watchModel() {
        this.whetherWaitSize(Option<Bool>.None)
    }

    func aboutToAppear() {
        this.canvasReady = false
        this.whetherWaitSize(true)
    }

    func whetherWaitSize(drawFirst: Option<Bool>) {
        if (this.canvasWidth <= 0.0 || this.canvasHeight <= 0.0) {
            if (let Some(v) <- drawFirst) {
                this.firstDrawFlag = true
            }
        } else {
            // 宽高存在,可以直接绘制GIF
            //this.runNextFunction((): Unit => this.readyParseGIF())
            this.runNextFunction(this.readyParseGIF)
        }
    }

    func aboutToDisappear() {
        if (let Some(v) <- this.timer) {
            v.cancel()
        }
    }

    func onPageShow(): Unit {}

    func onPageHide(): Unit {}

    //func onBackPress(): Unit {}

    private func readyParseGIF(): Unit {

        // 保证当前model存在,并且有帧数据 才会执行后续绘制
        //if (!!!this.model || !!!this.model.getFrames() || !!!this.model.getFrames()[0])
        if (this.model.getFrames().size <= 0) {
            return
        }

        // clear timeout
        //clearTimeout(this.timerId)
        if (let Some(v) <- this.timer) {
            v.cancel()
        }

        //重新加载绘制动画时先清空画布，防止动画重新重叠
        //this.canvasContext.resetTransform()
        this.canvasContext.setTransform(0, 0, 0, 0, 0, 0)
        //this.canvasContext.clearRect(0, 0, this.canvasContext.width, this.canvasContext.height)
        this.canvasContext.clearRect(0.0, 0.0, this.canvasWidth, this.canvasHeight)

        this.frameIndex = 0
        this.frameLength = this.model.getFrames().size

        if (this.model.getOpenHardware()) {
            this.g1Width = px2vp(this.model.getFrames()[0].dims.left) + px2vp(this.model.getFrames()[0].dims.width)
            this.g1Height = px2vp(this.model.getFrames()[0].dims.top) + px2vp(this.model.getFrames()[0].dims.height)
        } else {
            this.g1Width = px2vp(this.model.getFrames()[0].dims.left) + px2vp(this.model.getFrames()[0].dims.width)
            this.g1Height = px2vp(this.model.getFrames()[0].dims.top) + px2vp(this.model.getFrames()[0].dims.height)
        }

        this.scaleW = this.canvasWidth / (this.g1Width * 1.0)
        this.scaleH = this.canvasHeight / (this.g1Height * 1.0)

        if (this.isSeekTo()) {
            this.drawSeekToFrame()
        } else {
            this.renderFrames()
        }
    }

    /*
     * 判断用户是否设置了直接展示第几帧画面。
     */
    private func isSeekTo(): Bool {
        //if (this.model.getSeekTo() != null && this.model.getSeekTo() >= 0)
        if (this.model.getSeekTo() >= 0) {
          return true
        }
        return false
    }

    /*
     * 绘制直接到第几帧方法，由于gif非第一帧数据可能是不全的，这里采用逐帧渲染的方式来绘制保证图像的完整性
     */
    private func drawSeekToFrame(): Unit {
        this.autoPlay = false

        let seekIndex: Int64 = if (this.model.getSeekTo() < this.model.getFrames().size) {
            this.model.getSeekTo()
        } else {
            this.model.getFrames().size - 1
        }

        if (this.model.getOpenHardware()) {
            this.frameIndex = seekIndex
            this.drawFrame()
        } else {
            for (i in 0..this.model.getSeekTo()) {
                this.frameIndex = i
                this.drawFrame()
            }
        }
    }

    private func runNextFunction(nextFunction: () -> Unit): Unit {
        if (!this.canvasReady) {
            this.onReadyNext = nextFunction
        } else {
            nextFunction()
        }
    }

    private func renderFrames(): Unit {
        // 保证model存在,并且帧数有数据
        //if (!!!this.model || !!!this.model.getFrames())
        if (this.model.getFrames().size <= 0) {
            return
        }
        let start: Int64 = SystemDateTime.getTime()
        if (this.frameIndex == 0) {
            // 如果是第一帧，我们只从开始渲染前记录时间
            this.startPosFrameTime = start
            this.startGifLoopTime = start
        }
        // draw Frame
        this.drawFrame()

        // 记录渲染结束时间点
        let end: Int64 = SystemDateTime.getTime()
        let diff: Int64 = end - start

        if (this.autoPlay) {
            //确保指定帧存在，用于动画重绘
            //if (!!!this.model.getFrames()[this.frameIndex])
            if (this.model.getFrames().size <= this.frameIndex) {
                return
            }
            // 理论上该帧在屏幕上保留的时间
            var stayTime: Int64 = this.model.getFrames()[this.frameIndex].delay
            if (this.model.getSpeedFactor() > 0) {
                stayTime = this.model.getFrames()[this.frameIndex].delay / Int64(this.model.getSpeedFactor() * 1)
            }
            if (this.model.getSpeedFactor() < 0) {
                stayTime = this.model.getFrames()[this.frameIndex].delay * Int64(abs(this.model.getSpeedFactor()) * 1)
            }
            // 减去程序执行消耗，剩余的准确延迟时间
            let delayTime: Int64 = Int64(max(0.0, floor(Float64(stayTime - diff))))

            this.endGifLoopTime = end
            // 当前gif到第N帧,所对应的N渲染时间，和N-1的停留时间。（第一帧只有渲染时间没有停留时间）
            let loopStayTime = this.endGifLoopTime - this.startGifLoopTime
            this.startGifLoopTime = end

            // 整个gif累计的时长
            this.gifLoopDuration += loopStayTime

            // 返回gif一次循环结束回调，并且把当前循环的时间给出
            //if ((this.frameIndex == (this.frameLength - 1)) && this.model.getLoopFinish()) {
            if (this.frameIndex == (this.frameLength - 1)) {
                this.model.getLoopFinish()(this.gifLoopDuration)
                this.gifLoopDuration = 0
            }

            if (this.frameIndex < this.model.getPosition()) {
                this.endPosFrameTime = end
                // 当前gif到第N帧,所对应的N渲染时间，和N-1的停留时间。（第一帧只有渲染时间没有停留时间）
                let posStayTime = this.endPosFrameTime - this.startPosFrameTime
                this.startPosFrameTime = end

                // 在position中累计的时长
                this.gifPosFrameDuration += posStayTime
            }

            //if (this.frameIndex == (this.model.getPosition() - 1) && this.model.getPositionFinish()) {
            if (this.frameIndex == (this.model.getPosition() - 1)) {
                this.model.getPositionFinish()(this.gifPosFrameDuration)
                this.gifPosFrameDuration = 0
            }

            // update the frame index
            this.frameIndex++
            if (this.frameIndex >= this.frameLength) {
                this.frameIndex = 0
            }

            //this.timerId = setTimeout(() => {
            //    this.renderFrames()
            //}, delayTime)
            let millisecond: Duration = Duration.millisecond * delayTime
            this.timer = Timer.once(millisecond, { => this.renderFrames() })
        }
    }

    private func drawFrame(): Unit {
        // 保证model存在,并且帧数有数据
        //if (!!!this.model || !!!this.model.getFrames())
        if (this.model.getFrames().size <= 0) {
            return
        }
        // get current frame
        //let frame: GIFFrame = this.model.getFrames()[this.frameIndex]
        //if (!frame || !this.canvasContext) {
        if (this.frameIndex >= this.model.getFrames().size) {
            // 数据保护，绘制保护
            return
        }
        let frame: GIFFrame = this.model.getFrames()[this.frameIndex]

        if (let Some(v) <- frame.drawPixelMap) {
            this.canvasDrawPixelMap(frame, v)
        }
    }

    // 具体绘制过程
    private func canvasDrawPixelMap(frame: GIFFrame, pixelmap: PixelMap) {
        if (this.model.getOpenHardware()) {
//            this.canvasContext.clearRect(0.0, 0.0, this.canvasWidth, this.canvasHeight)
            this.preScaleType()
            this.canvasContext.drawImage(pixelmap, px2vp(frame.dims.left), px2vp(frame.dims.top))
        } else {
            var disposal: Int32 = 0
            // disposal value is from preFrame
            if (this.frameIndex >= 1) {
                let preFrame: GIFFrame = this.model.getFrames()[this.frameIndex-1]
                disposal = preFrame.disposalType
            }
            let DISPOSE_RestoreBackground: Int32 = 2
            if (disposal == DISPOSE_RestoreBackground) {
                this.canvasContext.clearRect(0.0, 0.0, px2vp(frame.dims.left) + px2vp(frame.dims.width), px2vp(frame.dims.top) + px2vp(frame.dims.height))
            }
            this.preScaleType()
            this.canvasContext.drawImage(pixelmap, px2vp(frame.dims.left), px2vp(frame.dims.top))
        }
    }

    private func drawFIT_START(): Unit {
        //let minScale = this.scaleW >= this.scaleH ? this.scaleH : this.scaleW
        let minScale = if (this.scaleW >= this.scaleH) {
            this.scaleH
        } else {
            this.scaleW
        }
        this.canvasContext.setTransform(minScale, 0.0, 0.0, minScale, 0.0, 0.0)
    }

    private func drawFIT_END(): Unit {
        //let minScale = this.scaleW >= this.scaleH ? this.scaleH : this.scaleW
        let minScale = if (this.scaleW >= this.scaleH) {
            this.scaleH
        } else {
            this.scaleW
        }
        this.canvasContext.setTransform(minScale, 0.0, 0.0, minScale, 0.0, 0.0)
        this.canvasContext.translate((this.canvasWidth - this.g1Width * minScale) / (minScale * 1.0), (this.canvasHeight - this.g1Height * minScale) / (minScale * 1.0))
    }

    private func drawFIT_CENTER(): Unit {
        //let minScale = this.scaleW >= this.scaleH ? this.scaleH : this.scaleW
        let minScale = if (this.scaleW >= this.scaleH) {
            this.scaleH
        } else {
            this.scaleW
        }
        this.canvasContext.setTransform(minScale, 0.0, 0.0, minScale, 0.0, 0.0)
        this.canvasContext.translate((this.canvasWidth - this.g1Width * minScale) / (minScale * 2.0), (this.canvasHeight - this.g1Height * minScale) / (minScale * 2.0))
    }

    private func drawCENTER(): Unit {
        this.canvasContext.setTransform(1.0, 0.0, 0.0, 1.0, (this.canvasWidth - this.g1Width) / (2.0), (this.canvasHeight - this.g1Height) / (2.0))
    }

    private func drawCENTER_CROP(): Unit {
        let maxScale = if (this.scaleW >= this.scaleH) { this.scaleW } else { this.scaleH }
        this.canvasContext.setTransform(maxScale, 0.0, 0.0, maxScale, 0.0, 0.0)
        this.canvasContext.translate((this.canvasWidth - this.g1Width * maxScale) / (maxScale * 2.0), (this.canvasHeight - this.g1Height * maxScale) / (maxScale * 2.0))
    }

    private func drawFIT_XY(): Unit {
        this.canvasContext.setTransform(this.scaleW, 0.0, 0.0, this.scaleH, 0.0, 0.0)
    }

    private func drawCENTER_INSIDE(): Unit {
        let minScale = if (this.scaleW >= this.scaleH) { this.scaleH } else { this.scaleW }
        if (minScale < 1.0) {
            let minScale = if (this.scaleW >= this.scaleH) { this.scaleH } else { this.scaleW }
            this.canvasContext.setTransform(minScale, 0.0, 0.0, minScale, 0.0, 0.0)
            this.canvasContext.translate((this.canvasWidth - this.g1Width * minScale) / (minScale * 2.0), (this.canvasHeight - this.g1Height * minScale) / (minScale * 2.0))
        } else {
            this.canvasContext.setTransform(1.0, 0.0, 0.0, 1.0, (this.canvasWidth - this.g1Width) / (2.0), (this.canvasHeight - this.g1Height) / (2.0))
        }
    }

    private func preScaleType(): Unit {
        let scaleType: ScaleType = this.model.getScaleType()
        match (scaleType) {
            case FIT_START => this.drawFIT_START()
            case FIT_END => this.drawFIT_END()
            case FIT_CENTER => this.drawFIT_CENTER()
            case CENTER => this.drawCENTER()
            case CENTER_CROP => this.drawCENTER_CROP()
            case FIT_XY => this.drawFIT_XY()
            case CENTER_INSIDE => this.drawCENTER_INSIDE()
            case _ => this.drawFIT_CENTER()
        }
    }
}

func funcUnitToUnit(): Unit {}

func funcOptionInt64ToUnit(num: Option<Int64>): Unit {}

func px2vp(px: Int32): Float64 {
    return Float64(px * 160) / Float64(getDefaultDisplaySync().densityDPI)
}
