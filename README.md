# Message_Forwarding
这是一个运行在 Android / Magisk 环境下的通知转发模块：把指定应用的系统通知内容转发到企业微信、钉钉或飞书。

## 功能
- 按包名筛选通知：短信、来电、其它 App 通知
- 三通道推送：企业微信 / 钉钉 / 飞书（Webhook）
- 黑名单/白名单关键词过滤
- 消息去重：同一通知 key 不变但内容更新时，也会识别为新消息
- 低电量提醒、蓝牙开关控制

## 安装
1. 确保系统有可用的 `curl`（安装脚本会检测；缺少会直接中止刷入）。
2. 用 Magisk 从本地刷入模块 zip。

## 配置
- 配置文件：`/data/adb/modules/Message_Forwarding/config.conf`
- 日志文件：`/data/adb/modules/Message_Forwarding/log.log`

必填开关：
- `enable_forwarding=1` 启用模块总开关（旧配置 `work_weixin=1` 仍兼容）
- `app=包名|包名|...` 需要转发的应用包名列表

通道开关与参数：
- 企业微信：`wx_switch=1` + `wx_corpid` + `wx_secret` + `wx_agentid`
- 钉钉：`dd_switch=1` + `dd_Webhook`（可选：`dd_secret` 启用加签）
- 飞书：`fs_switch=1` + `fs_Webhook`

## 排障
- 模块目录没有 `log.log`：通常是脚本未运行或配置未生效；先确认 `enable_forwarding=1`，再查看 Magisk 日志。
- 无法推送且日志提示缺少 curl：先安装 curl 模块，或在模块目录放置可执行的 `curl`。
- 锁屏收不到：部分系统锁屏时不会刷新通知内容，需按 `config.conf` 顶部说明调整系统通知/锁屏策略。
