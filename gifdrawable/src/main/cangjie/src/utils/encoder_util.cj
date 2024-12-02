/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2023-2024. All rights reserved.
 */

/**
 * @file The file declars the OAuthEncoder class.
 */
package gifdrawable.utils

/**
 * Convert strings to application/x-wwwww-form-urlencoded format using a specific character set.
 * only supported UTF-8 Character Set.
 *
 * @param the string to be encoded.
 *
 * @return The return type of String, returns the encoded string.
 */
public func encodeURIComponent(src: String): String {
    if (src.isEmpty()) {
        return ""
    }
    var encoded: String = ""
    try {
        encoded = URLEncoder.encode(src)
    } catch (e: Exception) {
        throw Exception("Charset not found while encoding string: UTF-8." + e.message)
    }

    encoded = encoded.replace("*", "%2A")
    encoded = encoded.replace("+", "%20")
    encoded = encoded.replace("%7E", "~")
    return encoded
}

