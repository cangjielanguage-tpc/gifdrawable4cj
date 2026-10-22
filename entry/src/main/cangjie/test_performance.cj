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

@Entry
@Component
class TestPerformance {
    // gif绘制组件用户属性设置
    @State var model: ControllerOptions = ControllerOptions()
    // 是否自动播放
    @State var gifAutoPlay: Bool = true
    // 重置GIF播放，每次取反都能生效
    @State var gifReset: Bool = false

    @State var compWidth: Float64 = 300.0
    @State var compHeight: Float64 = 300.0

    @State var loadHint: String = "加载信息"
    @State var parseHint: String = "解析状态"

    var sourceId: Int32 = Int32(@r(app.media.startIcon).id)

    func build() {
        Column() {
            Flex(FlexParams(direction: FlexDirection.Row, alignItems: ItemAlign.Start,
                justifyContent: FlexAlign.Start)) {
                    Text("加载信息：").fontSize(14)
                    Text(loadHint).fontSize(14)
                }.width(100.percent)

            Flex(FlexParams(direction: FlexDirection.Row, alignItems: ItemAlign.Start,
                justifyContent: FlexAlign.Start)) {
                    Text("解析信息：").fontSize(14)
                    Text(parseHint).fontSize(14)
                }.width(100.percent)

            Divider().color(0x000000).strokeWidth(1).margin(top: 10, bottom: 10)

            Flex(FlexParams(direction: FlexDirection.Row, alignItems: ItemAlign.Center,
                justifyContent: FlexAlign.Start)) {
                    Text("解析工程内图片：").fontSize(14)
                }.width(100.percent)

            Flex(FlexParams(direction: FlexDirection.Column, alignItems: ItemAlign.Center,
                justifyContent: FlexAlign.Center)) {
                    // 在ARKUI的其他容器组件中添加该组件 如果需要绑定滚动组件内部可见/不可见状态 gif自动暂停开始播放能力,只需要加上bindScroller字段即可。
                    GIFComponent(model: model, autoPlay: gifAutoPlay, resetGif: gifReset, canvasWidth: compWidth, canvasHeight: compHeight)
                }.width(100.percent).height(1000.px).backgroundColor(0xD5D5D5)

            Flex(FlexParams(direction: FlexDirection.Row, alignItems: ItemAlign.Center,
                justifyContent: FlexAlign.Start)) {
                    Button("50K").onClick{ =>
                        sourceId = Int32(@r(app.media.startIcon).id)
                        startLoad(sourceId)
                    }.fontSize(14).margin(5).width(30.percent)
                    Button("100K").onClick{ =>
                        sourceId = Int32(@r(app.media.startIcon).id)
                        startLoad(sourceId)
                    }.fontSize(14).margin(5).width(30.percent)
                    Button("500K").onClick{ =>
                        sourceId = Int32(@r(app.media.startIcon).id)
                        startLoad(sourceId)
                    }.fontSize(14).margin(5).width(30.percent)
                }.width(100.percent)

            Flex(FlexParams(direction: FlexDirection.Row, alignItems: ItemAlign.Center,
                justifyContent: FlexAlign.Start)) {
                    Button("1M").onClick{ =>
                        sourceId = Int32(@r(app.media.startIcon).id)
                        startLoad(sourceId)
                    }.fontSize(14).margin(5).width(30.percent)
                    Button("5M").onClick{ =>
                        sourceId = Int32(@r(app.media.startIcon).id)
                        startLoad(sourceId)
                    }.fontSize(14).margin(5).width(30.percent)
                    Button("10M").onClick{ =>
                        sourceId = Int32(@r(app.media.startIcon).id)
                        startLoad(sourceId)
                    }.fontSize(14).margin(5).width(30.percent)
                }.width(100.percent)

            Flex(FlexParams(direction: FlexDirection.Row, alignItems: ItemAlign.Center,
                justifyContent: FlexAlign.Start)) {
                    Button("5M-20张图").onClick{ =>
                        sourceId = Int32(@r(app.media.startIcon).id)
                        startLoad(sourceId)
                    }.fontSize(14).margin(5).width(30.percent)
                    Button("10M-20张图").onClick{ =>
                        sourceId = Int32(@r(app.media.startIcon).id)
                        startLoad(sourceId)
                    }.fontSize(14).margin(5).width(30.percent)
                }.width(100.percent)
        }
    }

    func startLoad(id: Int32) {
        model.destroy()
        parseHint = "正在解析中,请等待"

        let s1: Int64 = SystemDateTime.getTime(isNano:true)
        let modelx: ControllerOptions = ControllerOptions()
        modelx.setOpenHardware(true)
            .setLoopFinish({loopTime: Option<Int64> => })

        let buffer: Array<UInt8> = ResourceLoader.loadMedia(id, globalAbilityContext)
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
        })
    }
}