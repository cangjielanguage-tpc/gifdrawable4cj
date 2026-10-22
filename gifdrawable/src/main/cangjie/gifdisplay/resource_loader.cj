/**
 * @file This file implements the ResourceLoader class functionality.
 */
package gifdrawable.gifdisplay

/**
 * Get Bundle Name
 *
 * @return Type of String, returns bundle name
 */
func getBundleName(): String {
    let bundleFlags = GET_BUNDLE_INFO_DEFAULT.getValue()
    let bundleInfo = BundleManager.getBundleInfoForSelf(bundleFlags)
    return bundleInfo.name
}

public class ResourceLoader {
    // Download folder temporary storage address
    private static let downloadBase: String = "file://${getBundleName()}"
    private static let downloadFolder: String = "/data/storage/el2/base/files"

    /**
     * Retrieve the media file content corresponding to the specified resource ID
     *
     * @param resId Resource ID value/file handle ID
     *
     * @return Array<UInt8> The media file content corresponding to the resource ID value
     */
    public static func loadMedia(resId: Int32, context: Option<AbilityContext>): Array<UInt8> {
        if (let Some(v) <- context) {
            let stageContext = getStageContext(v)
            let rm: ResourceManager = ResourceManager.getResourceManager(stageContext)
            try {
                return rm.getMediaContent(resId, 0)
            } catch (e: Exception) {
                AppLog.error("[loadMedia]: getMediaContent failed, err msg=" + e.message)
                return Array<UInt8>()
            }
        }
        AppLog.error("[loadMedia]: the globalAbilityContext is None.")
        return Array<UInt8>()
    }

    /**
     * Reading of files with path.
     *
     * @param path - File absolute path.
     *
     * @return Type of Array<Byte>, returns data read from a file.
     */
    public static func loadRawFile(filename: String): Array<UInt8> {
        if (!filename.endsWith(".gif")) {
            throw Exception("[loadRawFile]: Only supports GIF format animation.")
        }
        let res: Array<Byte> = FileUtils.getInstance().readFile(filename)
        return res
    }

    /**
     * Asynchronous reading of files with path.
     *
     * @param path - File absolute path.
     *
     * @return Type of Future<Array<Byte>>, returns the result of an asynchronous call.
     */
    public static func loadString(path: String): Future<Array<Byte>> {
        if (!path.endsWith(".gif")) {
            throw Exception("[loadString]: Only supports GIF format animation.")
        }
        return FileUtils.getInstance().readFileAsync(path)
    }

    /**
     * Processing of download tasks
     * @param context Download the required context
     * @param model Download the required data source
     * @param onCompleteFunction Callback after success
     * @param onErrorFunction Callback after failure
     */
    public static func downloadDataWithContext(model: Model, context: Option<AbilityContext>,
        onCompleteFunction: (Array<Byte>) -> Unit, onErrorFunction: (String) -> Unit): Unit {
        if (model.url.isEmpty()) {
            throw Exception("[downloadDataWithContext]: DownloadClient model.url must not be null!")
        }

        let downloadConfig: Config = prepareDownloadConfigWithContext(model)
        if (let Some(v) <- context) {
            let stageContext = getStageContext(v)
            var task: Task = create(stageContext, downloadConfig)
            let downloadPath = downloadConfig.saveas ?? ""

            var createCallback: ProgressCallback = ProgressCallback(downloadPath, onCompleteFunction, onErrorFunction)
            task.on("progress", createCallback)
            task.on("completed", createCallback)
            task.on("failed", createCallback)
            task.on("pause", createCallback)
            task.on("remove", createCallback)

            task.start()
        } else {
            onErrorFunction("[downloadDataWithContext]: DownloadClient downloadTask dismiss!")
        }
    }

    /**
     * Turn off event monitoring for download tasks
     *
     * @param task Download task handle
     */
    public static func setTaskOff(loadTask: Task): Unit {
        loadTask.off("completed")
        loadTask.off("pause")
        loadTask.off("remove")
        loadTask.off("progress")
        loadTask.off("failed")
    }

    /**
     * Pre process files and some configurations before downloading
     *
     * @param model Download the required configuration data
     */
    private static func prepareDownloadConfigWithContext(model: Model): Config {
        let filename = SparkMD5.hashBinary(model.url, false)
        let fullFilename: String = downloadFolder + FileUtils.SEPARATOR + filename + ".gif"

        if (!FileUtils.getInstance().existFolder(downloadFolder)) {
            FileUtils.getInstance().createFolder(downloadFolder)
        }

        let downloadConfig = Config(
            action: DOWNLOAD,
            url: model.url,
            overwrite: true,
            saveas: downloadBase + fullFilename,
            metered: true
        )
        return downloadConfig
    }
}

class ProgressCallback <: Callback1Argument<AgentProgress> {
    var downloadPath: String
    var onCompleteFunction: (Array<Byte>) -> Unit
    var onErrorFunction: (String) -> Unit

    public init(path: String, completeFunc: (Array<Byte>) -> Unit, errorFunc: (String) -> Unit) {
        this.downloadPath = path
        this.onCompleteFunction = completeFunc
        this.onErrorFunction = errorFunc
    }

    public open func invoke(progress: AgentProgress) {
        match (progress.state) {
        	case COMPLETE =>
                let buf: Array<Byte> = FileUtils.getInstance().readFile(downloadPath)
                onCompleteFunction(buf)
                FileUtils.getInstance().deleteFile(downloadPath)
            case FAILED =>
                onErrorFunction("[downloadDataWithContext]: DownloadClient Download task fail.")
            case _ => ()
        }
    }
}

/**
 * Download the data source required for the task..
 */
public class Model {

    // Download the task data source path.
    public var url: String = ""
    // Download Task progress callbacks [0%,100%]
    public var progressCallBack: ?((String) -> Unit) = None

    /**
     * Create a Model instance.
     */
    public init() {}

    /**
     * Create a Model instance according to the parameters.
     *
     * @param url of String - Download the task data source path.
     * @param progressCallBack of function Option<(String) -> Unit>, Download the task progress callback function.
     */
    public init(url: String, progressCallBack!: Option<(String) -> Unit> = None) {
        this.url = url
        this.progressCallBack = progressCallBack
    }
}
