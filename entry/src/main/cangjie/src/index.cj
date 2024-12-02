/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2023-2024. All rights reserved.
 */
package ohos_app_cangjie_entry

import ohos.state_manage.*
import ohos.state_macro_manage.*

// 主界面
@Entry
@Component
class MyView {
    
    func build() {
        Row {
            Column {
                Text("Gifdrawable测试").width(100.percent).align(Alignment.Center).fontSize(25)

                Divider().color(0x000000).strokeWidth(1).margin(top: 10, bottom: 10)

                Button("基础功能展示界面").height(40).fontColor(0xFFFFFF).backgroundColor(0xFF0000)
                    .margin(top: 5, bottom: 5).align(Alignment.Center).fontSize(16)
                    .onClick {
                        Router.push(url: "TestAbility")
                    }

                Button("性能测试界面").height(40).fontColor(0xFFFFFF).backgroundColor(0xFF0000)
                    .margin(top: 5, bottom: 5).align(Alignment.Center).fontSize(16)
                    .onClick {
                        Router.push(url: "TestPerformance")
                    }

            }.width(100.percent)
        }.height(100.percent)
    }
}
