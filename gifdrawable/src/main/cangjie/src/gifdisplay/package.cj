/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2023-2024. All rights reserved.
 */
package gifdrawable.gifdisplay

internal import ohos.base.*
internal import ohos.component.*
internal import ohos.image.Image as MultiImage
internal import ohos.image.Component as ImageComponent
internal import ohos.image.PixelMap
internal import ohos.image.createImageSource
internal import ohos.image.DecodingOptions
internal import ohos.image.Size
internal import ohos.image.PixelMapFormat
internal import ohos.image.Region
internal import ohos.image.ImageInfo
internal import ohos.image.InitializationOptions
internal import ohos.image.createPixelMap

internal import ohos.ability.*
internal import ohos.resource_manager.*
internal import ohos.bundle_manager.*
internal import ohos.request.agent.Progress as AgentProgress
internal import ohos.request.agent.Config
internal import ohos.request.agent.Task
internal import ohos.request.agent.State as AgentState
internal import ohos.request.agent.create
internal import ohos.request.agent.Action

internal import ohos.file_fs.*
internal import ohos.system_date_time.*
internal import ohos.display.*

internal import gifdrawable.sparkmd5.*
internal import gifdrawable.parser.*

internal import std.math.*
internal import std.sync.*
internal import std.time.*
internal import std.collection.*
