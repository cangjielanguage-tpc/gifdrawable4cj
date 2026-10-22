package gifdrawable.gifdisplay

/**
 * Customize component configurations
 */
public class ControllerOptions {
    private var frames: Array<GIFFrame> = Array<GIFFrame>()
    // End callback after playing GIF once in its entirety
    private var loopFinish: (Option<Int64>) -> Unit = funcOptionInt64ToUnit
    // The position of the frame, starting from 1
    private var position: Int64 = -1
    // The position of the frame, starting from 0
    private var positionFinish: (Option<Int64>) -> Unit = funcOptionInt64ToUnit
    private var scaleType: ScaleType = ScaleType.FIT_START
    // Rate factor, Setting it to 2 means running the animation at 2x speed
    private var speedFactor: Int32 = -1
    // Record jumping to N frames
    private var seekTo: Int64 = -1
    // Enable hard decoding capability
    private var openHardware: Bool = false

    /**
     * Create a ControllerOptions instance.
     */
    public init() {}

    /**
     * Load a buffer data and display the GIF.
     *
     * @param buffer - buffer data to be loaded.
     * @param readyRender - A callback function that prepares the work before rendering.
     */
    public func loadBuffer(buffer: Array<UInt8>, readyRender: (err: Option<String>) -> Unit): Unit {
        if (buffer.size <= 0) {
            readyRender("read file error!")
            return
        }
        if (!this.openHardware) {
            this.userTaskPoolParse(buffer, readyRender)
        } else {
            this.useHardwareParse(buffer, readyRender)
        }
    }

    private func userTaskPoolParse(buffer: Array<UInt8>, readyRender: (Option<String>) -> Unit): Unit {
        try {
            let imageFrames: Array<GIFFrame> = parseByTaskpool(buffer)
            let pixelMaps: Array<PixelMap> = this.createPixelMapAll(imageFrames)
            if (pixelMaps.size == imageFrames.size) {
                for (i in 0..imageFrames.size) {
                    let frame: GIFFrame = imageFrames[i]
                    frame.drawPixelMap = pixelMaps[i]
                }
                this.frames = imageFrames
                if (this.frames.size > 0) {
                    readyRender(None)
                } else {
                    readyRender("Get GIF data file, please check image type")
                }
            } else {
                readyRender("GIF patch data transfer PixelMap has Error!")
            }
        } catch (e: Exception) {
            readyRender(e.message)
        }
    }

    /**
     * Hard decoding process
     */
    private func useHardwareParse(buffer: Array<UInt8>, readyRender: (Option<String>) -> Unit): Unit {
        let imageSource = createImageSource(buffer)
        let decodeOpts: DecodingOptions = DecodingOptions(
            sampleSize: 1,
            rotate: 0,
            editable: true
        )
        try {
            let pixelList: Array<PixelMap> = imageSource.createPixelMapList(options: decodeOpts)
            let delayTimes: Array<Int32> = imageSource.getDelayTimeList()
            if (pixelList.size > 0) {
                this.frames = Array<GIFFrame>(pixelList.size, repeat: GIFFrame())
                let pixelmap: PixelMap = pixelList[0]
                let imageInfo: ImageInfo = pixelmap.getImageInfo()
                for (i in 0..pixelList.size) {
                    let frame = GIFFrame()
                    this.frames[i] = frame
                    frame.drawPixelMap = pixelList[i]
                    frame.dims = Dims(width: imageInfo.size.width, height: imageInfo.size.height, top: 0, left: 0)
                    if (i < delayTimes.size) {
                        frame.delay = Int64(delayTimes[i])
                    } else {
                        frame.delay = Int64(delayTimes[delayTimes.size - 1])
                    }
                }
                imageSource.Release()
                readyRender(None)
            } else {
                readyRender("Get GIF data file, please check image type")
            }
        } catch (e: Exception) {
            readyRender(e.message)
        }
    }

    /**
     * Determine whether the hard decoding capability is enabled.
     *
     * @return Type of Bool, Check whether the hard decoding capability is enabled. If yes, return true.
     */
    public func getOpenHardware(): Bool {
        return this.openHardware
    }

    /**
     * Enable or disable the hard decoding capability.
     *
     * @param open - Enable or disable the hard decoding capability.
     *
     * @return Type of ControllerOptions, return the instance itself.
     */
    public func setOpenHardware(open: Bool): ControllerOptions {
        this.openHardware = open
        return this
    }

    /**
     * Gets all parsed image data frames.
     *
     * @return Type of Array<GIFFrame>, Returns all parsed image data frames.
     */
    public func getFrames(): Array<GIFFrame> {
        return this.frames
    }

    /**
     * Set the parse image data frame collection.
     *
     * @param images - A collection of parse image data frames to set.
     *
     * @return Type of ControllerOptions, return the instance itself.
     */
    public func setFrames(images: Option<Array<GIFFrame>>): ControllerOptions {
        if (let Some(v) <- images) {
            this.frames = v
        }
        return this
    }

    /**
     * Gets the callback method for the last frame at the end of the loop.
     *
     * @return Type of (Option<Int64>) -> Unit, The callback method that ends the last frame of the loop.
     */
    public func getLoopFinish(): (Option<Int64>) -> Unit {
        return this.loopFinish
    }

    /**
     * Sets the callback method for the loop to end the last frame.
     *
     * @param fn - To set the callback method for the loop that ends the last frame.
     *
     * @return Type of ControllerOptions, return the instance itself.
     */
    public func setLoopFinish(fn: (Option<Int64>) -> Unit): ControllerOptions {
        this.loopFinish = fn
        return this
    }

    /**
     * Gets the frame callback method.
     *
     * @return Type of (Option<Int64>) -> Unit, Frame callback method.
     */
    public func getPositionFinish(): (Option<Int64>) -> Unit {
        return this.positionFinish
    }

    /**
     * Sets the frame position and callback method.
     *
     * @param position - the frame position.
     * @param fn - callback method.
     *
     * @return Type of ControllerOptions, return the instance itself.
     */
    public func setPositionFinish(position: Int64, fn: (Option<Int64>) -> Unit): ControllerOptions {
        this.position = position
        this.positionFinish = fn
        return this
    }

    /**
     * Get frame position.
     *
     * @return Type of Int64, the frame position.
     */
    public func getPosition(): Int64 {
        return this.position
    }

    /**
     * Sets the component presentation type.
     *
     * @param scaletype - The component presentation type to set.
     *
     * @return Type of ControllerOptions, return the instance itself.
     */
    public func setScaleType(scaletype: ScaleType): ControllerOptions {
        this.scaleType = scaletype
        return this
    }

    /**
     * Gets the user Settings component presentation type.
     *
     * @return Type of ScaleType, Returns the component presentation type set by the user.
     */
    public func getScaleType(): ScaleType {
        return this.scaleType
    }

    /**
     * Set playback rate.
     *
     * @param scaletype - The playback rate.
     *
     * @return Type of ControllerOptions, return the instance itself.
     */
    public func setSpeedFactor(speed: Int32): ControllerOptions {
        this.speedFactor = speed
        return this
    }

    /**
     * Gets the current playback rate.
     *
     * @return Type of Int32, Current playback rate.
     */
    public func getSpeedFactor(): Int32 {
        return this.speedFactor
    }

    /**
     * Set GIF to display a static frame.
     *
     * @param scaletype - Displays GIF gifPosition static frame.
     */
    public func setSeekTo(gifPosition: Int64): Unit {
        this.seekTo = gifPosition
    }

    /**
     * Gets a static frame that is currently playing.
     *
     * @return Type of Int64, The number of static frames currently being played.
     */
    public func getSeekTo(): Int64 {
        return this.seekTo
    }

    /**
     * Destroy current configuration.
     */
    public func destroy(): Unit {
        for (frame in frames) {
            if (let Some(pixel) <- frame.drawPixelMap) {
                pixel.Release()
            }
        }
        this.frames = Array<GIFFrame>()
        this.loopFinish = funcOptionInt64ToUnit
        this.position = -1
        this.positionFinish = funcOptionInt64ToUnit
        this.scaleType = ScaleType.FIT_START
        this.speedFactor = 1
        this.seekTo = 0
    }

    private func createPixelMapAll(frames: Array<GIFFrame>): Array<PixelMap> {
        if (frames.size <= 0) {
            return Array<PixelMap>()
        }

        var newPixelMaps: ArrayList<PixelMap> = ArrayList<PixelMap>(frames.size)
        for (i in 0..frames.size) {
            let frame: GIFFrame = frames[i]
            match (frame.drawPixelMap) {
                case Some(v) => continue
                case None => ()
            }

            let initializationOptions: InitializationOptions = InitializationOptions(
                size: Size(height: Int32(frame.dims.height), width: Int32(frame.dims.width)))
            let patchBuffer: Array<UInt8> = frame.patch
            let pixelMap: PixelMap = createPixelMap(patchBuffer, initializationOptions)

            newPixelMaps.add(pixelMap)
        }
        return newPixelMaps.toArray()
    }
}
