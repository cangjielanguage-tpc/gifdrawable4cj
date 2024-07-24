/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2023-2024. All rights resvered.
 */

/**
 * @file This file implements the ResourceLoader class functionality.
 */
package gifdrawable.gifdisplay

func getBundleName(): String {
    let bundleFlags = GET_BUNDLE_INFO_DEFAULT.getValue()
    let bundleInfo = BundleManager.getBundleInfoForSelf(bundleFlags)
    return bundleInfo.name
}


public class ResourceLoader {

    // 下载文件夹临时存储地址
    private static let downloadBase: String = "file://${getBundleName()}"
    private static let downloadFolder: String = "/data/storage/el2/base/files"

    //1.通过ApplicationContext获取应用级别的应用文件路径，此路径是应用全局信息推荐的存放路径，这些文件会跟随应用的卸载而删除。
    //2.通过AbilityStageContext、UIAbilityContext、ExtensionContext获取HAP级别的应用文件路径。此路径是HAP相关信息推荐的存放路径，这些文件会跟随HAP的卸载而删除，但不会影响应用级别路径的文件，除非该应用的HAP已全部卸载。
    //1. 路径: <路径前缀>/<加密等级>/base/files
    //2. 路径: <路径前缀>/<加密等级>/base/haps/<module-name>/files
    //private static let filesDir: String = "/base/files"

    /**
     * 用户获取指定资源ID对应的媒体文件内容，使用Promise形式返回字节数组。
     *
     * @param resId 资源ID值/文件句柄id
     * @return Array<UInt8> 资源ID值对应的媒体文件内容
     */
    //public static func loadMedia(resId: UInt32, context: StageContext): Array<UInt8> {
    public static func loadMedia(resId: UInt32, context: Option<AbilityContext>): Array<UInt8> {
        if (let Some(v) <- context) {
            AppLog.info("get globalAbilityContext successfully")
            let stageContext = getStageContext(v)
            let rm: ResourceManager = ResourceManager.getResourceManager(stageContext)
            try {
                return rm.getMediaContent(resId, 0)
            } catch (e: Exception) {//BusinessException
                AppLog.error("getMediaContent failed, err msg=" + e.message)
                return Array<UInt8>()
            }
        }
        AppLog.error("[loadMedia]: the globalAbilityContext is None.")
        return Array<UInt8>()
    }

    /**
     * Reading of files with path.
     *
     * @Param path - File absolute path.
     * @Return Type of Array<Byte>, returns data read from a file.
     */
    public static func loadRawFile(filename: String): Array<UInt8> {
        if (!filename.endsWith(".gif")) {
            throw Exception("Only supports GIF format animation.")
        }
        let res: Array<Byte> = FileUtils.getInstance().readFile(filename)
        return res
    }

    /**
     * Asynchronous reading of files with path.
     *
     * @Param path - File absolute path.
     * @Return Type of Future<Array<Byte>>, returns the result of an asynchronous call.
     */
    public static func loadString(path: String): Future<Array<Byte>> {
        if (!path.endsWith(".gif")) {
            throw Exception("Only supports GIF format animation.")
        }
        return FileUtils.getInstance().readFileAsync(path)
    }

    /**
     * 下载任务的处理
     * @param context 下载所需上下文
     * @param model 下载所需得数据源
     * @param onCompleteFunction 成功回调
     * @param onErrorFunction 失败回调
     */
    public static func downloadDataWithContext(model: Model, context: Option<AbilityContext>,
                    onCompleteFunction: (Array<Byte>) -> Unit, onErrorFunction: (String) -> Unit): Unit {
        if (model.url.isEmpty()) {
            throw Exception("[downloadDataWithContext]: DownloadClient model.url must not be null!")
        }

        let downloadConfig: Config = prepareDownloadConfigWithContext(context, model)
        if (let Some(v) <- context) {
            let stageContext = getStageContext(v)
            var task: Task = create(stageContext, downloadConfig)

            task.on("progress", { progress: AgentProgress =>
                var sum: Int64 = 0
                for(i in 0..progress.sizes.size) {
                    sum += progress.sizes[i]
                }
                let percent = floor(Float64(progress.processed/sum))
                let str: String = (percent * 100.0).toString() + "%"
                if (let Some(v) <- model.progressCallBack) {
                    v(str)
                }
            })

            task.on("completed", { progress: AgentProgress =>
                let downloadPath = downloadConfig.saveas ?? ""
                let buf: Array<Byte> = FileUtils.getInstance().readFile(downloadPath)
                onCompleteFunction(buf)
                FileUtils.getInstance().deleteFile(downloadPath)

                //setTaskOff(task)
            })

            task.on("pause", { progress => })

            task.on("remove", { progress => })

            task.on("failed", { progress: AgentProgress =>
                onErrorFunction("[downloadDataWithContext]: DownloadClient Download task fail.")
                try {
                    //task.stop()
                    //setTaskOff(task)
                } catch (e: Exception) {//BusinessException
                    AppLog.error("[downloadDataWithContext]: TaskStop, DownloadClient Download task fail.${e.message}")
                }
            })

            task.start()
        } else {
            onErrorFunction("[downloadDataWithContext]: DownloadClient downloadTask dismiss!")
        }
    }

    /**
     * 关闭下载任务得事件监听
     *
     * @param task 下载任务句柄
     */
    public static func setTaskOff(loadTask: Task): Unit {
        loadTask.off("completed")

        loadTask.off("pause")

        loadTask.off("remove")

        loadTask.off("progress")

        loadTask.off("failed")
    }

    /**
     * 准备下载之前 预先处理文件和一些配置
     *
     * @param model 下载需要得数据源
     */
    private static func prepareDownloadConfigWithContext(context: Option<AbilityContext>,model: Model): Config {

        //let lastIndex: Int64 = model.url.lastIndexOf(".").getOrThrow()
        //var fileEnds: String = model.url[lastIndex..]
        //let filenamePre: String = SparkMD5.hashBinary(model.url, false)
        //let filename: String = filenamePre + fileEnds

        let filename = SparkMD5.hashBinary(model.url, false)

        // var downloadFolder: String = ""
        // if (let Some(v) <- context) {
        //     downloadFolder += v.filesDir
        // }
        // downloadFolder += FileUtils.SEPARATOR + ResourceLoader.downloadFolder

        let fullFilename: String = downloadFolder + FileUtils.SEPARATOR + filename + ".gif"
        if (!FileUtils.getInstance().existFolder(downloadFolder)) {
            FileUtils.getInstance().createFolder(downloadFolder)
        }

        // if (FileUtils.getInstance().exist(fullFilename)) {
        //     FileUtils.getInstance().deleteFile(fullFilename)
        // }

        let downloadConfig = Config(
            action: DOWNLOAD,
            url: model.url,
            overwrite: true,
            saveas: downloadBase + fullFilename,
            // 允许计费流量下载
            metered: true
        )
        return downloadConfig
    }

}

/**
 * Download the data source required for the task..
 */
public class Model {

    /* Download the task data source path. */
    public var url: String = ""
    /* Download Task progress callbacks [0%,100%] */
    public var progressCallBack: ?((String) -> Unit) = None

    /**
     * Create a Model instance.
     */
    public init(){}

    /**
     * Create a Model instance according to the parameters.
     *
     * @param url of String - Download the task data source path.
     * @param progressCallBack of function Option<(String) -> Unit>, Download the task progress callback function.
     */
    public init(url: String, progressCallBack!: Option<(String) -> Unit> = None){
        this.url = url
        this.progressCallBack = progressCallBack
    }
}

