# ZekunDemo

一个 iOS 小程序（Mini Program）宿主容器示例工程 —— 演示宿主 App 如何托管、启动与管理第三方 Web 应用，并实现性能归因、宿主能力注入与环境切换。

## 关于本仓库

- 本仓库是**宿主侧（Host App）的参考实现**，包含完整可读的宿主代码、调用时序图与接入指南。
- 小程序**运行时 SDK（`MacleKit`）由第三方提供，不在本仓库内**。本仓库不包含、也不分发该 SDK 的二进制或源码。
- `MacleSdk` / `MacleStyle` / `MacleAppInfo` 等 API 属于该 SDK 的公开接口，宿主代码通过它们与运行时交互。
- 因此本仓库**无法单独编译运行**，需要自行获取 SDK 后放入 `Vendor/`。详见 [docs/INTEGRATION.md](docs/INTEGRATION.md)。

> 仓库的价值在于：宿主侧需要实现的下载、更新、子包、生命周期、扩展能力、性能归因等**完整工程实践**，以及配套的设计文档。

---

## 目录

- [它解决什么问题](#它解决什么问题)
- [功能一览](#功能一览)
- [工程结构](#工程结构)
- [快速开始](#快速开始)
- [文档](#文档)
- [安全说明](#安全说明)
- [已知限制](#已知限制)
- [License](#license)

---

## 它解决什么问题

企业 App 想把一部分页面交给 Web 团队快速迭代，但又不能放弃原生体验、
登录态与支付通道。小程序容器就是这套方案的 iOS 端实现：

```
宿主 App ──► 小程序运行时 ──► 小程序包（JS + 页面）
    │                              │
    │  下载 / 更新 / 缓存           │  调用宿主能力
    │  宿主能力注入（支付、token）  │
    └──────── 性能上报 ────────────┘
```

本工程演示了这条链路上宿主需要做的全部事情。

---

## 功能一览

### 1. 小程序生命周期

| 能力 | 实现位置 |
|---|---|
| 搜索小程序（分页） | `index/IndexVC.m`、`index/model/MinipAPI.m` |
| 扫码进入体验版 | `index/IndexVC.m` |
| 拉取体验包 | `index/model/MinipAPI.m`（`ZKMinipTrialRequest`） |
| 下载小程序包 | `common/MinipDownloader.m` |
| 启动与样式定制 | `common/MinipLauncher.m` |
| 子包按需下载 | `common/MinipLauncher.m`（`downloadSubPackage:`） |
| 版本检查与更新 | `common/MinipLauncher.m`（`checkForUpdate:`） |
| 运行中实例管理 | `running/RunningVC.m` |

### 2. 宿主能力注入

小程序运行在沙箱里，访问不到宿主的支付、登录态和原生页面。宿主通过
SDK 注册「扩展 API」与「扩展权限」来开放这些能力：

- `ZekunHostBridge.m` 注册了 `getAppLocale`、`getMiniAppToken`、`startPay`、
  `startAppPage`、`getBackendServerUrl` 等接口
- 支付接口通过 `checkAuthority` 做权限校验，授权状态变化会上报给宿主审计

### 3. 外观定制

- 胶囊按钮：深浅两套配色（`capsuleStyleMap`）
- 下拉菜单：宿主可注入自定义功能项（`common/menu/ZekunMenuItems.m`）
- 导航栏：返回图标可替换

### 4. 启动性能归因

`utils/EventReporter.m` 把 SDK 抛出的阶段事件结算成 5 个指标：

| 指标 | 含义 |
|---|---|
| `appLaunch` | 端到端启动耗时 |
| `downloadPackage` | 包下载耗时 |
| `evaluateScript` | JS 注入耗时 |
| `firstRender` | 首屏渲染耗时 |
| `appLaunchExDownload` | 剔除下载后的纯启动耗时 |

### 5. 环境与调试

设置页支持切换公有云/私有云、替换基础库、清缓存、指定启动页跳转路径。

---

## 工程结构

```
ZekunDemo/
├── AppDelegate.{h,m}              宿主入口
├── config/
│   └── AppConfig.{h,m}            环境 / URL / 持久化 Key 的统一出口
├── common/
│   ├── MinipLauncher.{h,m}        ★ 启动器，实现 SDK delegate
│   ├── MinipDownloader.{h,m}      下载器（进度、URL 修正、TLS 校验）
│   ├── ZekunHostBridge.{h,m}      SDK 初始化 + 扩展 API/权限注册
│   ├── ZKBaseNavigationVC.{h,m}   导航基类
│   └── menu/ZekunMenuItems.{h,m}  自定义下拉菜单项
├── index/
│   ├── IndexVC.{h,m}              首页：搜索 / 扫码 / 历史
│   ├── model/
│   │   ├── MinipInfo.{h,m}        数据模型（兼容两套后端字段）
│   │   ├── MinipAPI.{h,m}         列表 / 体验包 / 子包 / 版本
│   │   ├── AccessTokenAPI.{h,m}   OAuth 与开发者登录
│   │   ├── DeveloperLogin.{h,m}   登录状态检查
│   │   └── ObsProxyAPI.{h,m}      私有云下载代理
│   └── view/
│       ├── MinipCell.{h,m}        列表单元格
│       └── MinipListDataSource.{h,m}
├── running/                       运行中实例列表
├── setting/SettingVC.{h,m}        调试设置
└── utils/
    ├── EventReporter.{h,m}        ★ 性能指标结算
    ├── PerformanceReport.{h,m}    上报数据结构
    ├── SandboxPaths.{h,m}         沙盒路径
    └── UIColor+Hex.{h,m}

ZekunDemoUITests/                  UI 自动化测试（59 个用例）
docs/
├── SEQUENCE.md                    ★ 完整调用时序图
└── INTEGRATION.md                 ★ 脱离 Demo 的接入指南
```

---

## 快速开始

```bash
git clone <your-repo-url>
cd ZekunDemo
# 1. 把 SDK 产物放到 Vendor/MacleKit（结构见 docs/INTEGRATION.md 第 2 节）
# 2. 安装依赖
pod install
# 3. 打开 workspace
open ZekunKit.xcworkspace
```

**必须真机运行**：SDK 含 arm64 设备切片，模拟器无法链接。

首次启动后在「设置」页把环境切到你的后端，填写私有云域名。

### SDK 环境变量

私有云 OAuth 凭据不在源码里，通过 Scheme 的环境变量注入：

| 变量 | 说明 |
|---|---|
| `ZK_OAUTH_CLIENT_ID` | OAuth client_id |
| `ZK_OAUTH_CLIENT_SECRET` | OAuth client_secret |

未配置时应用仍可运行，只是私有云的 OAuth 分支会提示未配置。

---

## 文档

| 文档 | 内容 |
|---|---|
| [docs/SEQUENCE.md](docs/SEQUENCE.md) | 扫码 → 拉体验包 → 下载 → 启动 → 上报，完整 Mermaid 时序图与错误路径 |
| [docs/INTEGRATION.md](docs/INTEGRATION.md) | 如何在**你自己的工程**里接入运行时，含上线检查清单 |

---

## 安全说明

本工程在整理过程中修复了几处会导致生产事故的问题：

| 问题 | 处理 |
|---|---|
| OAuth `client_secret` 明文入库 | 改为环境变量注入 |
| 无条件接受任意 TLS 证书 | 改为系统默认校验 |
| `NSAllowsArbitraryLoads = true` | 改为 `false` |
| 分页页码写成 `= +1`，永远拉第一页 | 改为 `+= 1` |
| 下载回调直接用可能已删除的临时文件 | 在回调内同步转移 |
| 登录弹窗按钮未真正登录 | 改为显式「暂不登录」并处理无 token 分支 |

**如果你要基于本仓库二次开发，请务必先读 [docs/INTEGRATION.md](docs/INTEGRATION.md) 第 8 节的上线检查清单。**

---

## 已知限制

- **运行时 SDK 需自行提供**，本仓库不包含也不分发 SDK，因此不能单独运行
- UI 测试依赖具体后端环境，需要可访问的测试服务
- 部分后端接口路径仍保留原有命名，接入你自己的服务时需要替换
- 示例中的后端域名（`127.0.0.1`、私有网段）均为占位符，需替换

## 贡献

欢迎提 Issue 讨论宿主容器的设计。提交 PR 前请确认：

- 未引入任何真实凭据、内网地址或第三方二进制
- 新增代码通过 `clang-format` 风格检查（跟随现有文件风格）

---

## License

MIT —— 见 [LICENSE](LICENSE)。
