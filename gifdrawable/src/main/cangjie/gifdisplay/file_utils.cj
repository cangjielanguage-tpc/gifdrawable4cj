/**
 * @file This file implements FileUtils class functionality.
 */
package gifdrawable.gifdisplay

public class FileUtils {
    public static let SEPARATOR: String = "/"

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
     * @param src - Absolute path and file name of the file.
     *
     * @return Type of File, returns the file.
     *
     * @exception FSException - If the file does not exist, the parent directory of the file does not exist,
     *                          or other reasons prevent the file from being opened, an exception will be thrown.
     * @exception IllegalArgumentException - If the file path is an empty string or contains empty characters, throw an exception.
     *
     * Note: The created File object will default to opening the corresponding file.
     *       After use, it is necessary to call the close function in a timely manner to close the file,
     *       otherwise it will cause resource leakage.
     */
    public func createFile(path: String): File {
        return FileFs.open(path, mode: (READ_WRITE.mode | CREATE.mode))
    }

    /**
     * Create file.
     * Open the file in read-write mode. If the file does not exist, create the file with read-write permission.
     *
     * @param src - Absolute path and file name of the file.
     *
     * @return Type of Int32, returns the file descriptor.
     *
     * @exception FSException - If the file does not exist, the parent directory of the file does not exist,
     *                          or other reasons prevent the file from being opened, an exception will be thrown.
     * @exception IllegalArgumentException - If the file path is an empty string or contains empty characters, throw an exception.
     *
     * Note: The created File object will default to opening the corresponding file.
     *       After use, it is necessary to call the close function in a timely manner to close the file,
     *       otherwise it will cause resource leakage.
     */
    public func createFileToID(path: String): Int32 {
        return FileFs.open(path, mode: (READ_WRITE.mode | CREATE.mode)).fd
    }

    /**
     * delete file.
     *
     * @param path - Absolute path and file name of the file.
     */
    public func deleteFile(path: String): Unit {
        try {
            let fileExist: Bool = FileFs.access(path)
            if (fileExist) {
                FileFs.unlink(path)
            }
        } catch (err: Exception) {
            AppLog.info("FileUtils deleteFile Method has error, err msg=" + err.message)
        }
    }

    /**
     * copy of files.
     *
     * @param src - Absolute path and file name of the file.
     * @param dest - Copy to the corresponding path.
     */
    public func copyFile(src: String, dest: String): Unit {
        try {
            FileFs.copyFile(src, dest)
        } catch (err: Exception) {
            AppLog.info("FileUtils copyFile Method has error, err msg=" + err.message)
        }
    }

    /**
     * Asynchronous copy of files.
     *
     * @param src - Absolute path and file name of the file.
     * @param dest - Copy to the corresponding path.
     *
     * @return Type of Future<Unit>, returns the result of an asynchronous call.
     */
    public func copyFileAsync(src: String, dest: String): Future<Unit> {
        let res: Future<Unit> = spawn {
            => try {
                FileFs.copyFile(src, dest)
            } catch (err: Exception) {
                AppLog.info("FileUtils copyFileAsync Method has error, err msg=" + err.message)
            }
        }
        return res
    }

    /**
     * Clear existing file data.
     *
     * @param path - File absolute path.
     *
     * @return Type of File, return emptied files.
     *
     * @exception FSException - If the file does not exist, an exception will be thrown.
     * @exception IllegalArgumentException - If the file path is an empty string or contains empty characters, throw an exception.
     *
     * Note: The cleared File object is opened by default.
     *       After use, it is necessary to call the close function in a timely manner to close the file,
     *       otherwise it may cause resource leakage.
     */
    public func clearFile(path: String): File {
        return FileFs.open(path, mode: (TRUNC.mode))
    }

    /**
     * Clear existing file data.
     *
     * @param path - File absolute path.
     *
     * @return Type of Int32, return the file descriptor.
     *
     * @exception FSException - If the file does not exist, an exception will be thrown.
     * @exception IllegalArgumentException - If the file path is an empty string or contains empty characters, throw an exception.
     *
     * Note: The cleared File object is opened by default.
     *       After use, it is necessary to call the close function in a timely manner to close the file,
     *       otherwise it may cause resource leakage.
     */
    public func clearFileToID(path: String): Int32 {
        return FileFs.open(path, mode: (TRUNC.mode)).fd
    }

    /**
     * write data to path.
     *
     * @param path - File absolute path.
     * @param data - The content of the file to be written.
     */
    public func writeData(path: String, content: String): Unit {
        writeStringData(path, content, "FileUtils writeData Method has error, err msg=")
    }

    private func writeStringData(path: String, content: String, err: String): Unit {
        let fd: Int32 = FileFs.open(path, mode: (READ_WRITE.mode | CREATE.mode)).fd
        try {
            let stat: Stat = FileFs.stat(fd)
            let writeLen = FileFs.write(fd, content, options: WriteOptions(offset: stat.size))
            FileFs.close(fd)
        } catch (e: Exception) {
            AppLog.info(err + e.message)
        } finally {
            FileFs.close(fd)
        }
    }

    /**
     * write data to path.
     *
     * @param path - File absolute path.
     * @param data - The content of the file to be written.
     */
    public func writeData(path: String, content: Array<Byte>): Unit {
        writeBytesData(path, content, "FileUtils writeData Method has error, err msg=")
    }

    private func writeBytesData(path: String, content: Array<Byte>, err: String): Unit {
        let fd: Int32 = FileFs.open(path, mode: (READ_WRITE.mode | CREATE.mode)).fd
        try {
            let stat: Stat = FileFs.stat(fd)
            let writeLen = FileFs.write(fd, content, options: WriteOptions(offset: stat.size))
            FileFs.close(fd)
        } catch (e: Exception) {
            AppLog.info(err + e.message)
        } finally {
            FileFs.close(fd)
        }
    }

    /**
     * Asynchronous write data to path.
     *
     * @param path - File absolute path.
     * @param data - The content of the file to be written.
     *
     * @return Type of Future<Unit>, returns the result of an asynchronous call.
     */
    public func writeDataAsync(path: String, content: String): Future<Unit> {
        return writeDataAsync(path, content.toArray())
        let res: Future<Unit> = spawn {
            => writeStringData(path, content, "FileUtils writeDataAsync Method has error, err msg=")
        }
        return res
    }

    /**
     * Asynchronous write data to path.
     *
     * @param path - File absolute path.
     * @param data - The content of the file to be written.
     *
     * @return Type of Future<Unit>, returns the result of an asynchronous call.
     */
    public func writeDataAsync(path: String, content: Array<Byte>): Future<Unit> {
        let res: Future<Unit> = spawn {
            => writeBytesData(path, content, "FileUtils writeDataAsync Method has error, err msg=")
        }
        return res
    }

    /**
     * Determine if the path file exists.
     *
     * @param path - Folder absolute path.
     *
     * @return Type of Bool, returns true if the path file exists, otherwise returns false.
     */
    public func exist(path: String): Bool {
        try {
            let stat = FileFs.stat(path)
            return stat.isFile()
        } catch (e: Exception) {
            AppLog.error("FileUtils exist error, err msg=" + e.message)
            return false
        }
    }

    /**
     * write data to path.
     * Create a new file, if it already exists, it will be overwritten. The file has read and write permissions.
     * After writing data to a file, the file will be closed.
     *
     * @param path - File absolute path.
     * @param data - The content of the file to be written.
     */
    public func writeNewFile(path: String, data: String): Unit {
        this.createFile(path)
        this.writeFile(path, data)
    }

    /**
     * write data to path.
     * Create a new file, if it already exists, it will be overwritten. The file has read and write permissions.
     * After writing data to a file, the file will be closed.
     *
     * @param path - File absolute path.
     * @param data - The content of the file to be written.
     */
    public func writeNewFile(path: String, data: Array<Byte>): Unit {
        this.createFile(path)
        this.writeFile(path, data)
    }

    /**
     * Asynchronous write data to path.
     *
     * @param path - File absolute path.
     * @param data - The content of the file to be written.
     *
     * @return Type of Future<Unit>, returns the result of an asynchronous call.
     */
    public func writeNewFileAsync(path: String, data: String): Future<Unit> {
        let res: Future<Unit> = spawn {
            => this.writeStringFile(path, data, "FileUtils writeNewFileAsync Method has error, err msg=")
        }
        return res
    }

    /**
     * Asynchronous write data to path.
     *
     * @param path - File absolute path.
     * @param data - The content of the file to be written.
     *
     * @return Type of Future<Unit>, returns the result of an asynchronous call.
     */
    public func writeNewFileAsync(path: String, data: Array<Byte>): Future<Unit> {
        let res: Future<Unit> = spawn {
            => this.writeBytesFile(path, data, "FileUtils writeNewFileAsync Method has error, err msg=")
        }
        return res
    }

    /**
     * Obtain the file size of the path.
     *
     * @param path - File absolute path.
     *
     * @return Type of Int64, returns the file size.
     */
    public func getFileSize(path: String): Int64 {
        try {
            let stat: Stat = FileFs.stat(path)
            return stat.size
        } catch (e: Exception) {
            AppLog.error("FileUtils getFileSize error, err msg=" + e.message)
            return -1
        }
    }

    /**
     * Reading of files with path.
     *
     * @param path - File absolute path.
     *
     * @return Type of Array<Byte>, returns data read from a file.
     */
    public func readFile(path: String): Array<Byte> {
        return readFileWithError(path, "FileUtils readFile Method has error, err msg=")
    }

    private func readFileWithError(path: String, err: String): Array<Byte> {
        var buf: Array<Byte> = Array<Byte>()
        let fd: Int32
        try {
            fd = FileFs.open(path, mode: READ_WRITE.mode).fd
        } catch (e: Exception) {
            AppLog.info(err + e.message)
            return buf
        }
        try {
            let len: Int64 = FileFs.stat(fd).size
            buf = Array<Byte>(len, repeat: 0)
            FileFs.read(fd, buf)
        } catch (e: Exception) {
            AppLog.info(err + e.message)
        } finally {
            FileFs.close(fd)
        }
        return buf
    }

    /**
     * Asynchronous reading of files with path.
     *
     * @param path - File absolute path.
     *
     * @return Type of Future<Array<Byte>>, returns the result of an asynchronous call.
     */
    public func readFileAsync(path: String): Future<Array<Byte>> {
        let res: Future<Array<Byte>> = spawn {
            => return readFileWithError(path, "FileUtils readFileAsync Method has error, err msg=")
        }
        return res
    }

    /**
     * create folder.
     *
     * @param path - The absolute path of the folder can only be generated for paths within the permission range.
     */
    public func createFolder(path: String, recursive!: Bool = false): Unit {
        try {
            if (recursive) {
                if (!this.existFolder(path)) {
                    let lastInterval: Int64 = path.lastIndexOf(FileUtils.SEPARATOR) ?? -1
                    if (lastInterval <= 0) {
                        return
                    }
                    let newPath: String = path[0..lastInterval]
                    this.createFolder(newPath, recursive: true)
                    if (!this.existFolder(path)) {
                        FileFs.mkdir(path)
                    }
                }
            } else {
                if (!this.existFolder(path)) {
                    FileFs.mkdir(path)
                }
            }
        } catch (err: Exception) {
            AppLog.info("FileUtils createFolder Method has error, err msg=" + err.message)
        }
    }

    /**
     * Determine if the folder exists.
     *
     * @param path - Folder absolute path.
     *
     * @return Type of Bool, returns true if the folder exists, otherwise returns false.
     */
    public func existFolder(path: String): Bool {
        try {
            let stat: Stat = FileFs.stat(path)
            return stat.isDirectory()
        } catch (err: Exception) {
            AppLog.error("FileUtils folder exist error, err msg=" + err.message)
            return false
        }
    }

    private func writeFile(path: String, content: Array<Byte>): Unit {
        this.writeBytesFile(path, content, "FileUtils readFileAsync Method has error, err msg=")
    }

    private func writeFile(path: String, content: String): Unit {
        this.writeStringFile(path, content, "FileUtils readFileAsync Method has error, err msg=")
    }

    private func writeBytesFile(path: String, content: Array<Byte>, err: String): Unit {
        try {
            let fd: Int32 = FileFs.open(path, mode: (READ_WRITE.mode | CREATE.mode)).fd
            FileFs.truncate(fd)
            let writeLen = FileFs.write(fd, content)
            FileFs.fsync(fd)
            FileFs.close(fd)
        } catch (e: Exception) {
            AppLog.error(err + e.message)
        }
    }

    private func writeStringFile(path: String, content: String, err: String): Unit {
        try {
            let fd: Int32 = FileFs.open(path, mode: (READ_WRITE.mode | CREATE.mode)).fd
            FileFs.truncate(fd)
            let writeLen = FileFs.write(fd, content)
            FileFs.fsync(fd)
            FileFs.close(fd)
        } catch (e: Exception) {
            AppLog.error(err + e.message)
        }
    }
}
