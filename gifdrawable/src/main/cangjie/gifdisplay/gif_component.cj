package gifdrawable.gifdisplay

import ohos.state_manage.*
import ohos.state_macro_manage.*

/**
 * Analyze GIF data
 *
 * @param buffer - Type of Array<UInt8>, The data array generated from GIF images
 * @return Array<GIFFrame> - Analyze and generate an array of GIFFrame
 */
public func parseByTaskpool(buffer: Array<UInt8>): Array<GIFFrame> {
    let images: Array<GIFFrame> = parseBufferToFrame(buffer, Option<(Array<GIFFrame>) -> Array<GIFFrame>>.None)
    return images
}

/**
 * GIFComponent A user-defined component.
 */
@Component
public class GIFComponent {
    @Watch[watchModel]
    @Link
    var model: ControllerOptions

    @Watch[watchAutoPlay]
    @Link
    var autoPlay: Bool

    @Watch[watchResetGif]
    @Link
    var resetGif: Bool

    var bindScroller: ?Bool = None

    private let canvasSettings: RenderingContextSettings = RenderingContextSettings(antialias: true)
    private let canvasContext: CanvasRenderingContext2D = CanvasRenderingContext2D(this.canvasSettings)

    // Current frame position
    private var frameIndex: Int64 = 0

    // The frame length of GIF
    private var frameLength: Int64 = 0

    // The current user sets the component width
    @Link
    var canvasWidth: Float64 = 0.0

    // The current user sets the component high
    @Link
    var canvasHeight: Float64 = 0.0
    private var lastWidth: Float64 = 0.0
    private var lastHeight: Float64 = 0.0

    private var clearWidth: Float64 = 0.0
    private var clearHeight: Float64 = 0.0

    // Width of the first frame image
    private var g1Width: Float64 = 0.0
    // Height of the first frame image
    private var g1Height: Float64 = 0.0

    private var timer: ?Timer = None

    // Components/Images Width ratio
    private var scaleW: Float64 = 1.0
    // Components/Images Height ratio
    private var scaleH: Float64 = 1.0

    // Full GIF playback time
    private var gifLoopDuration: Int64 = 0
    private var startGifLoopTime: Int64 = 0
    private var endGifLoopTime: Int64 = 0

    // Play time from start to specified location
    private var gifPosFrameDuration: Int64 = 0
    private var startPosFrameTime: Int64 = 0
    private var endPosFrameTime: Int64 = 0

    private var canvasReady: Bool = false
    private var onReadyNext: () -> Unit = funcUnitToUnit
    private var firstDrawFlag: Bool = false

    func build() {
        Canvas(this.canvasContext).width(canvasWidth).height(canvasHeight).backgroundColor(0x555555).onAreaChange(
            {
                oldValue, newValue =>
                clearWidth = newValue.width
                clearHeight = newValue.height
                if (!(this.canvasWidth <= 0.0 || this.canvasHeight <= 0.0)) {
                    if ((this.canvasWidth != this.lastWidth || this.canvasHeight != this.lastHeight) || this.
                        firstDrawFlag) {
                        this.firstDrawFlag = false
                        this.lastWidth = this.canvasWidth
                        this.lastHeight = this.canvasHeight
                        this.readyParseGIF()
                    }
                }
            }
        ).onReady(
            {
                =>
                this.canvasReady = true
                this.onReadyNext()
                this.onReadyNext = funcUnitToUnit
            }
        )
    }

    func watchAutoPlay(): Unit {
        if (this.autoPlay) {
            this.renderFrames()
        }
    }

    func watchResetGif(): Unit {
        if (let Some(v) <- this.timer) {
            v.cancel()
        }
        this.canvasContext.clearRect(0.0, 0.0, clearWidth, clearHeight)
        this.frameIndex = 0
        this.gifPosFrameDuration = 0
        this.gifLoopDuration = 0
        this.renderFrames()
    }

    func watchModel() {
        this.whetherWaitSize(Option<Bool>.None)
    }

    func whetherWaitSize(drawFirst: Option<Bool>) {
        if (this.canvasWidth <= 0.0 || this.canvasHeight <= 0.0) {
            if (let Some(v) <- drawFirst) {
                this.firstDrawFlag = true
            }
        } else {
            this.runNextFunction(this.readyParseGIF)
        }
    }

    protected override func aboutToAppear() {
        this.canvasReady = false
        this.whetherWaitSize(true)
    }

    protected override func aboutToDisappear() {
        if (let Some(v) <- this.timer) {
            v.cancel()
        }
    }

    protected override func onPageShow(): Unit {}

    protected override func onPageHide(): Unit {}

    private func readyParseGIF(): Unit {
        if (this.model.getFrames().size <= 0) {
            return
        }

        if (let Some(v) <- this.timer) {
            v.cancel()
        }

        this.frameIndex = 0
        this.frameLength = this.model.getFrames().size

        if (this.model.getOpenHardware()) {
            this.g1Width = px2vp(this.model.getFrames()[0].dims.left) + px2vp(this.model.getFrames()[0].dims.width)
            this.g1Height = px2vp(this.model.getFrames()[0].dims.top) + px2vp(this.model.getFrames()[0].dims.height)
        } else {
            this.g1Width = px2vp(this.model.getFrames()[0].dims.left) + px2vp(this.model.getFrames()[0].dims.width)
            this.g1Height = px2vp(this.model.getFrames()[0].dims.top) + px2vp(this.model.getFrames()[0].dims.height)
        }

        clearWidth = max(clearWidth, max(canvasWidth, g1Width))
        clearHeight = max(clearHeight, max(canvasHeight, g1Height))

        // When reloading the animation, clear the canvas first to prevent the animation from overlapping again
        this.canvasContext.setTransform(1, 0, 0, 1, 0, 0)
        this.canvasContext.clearRect(0.0, 0.0, clearWidth, clearHeight)

        this.scaleW = this.canvasWidth / (this.g1Width * 1.0)
        this.scaleH = this.canvasHeight / (this.g1Height * 1.0)

        if (this.isSeekTo()) {
            this.drawSeekToFrame()
        } else {
            this.renderFrames()
        }
    }

    /*
     * Determine whether the user has set up direct display of the Nth frame
     */
    private func isSeekTo(): Bool {
        if (this.model.getSeekTo() >= 0) {
            return true
        }
        return false
    }

    /*
     * Directly drawing the Nth frame method
     * Due to the possibility of incomplete GIF data outside of the first frame,
     * a frame by frame rendering approach is adopted to ensure the integrity of the image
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
        if (this.model.getFrames().size <= 0) {
            return
        }
        let start: Int64 = SystemDateTime.getTime()
        if (this.frameIndex == 0) {
            // If it's the first frame, we only record the time before starting rendering
            this.startPosFrameTime = start
            this.startGifLoopTime = start
        }

        // draw Frame
        this.drawFrame()

        // Record the end time of rendering
        let end: Int64 = SystemDateTime.getTime()
        let diff: Int64 = end - start

        if (this.autoPlay) {
            // Ensure that the specified frame exists for animation redraw
            if (this.model.getFrames().size <= this.frameIndex) {
                return
            }

            // In theory, the frame needs to be retained on the screen for a certain amount of time
            var stayTime: Int64 = this.model.getFrames()[this.frameIndex].delay
            if (this.model.getSpeedFactor() > 0) {
                stayTime = this.model.getFrames()[this.frameIndex].delay / Int64(this.model.getSpeedFactor() * 1)
            }
            if (this.model.getSpeedFactor() < 0) {
                stayTime = this.model.getFrames()[this.frameIndex].delay * Int64(abs(this.model.getSpeedFactor()) * 1)
            }

            // Subtracting program execution consumption, the remaining accurate delay time
            let delayTime: Int64 = Int64(max(0.0, floor(Float64(stayTime - diff))))

            this.endGifLoopTime = end

            // The current GIF to frame N corresponds to N rendering time and N-1 dwell time.
            // The first frame only has rendering time and no dwell time
            let loopStayTime = this.endGifLoopTime - this.startGifLoopTime
            this.startGifLoopTime = end

            // The cumulative duration of the entire GIF
            this.gifLoopDuration += loopStayTime

            // Return the GIF as a callback at the end of one loop, and provide the current loop time
            if (this.frameIndex == (this.frameLength - 1)) {
                this.model.getLoopFinish()(this.gifLoopDuration)
                this.gifLoopDuration = 0
            }

            if (this.frameIndex < this.model.getPosition()) {
                this.endPosFrameTime = end

                // The current GIF to frame N corresponds to N rendering time and N-1 dwell time.
                // The first frame only has rendering time and no dwell time
                let posStayTime = this.endPosFrameTime - this.startPosFrameTime
                this.startPosFrameTime = end

                // Accumulated duration in position
                this.gifPosFrameDuration += posStayTime
            }

            if (this.frameIndex == (this.model.getPosition() - 1)) {
                this.model.getPositionFinish()(this.gifPosFrameDuration)
                this.gifPosFrameDuration = 0
            }

            // update the frame index
            this.frameIndex++
            if (this.frameIndex >= this.frameLength) {
                this.frameIndex = 0
            }

            let millisecond: Duration = Duration.millisecond * delayTime
            this.timer = Timer.once(millisecond, {=> this.renderFrames()})
        }
    }

    private func drawFrame(): Unit {
        if (this.model.getFrames().size <= 0) {
            return
        }

        if (this.frameIndex >= this.model.getFrames().size) {
            return
        }

        let frame: GIFFrame = this.model.getFrames()[this.frameIndex]

        if (let Some(v) <- frame.drawPixelMap) {
            this.canvasDrawPixelMap(frame, v)
        }
    }

    // Specific drawing process
    private func canvasDrawPixelMap(frame: GIFFrame, pixelmap: PixelMap) {
        if (this.model.getOpenHardware()) {
            this.canvasContext.clearRect(0.0, 0.0, clearWidth, clearHeight)
            this.preScaleType()
            this.canvasContext.drawImage(pixelmap, 0.0, 0.0)
        } else {
            var disposal: Int32 = 0
            if (this.frameIndex >= 1) {
                let preFrame: GIFFrame = this.model.getFrames()[this.frameIndex - 1]
                disposal = preFrame.disposalType
            }
            let DISPOSE_RestoreBackground: Int32 = 2
            if (disposal == DisposalType.RESTOREBACKGROUND.getIntValue()) {
                this.canvasContext.clearRect(0.0, 0.0, px2vp(frame.dims.left) + px2vp(frame.dims.width),
                    px2vp(frame.dims.top) + px2vp(frame.dims.height))
            }
            if (this.model.getFrames()[frameIndex].disposalType == DisposalType.PREVIOUSSTATUS.getIntValue()) {
            } else {
                this.preScaleType()
                this.canvasContext.drawImage(pixelmap, px2vp(frame.dims.left), px2vp(frame.dims.top))
            }
        }
    }

    private func drawFIT_START(): Unit {
        let minScale = if (this.scaleW >= this.scaleH) {
            this.scaleH
        } else {
            this.scaleW
        }
        this.canvasContext.setTransform(minScale, 0.0, 0.0, minScale, 0.0, 0.0)
    }

    private func drawFIT_END(): Unit {
        let minScale = if (this.scaleW >= this.scaleH) {
            this.scaleH
        } else {
            this.scaleW
        }
        this.canvasContext.setTransform(minScale, 0.0, 0.0, minScale, 0.0, 0.0)
        this.canvasContext.translate((this.canvasWidth - this.g1Width * minScale) / (minScale * 1.0),
            (this.canvasHeight - this.g1Height * minScale) / (minScale * 1.0))
    }

    private func drawFIT_CENTER(): Unit {
        let minScale = if (this.scaleW >= this.scaleH) {
            this.scaleH
        } else {
            this.scaleW
        }
        this.canvasContext.setTransform(minScale, 0.0, 0.0, minScale, 0.0, 0.0)
        this.canvasContext.translate((this.canvasWidth - this.g1Width * minScale) / (minScale * 2.0),
            (this.canvasHeight - this.g1Height * minScale) / (minScale * 2.0))
    }

    private func drawCENTER(): Unit {
        this.canvasContext.setTransform(1.0, 0.0, 0.0, 1.0, (this.canvasWidth - this.g1Width) / (2.0),
            (this.canvasHeight - this.g1Height) / (2.0))
    }

    private func drawCENTER_CROP(): Unit {
        let maxScale = if (this.scaleW >= this.scaleH) {
            this.scaleW
        } else {
            this.scaleH
        }
        this.canvasContext.setTransform(maxScale, 0.0, 0.0, maxScale, 0.0, 0.0)
        this.canvasContext.translate((this.canvasWidth - this.g1Width * maxScale) / (maxScale * 2.0),
            (this.canvasHeight - this.g1Height * maxScale) / (maxScale * 2.0))
    }

    private func drawFIT_XY(): Unit {
        this.canvasContext.setTransform(this.scaleW, 0.0, 0.0, this.scaleH, 0.0, 0.0)
    }

    private func drawCENTER_INSIDE(): Unit {
        let minScale = if (this.scaleW >= this.scaleH) {
            this.scaleH
        } else {
            this.scaleW
        }
        if (minScale < 1.0) {
            let minScale = if (this.scaleW >= this.scaleH) {
                this.scaleH
            } else {
                this.scaleW
            }
            this.canvasContext.setTransform(minScale, 0.0, 0.0, minScale, 0.0, 0.0)
            this.canvasContext.translate((this.canvasWidth - this.g1Width * minScale) / (minScale * 2.0),
                (this.canvasHeight - this.g1Height * minScale) / (minScale * 2.0))
        } else {
            this.canvasContext.setTransform(1.0, 0.0, 0.0, 1.0, (this.canvasWidth - this.g1Width) / (2.0),
                (this.canvasHeight - this.g1Height) / (2.0))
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
