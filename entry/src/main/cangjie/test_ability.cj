/**
 * Created on 2024/7/18
 */
package ohos_app_cangjie_entry

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos.system_date_time.SystemDateTime
import ohos.resource_manager.__GenerateResource__

import std.convert.*
import ohos.concurrency.launch

@Entry
@Component
class TestAbility {
    // gif绘制组件用户属性设置
    @State var model: ControllerOptions = ControllerOptions()
    // 是否自动播放
    @State var gifAutoPlay: Bool = true
    // 重置GIF播放，每次取反都能生效
    @State var gifReset: Bool = false

    @State var loopHint: String = "循环状态"
    @State var parseHint: String = "解析状态"

    private var speedFactor: Int32 = 1
    private var scaleType: ScaleType = ScaleType.FIT_CENTER

    @State var compWidth: Float64 = 300.0
    @State var compHeight: Float64 = 300.0

    private var gifLoopCount: Int64 = 0

    private var canClick1: Bool = true
    private var canClick2: Bool = true
    private var canClick3: Bool = true

    var filePath: String = "/data/storage/el2/base/files/dengdaitu.gif"
    //var sourceId: Int32 = Int32(@r(app.media.startIcon).id)
    //var sourceId: Int32 = Int32(@r(app.media.giftest1).id)
    var sourceId: Int32 = Int32(@r(app.media.dengdaitu).id)

    func build() {
        Column() {
            Flex(FlexParams(direction: FlexDirection.Row, alignItems: ItemAlign.Start,
                justifyContent: FlexAlign.Start)) {
                    Text("循环信息：").fontSize(14)
                    Text(loopHint).fontSize(14)
                }.width(100.percent)

            Flex(FlexParams(direction: FlexDirection.Row, alignItems: ItemAlign.Start,
                justifyContent: FlexAlign.Start)) {
                    Text("解析信息：").fontSize(14)
                    Text(parseHint).fontSize(14)
                }.width(100.percent)

            Divider().color(0x000000).strokeWidth(1).margin(top: 10, bottom: 10)

            Flex(FlexParams(direction: FlexDirection.Row, alignItems: ItemAlign.Center,
                justifyContent: FlexAlign.Start)) {
                    Text("播放速率:").fontSize(14)
                    Button("0.5倍").onClick{ =>
                        speedFactor = -2
                        model.setSpeedFactor(speedFactor)
                    }.fontSize(14).margin(5)
                    Button("1.0倍").onClick{ =>
                        speedFactor = 1
                        model.setSpeedFactor(speedFactor)
                    }.fontSize(14).margin(5)
                    Button("2.0倍").onClick{ =>
                        speedFactor = 2
                        model.setSpeedFactor(speedFactor)
                    }.fontSize(14).margin(5)
                    Button("3.0倍").onClick{ =>
                        speedFactor = 3
                        model.setSpeedFactor(speedFactor)
                    }.fontSize(14).margin(5)
                }.width(100.percent)

            Flex(FlexParams(direction: FlexDirection.Row, alignItems: ItemAlign.Center,
                justifyContent: FlexAlign.Start)) {
                    Text("图像缩放：默认 FIT_CENTER").fontSize(14)
                }.width(100.percent)

            Flex(FlexParams(direction: FlexDirection.Row, alignItems: ItemAlign.Center,
                justifyContent: FlexAlign.Start)) {
                    Button("FIT_CENTER").onClick{ =>
                        scaleType = ScaleType.FIT_CENTER
                        model.setScaleType(scaleType)
                    }.fontSize(14).margin(5)
                    Button("FIT_START").onClick{ =>
                        scaleType = ScaleType.FIT_START
                        model.setScaleType(scaleType)
                    }.fontSize(14).margin(5)
                    Button("FIT_END").onClick{ =>
                        scaleType = ScaleType.FIT_END
                        model.setScaleType(scaleType)
                    }.fontSize(14).margin(5)
                    Button("FIT_XY").onClick{ =>
                        scaleType = ScaleType.FIT_XY
                        model.setScaleType(scaleType)
                    }.fontSize(14).margin(5)
                }.width(100.percent)

            Flex(FlexParams(direction: FlexDirection.Row, alignItems: ItemAlign.Center,
                justifyContent: FlexAlign.Start)) {
                    Button("CENTER").onClick{ =>
                        scaleType = ScaleType.CENTER
                        model.setScaleType(scaleType)
                    }.fontSize(14).margin(5)
                    Button("CENTER_CROP").onClick{ =>
                        scaleType = ScaleType.CENTER_CROP
                        model.setScaleType(scaleType)
                    }.fontSize(14).margin(5)
                    Button("CENTER_INSIDE").onClick{ =>
                        scaleType = ScaleType.CENTER_INSIDE
                        model.setScaleType(scaleType)
                    }.fontSize(14).margin(5)
                }.width(100.percent)

            Flex(FlexParams(direction: FlexDirection.Row, alignItems: ItemAlign.Center,
                justifyContent: FlexAlign.Start)) {
                    Text("设置长宽：默认 300 * 300").fontSize(14)
                }.width(100.percent)

            Flex(FlexParams(direction: FlexDirection.Row, alignItems: ItemAlign.Start,
                justifyContent: FlexAlign.Center)) {
                    // 两个编辑框
                    TextInput(placeholder: "300")
                        .setType(InputType.Number)
                        .placeholderColor(0x0000FF)
                        .placeholderFont(size:20)
                        .caretColor(Color.BLUE)
                        .fontSize(20)
                        .margin(5)
                        .onChange({value: String =>
                            compWidth = Float64.parse(value)
                        })

                    TextInput(placeholder: "300")
                        .setType(InputType.Number)
                        .placeholderColor(0x0000FF)
                        .placeholderFont(size:20)
                        .caretColor(Color.BLUE)
                        .fontSize(20)
                        .margin(5)
                        .onChange({value: String =>
                            compHeight = Float64.parse(value)
                        })
                }.width(100.percent)

            Flex(FlexParams(direction: FlexDirection.Row, alignItems: ItemAlign.Center,
                justifyContent: FlexAlign.Start)) {
                    Text("加载方式:")
                    Button("工程路径").onClick{ =>
                        if(canClick1){
                            canClick1 = false
                            canClick2 = false
                            canClick3 = false

                            gifLoopCount = 0
                            gifAutoPlay = false
                            model.destroy()
                            let s1: Int64 = SystemDateTime.getTime(isNano:true)
                            let modelx: ControllerOptions = ControllerOptions()
                            modelx.setOpenHardware(true)
                                .setScaleType(scaleType)
                                .setSpeedFactor(speedFactor)
                                .setLoopFinish({loopTime: Option<Int64> =>
                                    launch {
                                        gifLoopCount++
                                        loopHint = "当前gif循环了 ${this.gifLoopCount} 次,耗时= ${loopTime} ms"
                                    }
                                })

                            parseHint = "正在解析中,请等待"

                            let buffer: Array<UInt8> = ResourceLoader.loadMedia(sourceId, globalAbilityContext)
                            modelx.loadBuffer(buffer, {error: Option<String> =>
                                if (let Some(v) <- error) {
                                    AppLog.error("------------------------loadMediaByWorker error =" + v)
                                    parseHint = "解析失败：${v}"
                                } else {
                                    let e1: Int64 = SystemDateTime.getTime(isNano:true)
                                    parseHint = "解析完成，耗时= ${e1 - s1} ns"
                                    AppLog.error("--------------------------loadMedia加载解析成功回调绘制！")
                                    gifAutoPlay = true
                                    model = modelx
                                }

                                canClick1 = true
                                canClick2 = true
                                canClick3 = true
                            })
                        }
                    }

                    Button("本地路径").onClick{ =>
                        if(canClick2){
                            canClick1 = false
                            canClick2 = false
                            canClick3 = false

                            gifLoopCount = 0
                            gifAutoPlay = false
                            model.destroy()
                            let s1: Int64 = SystemDateTime.getTime(isNano:true)
                            let modelx: ControllerOptions = ControllerOptions()
                            modelx.setOpenHardware(true)
                                .setScaleType(scaleType)
                                .setSpeedFactor(speedFactor)
                                .setLoopFinish({loopTime: Option<Int64> =>
                                    launch {
                                        gifLoopCount++
                                        loopHint = "当前gif循环了 ${this.gifLoopCount} 次,耗时= ${loopTime} ms"
                                    }
                                })

                            parseHint = "正在解析中,请等待"

                            let buffer: Array<UInt8> = ResourceLoader.loadRawFile(filePath)
                            modelx.loadBuffer(buffer, {error: Option<String> =>
                                if (let Some(v) <- error) {
                                    AppLog.error("------------------------loadMediaByWorker error =" + v)
                                    parseHint = "解析失败：${v}"
                                } else {
                                    let e1: Int64 = SystemDateTime.getTime(isNano:true)
                                    parseHint = "解析完成，耗时= ${e1 - s1} ns"
                                    AppLog.error("--------------------------loadMedia加载解析成功回调绘制！")
                                    gifAutoPlay = true
                                    model = modelx
                                }

                                canClick1 = true
                                canClick2 = true
                                canClick3 = true
                            })
                        }
                    }

                    Button("网络下载").onClick{ =>
                        if(canClick3){
                            canClick1 = false
                            canClick2 = false
                            canClick3 = false
                            // 关闭动画
                            gifAutoPlay = false
                            // 销毁上一次资源
                            model.destroy()
                            let s1: Int64 = SystemDateTime.getTime(isNano:true)
                            // 新创建一个modelx，用于配置用户参数
                            let modelx = ControllerOptions()

                            modelx.setOpenHardware(true)
                                .setScaleType(scaleType) // 设置图像和组件的适配类型
                                .setSpeedFactor(speedFactor) // 设置播放速率
                                .setLoopFinish({loopTime: Option<Int64> =>
                                    launch {
                                        gifLoopCount++
                                        loopHint = "当前gif循环了 ${this.gifLoopCount} 次,耗时= ${loopTime} ms"
                                    }
                                }) // 配置回调动画结束监听，和耗时监听

                            // 加载网络图片,getContext(this)中的this指向page页面或者组件都可以
                            ResourceLoader.downloadDataWithContext(Model(
                                    "https://5b0988e595225.cdn.sohucs.com/images/20181003/3f6532d9f74c425099c622a76cd99796.gif"
                            ), globalAbilityContext, {sucBuffer: Array<Byte> =>
                                 // 网络资源sucBuffer返回后处理
                                modelx.loadBuffer(sucBuffer, { error: Option<String> =>

                                    if (let Some(v) <- error) {
                                        AppLog.error("------------------------loadMediaByWorker error =" + v)
                                        parseHint = "解析失败：${v}"
                                    } else {
                                        let e1: Int64 = SystemDateTime.getTime(isNano:true)
                                        parseHint = "解析完成，耗时= ${e1 - s1} ns"
                                        AppLog.error("-----------------------------网络加载解析成功回调绘制！")
                                        gifAutoPlay = true
                                        model = modelx
                                    }

                                    canClick1 = true
                                    canClick2 = true
                                    canClick3 = true
                                })
                            }, { str: String =>
                               // 用户根据返回的错误信息，进行业务处理(展示一张失败占位图、再次加载一次、加载其他图片等)
                               parseHint = "网络加载失败：${str}"
                            })

                        }
                    }
                }.width(100.percent).height(60)

            Flex(FlexParams(direction: FlexDirection.Row, alignItems: ItemAlign.Center,
                justifyContent: FlexAlign.Start)) {
                    Text("控制")
                    Button("开启").onClick{ =>
                        gifAutoPlay = true
                    }.margin(left: 3)

                    Button("暂停").onClick{ =>
                        gifAutoPlay = false
                    }.margin(left: 3)

                    Button("重置").onClick{ =>
                        gifReset = !gifReset
                    }.margin(left: 3)
                }.width(100.percent).height(40).backgroundColor(0xE5E5E5).margin(bottom:5)

            Flex(FlexParams(direction: FlexDirection.Column, alignItems: ItemAlign.Center,
                justifyContent: FlexAlign.Center)) {
                    // 在ARKUI的其他容器组件中添加该组件 如果需要绑定滚动组件内部可见/不可见状态 gif自动暂停开始播放能力,只需要加上bindScroller字段即可。
                    GIFComponent(model: model, autoPlay: gifAutoPlay, resetGif: gifReset, canvasWidth: compWidth, canvasHeight: compHeight)
                }.width(100.percent).height(50.percent).backgroundColor(0xD5D5D5)
        }
    }
}