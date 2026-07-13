# Open-Web-App - Google 服务移除清单

## 构建参数级修改（args.gn）

| 功能 | 状态 | 说明 |
|------|------|------|
| Google API Keys | ❌ 已清空 | google_api_key, client_id, client_secret 均设为空 |
| Chrome Sync | ❌ 已禁用 | enable_service_discovery=false, enable_one_click_signin=false |
| Safe Browsing | ❌ 已禁用 | safe_browsing_mode=0 |
| Google Translate | ❌ 已禁用 | enable_translate=false |
| 遥测上报 | ❌ 已禁用 | metrics/hwid/domain_reliability/reporting/rlz 全部关闭 |
| Google Update | ❌ 已禁用 | enable_updater=false |
| Captive Portal 检测 | ❌ 已禁用 | 不再连接 Google 服务器进行网络探测 |
| GCM/FCM 推送 | ❌ 已禁用 | enable_gcm=false |
| Google Now/Feed | ❌ 已禁用 | enable_google_now=false |
| 受监管用户 | ❌ 已禁用 | 移除 Family Link 依赖 |
| Hangouts 扩展 | ❌ 已禁用 | enable_hangout_services_extension=false |
| Chrome Remote Desktop | ❌ 已禁用 | enable_remoting=false |
| Chrome Web Store | ❌ 已禁用 | enable_webstore=false |
| Widevine DRM | ❌ 已禁用 | 移除 Google DRM（影响 Netflix 等流媒体） |
| ARCore | ❌ 已禁用 | 移除 Google AR 集成 |
| RLZ 追踪 | ❌ 已禁用 | remove Google RLZ tracking library |
| 后台模式 | ❌ 已禁用 | 不再后台驻留 |
| mDNS | ❌ 已禁用 | 局域网设备发现 |

## 保留的功能

| 功能 | 状态 | 说明 |
|------|------|------|
| WebRTC | ✅ 保留 | 使用 OpenH264 替代 Google 编码器 |
| 扩展支持 | ✅ 保留 | 可手动安装 .crx 扩展 |
| 打印/PDF | ✅ 保留 | 完整打印和 PDF 查看功能 |
| 开发者工具 | ✅ 保留 | DevTools 完整可用 |
| 拼写检查 | ✅ 保留 | 使用本地词典 |

## 可选源码级修改

以下修改需要手动审查和适配：

1. **默认搜索引擎**: 将 Google 替换为 DuckDuckGo 或自定义搜索引擎
2. **User-Agent 字符串**: 移除 Chrome 品牌标识
3. **about:version 页面**: 修改显示的浏览器名称
4. **Google DNS**: 移除 8.8.8.8/8.8.4.4 硬编码
5. **Google URL 常量**: 修改 google_util.cc 中的 Google 服务 URL
6. **新标签页**: 移除 Google 搜索框
7. **错误页面**: 移除 "建议" 中的 Google 搜索
8. **密码管理器**: 断开与 Google 账号的关联

## 注意事项

1. **Widevine**: Netflix、Disney+、Amazon Prime Video 等流媒体服务依赖 Widevine DRM，禁用它将无法播放
2. **Safe Browsing**: 禁用后将失去恶意网站保护，建议使用第三方替代方案
3. **扩展**: 虽然可手动安装，但没有 Web Store 自动更新
