
package gifutils


from std import fs.*

public class FileUtils {
    public static let SEPARATOR: String = "/"
    public var base64Str: String = ""

    /**
     * Create a FileUtils instance.
     */
    public init() {}

    /**
     * Single instance implementation of FileUtils class.
     */
    public static func getInstance(): FileUtils {
        return FileUtils()
    }

    /**
     * Create file.
     * Open the file in read-write mode. If the file does not exist, create the file with read-write permission.
     *
     * @Param src - Absolute path and file name of the file.
     * @Return Type of File, returns the file.
     * Note: The created File object will default to opening the corresponding file.
     *       After use, it is necessary to call the close function in a timely manner to close the file,
     *       otherwise it will cause resource leakage.
     */
    public func createFile(path: String): File {
        if (File.exists(path)) {
            return File(path, OpenOption.Open(true, true))
        }
        return File(path, OpenOption.Create(true))
    }

    /**
     * delete file.
     *
     * @Param path - Absolute path and file name of the file.
     */
    public func deleteFile(path: String): Unit {
        try {
            if (File.exists(path)) {
                File.delete(path)
            }
        } catch (err: FSException){
            println("FileUtils deleteFile Method has error, err msg=" + err.message)
        }
    }

    /**
     * copy of files.
     *
     * @Param src - Absolute path and file name of the file.
     * @Param dest - Copy to the corresponding path.
     */
    public func copyFile(src: String, dest: String): Unit {
        try {
            File.copy(src, dest, true)
        } catch (err: Exception) {
            println("FileUtils copyFile Method has error, err msg=" + err.message)
        }
    }

    /**
     * Asynchronous copy of files.
     *
     * @Param src - Absolute path and file name of the file.
     * @Param dest - Copy to the corresponding path.
     * @Return Type of Future<Unit>, returns the result of an asynchronous call.
     */
    public func copyFileAsync(src: String, dest: String): Future<Unit> {
        let res: Future<Unit> = spawn { =>
            try {
                File.copy(src, dest, true)
            } catch (err: Exception) {
                println("FileUtils copyFileAsync Method has error, err msg=" + err.message)
            }
        }
        return res
    }

    /**
     * Clear existing file data.
     *
     * @Param path - File absolute path.
     * @Return Type of File, return emptied files.
     * Note: The cleared File object is opened by default.
     *       After use, it is necessary to call the close function in a timely manner to close the file,
     *       otherwise it may cause resource leakage.
     */
    public func clearFile(path: String): File {
        return File(path, OpenOption.Truncate(true))
    }

    /**
     * write data to path.
     *
     * @Param path - File absolute path.
     * @Param data - The content of the file to be written.
     */
    public func writeData(path: String, content: String): Unit {
        writeData(path, content.toArray())
    }

    /**
     * write data to path.
     *
     * @Param path - File absolute path.
     * @Param data - The content of the file to be written.
     */
    public func writeData(path: String, content: Array<Byte>): Unit {
        writeDataWithError(path, content, "FileUtils writeData Method has error, err msg=")
    }

    private func writeDataWithError(path: String, content: Array<Byte>, errorMessage: String): Unit {
        try {
            let file: File = File(path, OpenOption.CreateOrAppend)
            file.write(content)
            file.close()
        } catch (err: Exception) {
            println(errorMessage + err.message)
        }
    }

    /**
     * Asynchronous write data to path.
     *
     * @Param path - File absolute path.
     * @Param data - The content of the file to be written.
     * @Return Type of Future<Unit>, returns the result of an asynchronous call.
     */
    public func writeDataAsync(path: String, content: String): Future<Unit> {
        return writeDataAsync(path, content.toArray())
    }

    /**
     * Asynchronous write data to path.
     *
     * @Param path - File absolute path.
     * @Param data - The content of the file to be written.
     * @Return Type of Future<Unit>, returns the result of an asynchronous call.
     */
    public func writeDataAsync(path: String, content: Array<Byte>): Future<Unit> {
        let res: Future<Unit> = spawn { =>
            writeDataWithError(path, content, "FileUtils writeDataAsync Method has error, err msg=")
        }
        return res
    }

    /**
     * Determine if the path file exists.
     *
     * @Param path - Folder absolute path.
     * @Return Type of Bool, returns true if the path file exists, otherwise returns false.
     */
    public func exist(path: String): Bool {
        try {
            let filePath: Path = Path(path)
            return filePath.isFile()
        } catch (e: Exception) {
            println("FileUtils exist e: " + e.message)
            return false
        }
    }

    /**
     * write data to path.
     * Create a new file, if it already exists, it will be overwritten. The file has read and write permissions.
     * After writing data to a file, the file will be closed.
     *
     * @Param path - File absolute path.
     * @Param data - The content of the file to be written.
     */
    public func writeNewFile(path: String, data: String): Unit {
        this.writeNewFile(path, data.toArray())
    }

    /**
     * write data to path.
     * Create a new file, if it already exists, it will be overwritten. The file has read and write permissions.
     * After writing data to a file, the file will be closed.
     *
     * @Param path - File absolute path.
     * @Param data - The content of the file to be written.
     */
    public func writeNewFile(path: String, data: Array<Byte>): Unit {
        this.writeFile(path, data)
    }

    /**
     * Asynchronous write data to path.
     *
     * @Param path - File absolute path.
     * @Param data - The content of the file to be written.
     * @Return Type of Future<Unit>, returns the result of an asynchronous call.
     */
    public func writeNewFileAsync(path: String, data: String): Future<Unit> {
        return writeNewFileAsync(path, data.toArray())
    }

    /**
     * Asynchronous write data to path.
     *
     * @Param path - File absolute path.
     * @Param data - The content of the file to be written.
     * @Return Type of Future<Unit>, returns the result of an asynchronous call.
     */
    public func writeNewFileAsync(path: String, data: Array<Byte>): Future<Unit> {
        let res: Future<Unit> = spawn { =>
            this.writeToFileWithCreateOrTruncate(path, data, "FileUtils writeNewFileAsync Method has error, err msg=")
        }
        return res
    }

    private func writeToFileWithCreateOrTruncate(path: String, content: Array<Byte>, errorMessage: String): Unit {
        try {
            let file: File = File(path, OpenOption.CreateOrTruncate(true))
            file.write(content)
            file.close()
        } catch (err: Exception) {
            println(errorMessage + err.message)
        }
    }

    /**
     * Obtain the file size of the path.
     *
     * @Param path - File absolute path.
     * @Return Type of Int64, returns the file size.
     */
    public func getFileSize(path: String): Int64 {
        try {
            let file: File = File(path, OpenOption.Open(true, false))
            let len: Int64 = file.length
            file.close()
            return len
        } catch (e: Exception) {
            println("FileUtils getFileSize e " + e.message)
            return -1
        }
    }

    /**
     * Reading of files with path.
     *
     * @Param path - File absolute path.
     * @Return Type of Array<Byte>, returns data read from a file.
     */
    public func readFile(path: String): Array<Byte> {
        return readFileWithError(path, "FileUtils readFile Method has error, err msg=")
    }

    private func readFileWithError(path: String, errorMessage: String): Array<Byte> {
        var buf: Array<Byte> = Array<Byte>()
        try {
            let file: File = File(path, OpenOption.Open(true, true))
            let len: Int64 = file.length
            buf = Array<Byte>(len, item: 0)
            file.read(buf)
            file.close()
        } catch (err: Exception) {
            println(errorMessage + err.message)
        }
        return buf
    }

    /**
     * Asynchronous reading of files with path.
     *
     * @Param path - File absolute path.
     * @Return Type of Future<Array<Byte>>, returns the result of an asynchronous call.
     */
    public func readFileAsync(path: String): Future<Array<Byte>> {
        let res: Future<Array<Byte>> = spawn { =>
            return readFileWithError(path, "FileUtils readFileAsync Method has error, err msg=")
        }
        return res
    }

    /**
     * create folder.
     *
     * @Param path - The absolute path of the folder can only be generated for paths within the permission range.
     */
    public func createFolder(path: String, recursive!: Bool = false): Unit {
        try {
            if (recursive) {
                if (!this.existFolder(path)) {
                    let lastInterval: Int64 = path.lastIndexOf(FileUtils.SEPARATOR) ?? -1
                    if (lastInterval <= 0) {
                        return
                    }
                    Directory.create(path, recursive: recursive)
                }
            } else {
                if (!this.existFolder(path)) {
                    Directory.create(path)
                }
            }
        } catch (err: Exception) {
            println("FileUtils createFolder Method has error, err msg=" + err.message)
        }
    }

    /**
     * Determine if the folder exists.
     *
     * @Param path - Folder absolute path.
     * @Return Type of Bool, returns true if the folder exists, otherwise returns false.
     */
    public func existFolder(path: String): Bool {
        try {
            let filePath: Path = Path(path)
            return filePath.isDirectory()
        } catch (e: Exception) {
            return false
        }
    }

    private func writeFile(path: String, content: Array<Byte>): Unit {
        this.writeToFileWithCreateOrTruncate(path, content, "FileUtils readFileAsync Method has error, err msg=")
    }

}

