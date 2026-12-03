# 调用时序图：扫码 → 拉体验包 → 下载 → 启动 → 上报

本文按代码实际执行顺序，完整描述一次「扫码进入体验版小程序」的调用链，并标注每一步落在哪个文件。

> 阅读前提：`MacleSdk` / `MacleAppProtocol` / `MacleSdkDelegate` 属于运行时 SDK，本仓库只包含宿主侧代码。
> 下图中标 **【宿主】** 的是本仓库负责的部分，标 **【SDK】** 的是运行时内部行为。

---

## 0. 全景图

```mermaid
sequenceDiagram
    autonumber
    actor User as 用户
    participant VC as IndexVC<br/>(宿主首页)
    participant Login as DeveloperLogin
    participant Scan as ScanKit<br/>(系统/三方)
    participant API as MinipAPI<br/>(YTKNetwork)
    participant DL as MinipDownloader
    participant SDK as MacleSdk
    participant Launcher as MinipLauncher
    participant Event as EventReporter
    participant Server as 后端服务

    User->>VC: 点击「扫一扫」
    VC->>Login: ensureLoginOnViewController:allowAnonymous:YES
    alt 本地 token 有效
        Login-->>VC: completion(YES)
    else 未登录
        Login->>User: 弹出登录框
        User-->>Login: 输入账号密码
        Login->>Server: POST developerLoginUrl
        Server-->>Login: auth_token
        Login->>Login: 写入 ZKKeyAccessToken
        Login-->>VC: completion(YES)
    end

    VC->>Scan: present 扫码控制器
    User-->>Scan: 对准小程序码
    Scan-->>VC: defaultScanDelegateForDicResult:
    Note over VC: 解析 parserDic.sceneType
    alt sceneType == "WebSite"
        VC->>API: 把 URL 作为 scanUrl 直接透传查询
    else 小程序码
        Note over VC: 读取 data.app_id / data.version
        VC->>Event: clickMiniApp
        VC->>API: ZKMinipTrialRequest 拉体验包
        API->>Server: POST trialUrl {app_id, version}
        Server-->>API: app_info + package.url
        API-->>VC: ZKMinipInfo
        VC->>Launcher: startInViewController:isTrial:YES
        Launcher->>Event: clickMiniApp
        Launcher->>SDK: createMacleApp(MacleAppInfo)
        SDK->>Launcher: delegate download:resultHandler:
        Launcher->>Event: startDownloadPack
        Launcher->>DL: download(package.url)
        DL->>Server: GET 包文件
        Server-->>DL: 文件数据
        DL-->>Launcher: temporaryPath
        Launcher->>Event: finishDownloadPack
        Launcher-->>SDK: resultHandler(YES, path)
        SDK->>SDK: 解压、校验、注入 JS
        SDK->>Launcher: startMiniApp / homepageFirstLoaded<br/>homepageFirstStartRender ...
        Launcher->>Event: 逐条缓存阶段事件
        SDK->>Launcher: homepageFirstFinishRender
        Launcher->>Event: reportEvent(homepageFirstFinishRender)
        Event->>Event: 结算 5 项指标
        Event->>Server: POST eventReportUrl
        SDK-->>User: 小程序首屏可见
    end
```

---

## 1. 阶段一：扫码前登录

**代码位置**：`ZekunDemo/index/IndexVC.m` → `onScanTapped` → `DeveloperLogin`

```mermaid
sequenceDiagram
    participant VC as IndexVC
    participant DL as DeveloperLogin
    participant REQ as ZKDeveloperLoginRequest
    participant Store as ZKStore

    VC->>DL: ensureLoginOnViewController:allowAnonymous:YES
    DL->>DL: hasValidToken?
    Note right of DL: token 存在 且<br/>now - issuedAt < tokenTTL(3500s)
    alt 有效
        DL-->>VC: completion(YES)
    else 无效
        DL->>VC: present 登录 UIAlertController
        VC-->>DL: 用户输入账号密码
        DL->>REQ: loginWithAccount:password:
        REQ-->>DL: auth_token
        alt 成功
            DL->>Store: setString(auth_token, ZKKeyAccessToken)
            DL->>Store: setInteger(now, ZKKeyAccessTokenTime)
            DL-->>VC: completion(YES)
        else 失败
            DL-->>VC: completion(NO)
        end
    end
```

**要点**

- 允许 `allowAnonymous` 时，用户可点「暂不登录」。此时仍能扫 `WebSite` 类型码，但拉体验包会因缺 token 失败——**这一行为在代码里显式降级，不再是"假装登录成功"**。
- token 有效期 3500 秒，与后端约定一致。过期后 `hasValidToken` 返回 `NO`，自动重新走登录。

---

## 2. 阶段二：解析扫码结果

**代码位置**：`IndexVC.m` → `defaultScanDelegateForDicResult:` → `handleScanResult:`

扫码回调的 `NSDictionary` 结构（由 ScanKit 提供）：

```jsonc
{
  "text": "原始文本",
  "parserDic": {
    "sceneType": "WebSite" | "other",
    "result": "{\"data\":{\"app_id\":\"...\",\"version\":\"...\"}}"
  }
}
```

分支判断：

| 条件 | 处理 |
|---|---|
| `sceneType == "WebSite"` | 把 `text` 作为查询地址透传，走普通搜索 |
| 否则 | 解析 `result` → 取 `data.app_id` / `data.version`，进入体验包流程 |
| `app_id` 为空 | 提示「二维码内容无法识别」，终止 |

`NSNull` 安全：所有 JSON 取值都经 `ZKStringValue` / `ZKObjectOrNull` 处理，不会因为字段缺失崩溃。

---

## 3. 阶段三：拉取体验包

**代码位置**：`IndexVC.m` → `fetchTrialPackageWithAppId:version:` → `ZKMinipTrialRequest`

```mermaid
sequenceDiagram
    participant VC as IndexVC
    participant REQ as ZKMinipTrialRequest
    participant Cfg as AppConfig
    participant Server as 后端

    VC->>VC: 记录 clickMiniApp 事件
    VC->>REQ: fetchTrialWithAppId:version:
    REQ->>Cfg: trialUrl
    Cfg-->>REQ: 拼好的完整地址
    REQ->>Server: POST { app_id, version }<br/>Header: Authorization / NTK
    alt 成功且含 package.url
        Server-->>REQ: { app_info: { ..., package: {...} } }
        REQ-->>VC: ZKMinipInfo
    else 凭证失效
        Server-->>REQ: resultCode = "invalid.cert.identity"
        REQ->>REQ: 清除本地 token
        REQ-->>VC: NSError(domain: invalid.cert.identity)
        VC->>VC: 提示「登录已过期，请重新登录」
    end
```

**要点**

- 请求地址、鉴权头全部来自 `AppConfig`，切换环境不需要改这里任何一行。
- 体验包接口在公有云用 `NTK` 头、私有云用 `access-token` 头，差异被 `ZKMinipTrialRequest` 内部吸收。

---

## 4. 阶段四：下载小程序包

这是最容易出问题的一段：**包不是宿主自己下的，而是 SDK 回调宿主要求下载**。

**代码位置**：`ZekunDemo/common/MinipLauncher.m` → `download:resultHandler:`

```mermaid
sequenceDiagram
    participant L as MinipLauncher
    participant E as EventReporter
    participant Proxy as ZKObsProxyRequest
    participant DL as MinipDownloader
    participant S as Server

    L->>E: startDownloadPack
    L->>L: shouldUseObsProxy?<br/>(私有云 && 开关开启)
    alt 走 OBS 代理
        L->>Proxy: proxyResourceUrl(原始地址)
        Proxy->>S: POST obsProxyUrl
        S-->>Proxy: { path: "/..." }
        Proxy-->>L: serviceHost + path
        Note over L: 代理失败则回退直连
    else 直连
        L->>L: 使用原始地址
    end
    L->>DL: download(url)
    DL->>DL: normalizedURLString<br/>(修正 %2F、按需百分号编码)
    DL->>S: GET 包文件
    S-->>DL: 分片数据
    DL-->>DL: didWriteData 回调进度
    DL->>DL: didFinishDownloadingToURL<br/>同步 move 到 tmp/<uuid>.zip
    DL-->>L: temporaryPath
    L->>E: finishDownloadPack
    L-->>L: resultHandler(YES, temporaryPath)
```

**关键约束**

1. `didFinishDownloadingToURL:` 返回后系统立即删除 `location`，因此该方法内必须**同步**把文件 `moveItemAtURL` 走。原实现直接在 completion handler 里用 `location.path`，存在文件已被删除的竞态。
2. URL 中的 `%2F` 必须是小写、大写都替换；原实现只处理了 `%2F`。
3. 证书校验使用系统默认（`PerformDefaultHandling`），**不再无条件接受任何服务端证书**。

---

## 5. 阶段五：启动小程序

**代码位置**：`MinipLauncher.m` → `startInViewController:isTrial:completion:`

```mermaid
sequenceDiagram
    participant L as MinipLauncher
    participant SDK as MacleSdk
    participant App as id<MacleAppProtocol>
    participant Store as ZKStore

    L->>L: 组装 MacleStyle<br/>(胶囊/菜单/导航栏)
    L->>L: 组装 MacleAppInfo<br/>(appId/appName/version/instanceId<br/>logo/url/isTrial/style/launchPath)
    L->>SDK: createMacleApp(appInfo)
    SDK-->>L: app
    L->>App: startApp:completion:
    App->>App: 本地已有包？<br/>是 -> 直接启动<br/>否 -> 回调 download:
    App-->>L: completion(success, msg)
    alt success
        L->>Store: 记录到 ZKKeyLastLaunchedApps
        L-->>L: completion(YES, msg)
    else failure
        L-->>L: completion(NO, msg)
    end
```

`MacleStyle` 的三处定制：

| 定制项 | 作用 |
|---|---|
| `capsuleShow` + `capsuleStyleMap` | 按小程序页面 `light`/`dark` 主题切换胶囊配色与图标 |
| `menus` | 向下拉菜单注入宿主功能项（`ZekunMenuSettings` / `ZekunMenuCustom`） |
| `naviStyle.naviBackImage` | 替换小程序导航栏返回图标 |

---

## 6. 阶段六：性能上报

**代码位置**：`ZekunDemo/utils/EventReporter.m`

SDK 在启动过程中通过 `MacleSdkDelegate` 的 `onEventReport:` 逐条抛出阶段事件，宿主先缓存、后结算。

```mermaid
sequenceDiagram
    participant SDK as SDK
    participant E as EventReporter
    participant Cache as events[appId]
    participant S as Server

    SDK->>E: startMiniApp
    E->>Cache: 缓存
    SDK->>E: homepageFirstLoaded
    E->>Cache: 缓存
    SDK->>E: homepageFirstStartRender
    E->>Cache: 缓存
    SDK->>E: homepageFirstFinishRender
    E->>E: 结算（终点事件）
    E->>Cache: 取出全部阶段
    E->>E: 计算 5 项指标
    E->>S: POST eventReportUrl
    Note right of E: 上报后清空该 appId 的缓存
```

### 指标口径

| 指标 ID | 计算方式 | 反映什么 |
|---|---|---|
| `appLaunch` | 首帧完成 − 点击图标 | 端到端总启动耗时 |
| `downloadPackage` | 下载完成 − 下载开始 | 包体积/网络质量 |
| `evaluateScript` | 首页加载完成 − 开始启动 | JS 注入与执行 |
| `firstRender` | 首帧完成 − 首帧开始 | 首屏渲染性能 |
| `appLaunchExDownload` | `appLaunch` − `downloadPackage` | 剔除下载后的纯启动耗时 |

### 异常处理

- 任一阶段缺失（时间戳为 0）：**跳过该项指标**，不抛异常、不产生负数耗时。
- 终点事件先到但没有任何前置事件：直接返回，不上报空样本。
- 上报失败只 `NSLog`，不打扰用户。
- `clearEventsForAppId:` 在用户手动停止小程序时清理，避免缓存泄漏。

---

## 7. 错误路径速查

| 场景 | 表现 | 恢复方式 |
|---|---|---|
| 未登录扫码 | 拉到体验包时 401 / `invalid.cert.identity` | 自动清 token，提示重新登录 |
| 包下载失败 | `resultHandler(NO, nil)`，小程序不启动 | 重新点击打开 |
| URL 含 `%2F` | 下载 404 | `normalizedURLString` 已自动修正 |
| OBS 代理不可用 | 日志告警 | 自动回退直连 |
| 基础库解压失败 | 设置页提示「基础库解压失败」 | 换源重试 |
| 服务暂停（`service_status != 0`） | 列表按钮置灰显示「不可用」 | 等后端恢复 |

---

## 8. 相关文件索引

| 阶段 | 文件 |
|---|---|
| 登录 | `ZekunDemo/index/model/DeveloperLogin.{h,m}`、`AccessTokenAPI.{h,m}` |
| 扫码 | `ZekunDemo/index/IndexVC.m` |
| 拉体验包 | `ZekunDemo/index/model/MinipAPI.{h,m}` |
| 下载 | `ZekunDemo/common/MinipDownloader.{h,m}` |
| 启动 | `ZekunDemo/common/MinipLauncher.{h,m}` |
| 样式/菜单 | `ZekunDemo/common/menu/ZekunMenuItems.{h,m}` |
| 上报 | `ZekunDemo/utils/EventReporter.{h,m}`、`PerformanceReport.{h,m}` |
| 配置 | `ZekunDemo/config/AppConfig.{h,m}` |
