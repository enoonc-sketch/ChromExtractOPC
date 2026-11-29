# ChromExtractOPC — 色谱提取 OPC UA 服务

把 GCP DataBrowser 日志数据库（`*_V3.db`）或 `.mbd` 谱图文件里的谱图曲线提取出来，
一方面照旧导出 **CSV 数据表**，另一方面作为 **OPC UA Server** 对外发布，
供 DCS / SCADA / 实时数据库 / 组态软件直接订阅读取。

- 服务端基于标准 **OPC UA（IEC 62541）**，任何符合规范的客户端均可连接
  （KEPServerEX / UA Expert / WinCC / iFIX / Ignition / 各 DCS 的 OPC UA 客户端等）。
- 打包后是**单个 EXE**，目标电脑**无需安装 Python**，拷过去就能用。

完整使用说明见 [OPCUA-Guide.md](OPCUA-Guide.md)。

## 运行方式（v2.9 起：桌面软件）

**双击 `ChromExtractOPC.exe` 就打开主窗口，OPC UA 服务随窗口自动启动；关闭窗口即停止服务。**
不再有后台静默运行、Windows 服务、开机自启计划任务（`--background`、`--status`、`--stop`、
`--install-service` 等参数已删除，带这些参数启动会提示并退出）。DCS/SCADA 需要数据期间请保持窗口打开（可最小化）。

主窗口（v3.2 起）是“**左侧分组导航 + 右侧内容区**”，不再是 14 个平铺的标签页：

```
┌──────────────────────────────────────────────────────────────────────────────
│ ● 运行中 [▶ 启动服务][■ 停止服务][重启服务]   当前用户：boss（管理员）[登录][注销][锁定] [语言▼] [网页设置]   ← 顶部工具栏
├───────────────────────┬──────────────────────────────────────────────────────
│ ▾ 监控                 │  监控 › 总览
│     总览               │  [服务状态] [OPC UA 端点] [在线客户端] [通道数]
│     通道数据           │  [当前告警] [最近周期时间] [Modbus 转发]      ← 卡片，点击跳转
│     谱图预览           │  服务完整状态 + 安全摘要
│     告警               │  最近告警（最多 5 条）
│ ▾ 数据                 │
│     历史与对比         │  （其它页面：分区域滚动；内容多的页面用子标签，
│   🔒 导出 CSV / 数据源 │    如 告警 = 当前告警 / 设备检测 / 通知设置）
│     运行报表           │
│ ▾ 通讯                 │  （有表单字段的页面，底部出现“保存设置 / 放弃修改”栏）
│     客户端连接         │
│   🔒 Modbus 转发       │
│   🔒 通讯诊断          │
│   🔒 驱动 / 连接测试   │
│ ▾ 系统                 │
│   🔒 常用设置          │
│   🔒 安全与账号        │
│   🔒 权限与审计        │
│   🔒 备份与还原        │
├───────────────────────┴──────────────────────────────────────────────────────
│ 运行日志面板（默认收起；展开后显示在这里，不占主区）
├──────────────────────────────────────────────────────────────────────────────
│ 服务：运行中 | 端口：4840 | 连接数：2 | 告警：1 | 最后扫描：2026-11-26 10:00:30      ▲ 运行日志   ← 底部状态栏
└──────────────────────────────────────────────────────────────────────────────
```
（🔒 = 当前身份没有权限：灰色 + 锁图标，点击会说明需要什么角色并可直接登录；图中是“未登录 = 操作员”时的样子。）

| 分组 › 页面 | 内容（括号里是 v3.1 的原位置） |
|---|---|
| **监控 › 总览**（v3.2 新增，默认首页） | 7 张卡片：服务状态、OPC UA 端点、在线客户端数、通道数、当前告警数、最近周期时间、Modbus 转发状态，**点击卡片跳到对应页面**（服务状态 → 展开运行日志；端点 → 常用设置的“OPC UA 服务”子标签）；下方是服务完整状态、安全摘要、最近 5 条告警 |
| **监控 › 通道数据** | 每个通道（站点 / 应用 / 流路 / 检测器）的最新周期时间、周期号、点数、采样间隔、时长、状态 / 告警、最后更新，每 5 秒刷新；**双击一行跳到谱图预览**（原“通道数据”页） |
| **监控 › 谱图预览** | Canvas 画最新周期谱图（原始值 / 微伏 / 值），**峰识别与峰表**（参数可调、标峰号和基线、导出峰表 CSV）（原“谱图预览”页） |
| **监控 › 告警** | 子标签“当前告警”（运行告警 + 静默状态 + 通道告警设置，原“运行状态”页）、“设备检测”（原“运行状态”页）、“通知设置”（告警阈值、群机器人、静默时段、邮件通知，原“告警与通知”页） |
| **数据 › 历史与对比** | 按日期 / 通道查询历史周期、多选叠加对比、导出 CSV（原“历史对比”页） |
| **数据 › 导出 CSV / 数据源** | 选择 / 添加数据目录、查看数据源、导出 CSV（原“数据与导出”页）+ 扫描周期 / 最近周期数 / 最大点数、远程 ExportCSV 与导出目录（原“系统设置”的“数据源”“CSV 导出”区域） |
| **数据 › 运行报表** | 按日 / 按班生成 .xlsx + .html，窗口运行期间自动生成（原“运行报表”页） |
| **通讯 › 客户端连接** | 当前 OPC UA 会话与连接数 / 上限（原“客户端连接”页） |
| **通讯 › Modbus 转发** | Modbus TCP 只读从站设置、寄存器映射表、导出映射表 CSV（原“Modbus 转发”页） |
| **通讯 › 通讯诊断** | 子标签“IP 扫描 / 端口扫描 / 串口诊断”（原“通讯诊断”页的三个区域） |
| **通讯 › 驱动 / 连接测试** | 顶部快捷栏“智能诊断 / 数据传输检测 / 发送测试数据 / 485配型诊断”（原顶部第二行按钮）；子标签“驱动与环境 / 连接测试 / Modbus Poll / Modbus Slave / 稳定性测试”（原“诊断工具”页） |
| **系统 › 常用设置** | 子标签“常用”（常用配置、告警桌面提醒、启动与登录、界面语言，原“常用设置”页）、“OPC UA 服务”“高级设置”（原“系统设置”的两个区域） |
| **系统 › 安全与账号** | 安全摘要 + “安全设置…”、登录账号与一键加固、安全体检（原“系统设置”的“登录账号”“安全体检”区域） |
| **系统 › 权限与审计** | 账号与角色、桌面登录 / 空闲锁定、操作审计日志查询 / 防篡改校验 / 导出（原“备份与审计”页） |
| **系统 › 备份与还原** | 导出配置备份、从备份还原（原“备份与审计”页） |
| 顶部工具栏 | 状态指示灯 + **启动 / 停止 / 重启服务**；右侧当前用户与角色、登录 / 注销 / **锁定** / 创建管理员…、**语言切换**、**网页设置**（打开网页设置页） |
| 菜单栏 | 文件（打开日志文件夹 / 日志文件、退出）、服务（启动 / 停止 / 重启、**自检**）、工具（打开网页设置页、安全设置…、智能诊断、数据传输检测、发送测试数据、485配型诊断）、视图（回到总览、显示 / 隐藏运行日志、展开 / 折叠全部分组）、语言 / Language |
| 底部 | 状态栏：服务状态、端口、连接数、告警数、最后扫描时间；右侧“▲ 运行日志”展开 / 收起日志面板（收起时有新警告 / 错误会显示条数） |

- **页面按需加载（v3.2）**：打开窗口只建“总览”（或上次的页面），其它页面第一次点开时才建；定时刷新只刷新当前看得见的页面（通道 / 谱图 / 设备检测 / 稳定性测试等不在看的时候不读数据），切回来时立即补一次，窗口更轻快。
- **记住上次的页面和窗口大小（v3.2）**：关闭窗口时保存到 `desktop_last_page` / `desktop_geometry`，下次打开回到同一页、同样大小；页面不存在或当前身份没有权限时回到“总览”。默认 1100×720，最小 900×600；导航宽度按当前语言最长的文字自适应。
- 分组标题（▾ 监控 等）点击可折叠 / 展开；菜单“视图”可一次展开 / 折叠全部。
- **现代主题（v3.3）**：浅色 / 深色两套配色，或“跟随系统”（按 Windows“设置 → 个性化 → 颜色 → 选择默认应用模式”，读不到按浅色）。
  在菜单“**视图 → 主题**”或“**系统 › 常用设置 → 常用 → 界面语言与主题**”里切换，**即时生效**并保存到 `desktop_theme`（`light` / `dark` / `auto`）。
  - 侧栏浅灰（深色主题为深色），选中项左侧有主色色条，鼠标悬停高亮；分组标题小号加粗（英文大写）；无权限页面锁图标 + 灰字；
  - 顶部工具栏扁平按钮，服务指示灯绿 / 黄 / 红 / 灰；按钮分**主按钮**（启动、保存、登录、开始…）/ **次按钮** / **危险按钮**（停止、删除、还原…）三种；
  - 总览卡片带边框和顶部状态色条、图标字符、大号数字，悬停时边框变主色；区域改为白底（深色为深灰）卡片；
  - 表格行高加大、斑马纹、表头扁平，告警行用**浅红底**（不是刺眼的红字），屏蔽行浅黄底，离线行灰字；
  - 子标签、输入框、下拉框、进度条、滚动条（无箭头的扁平滚动条）、状态栏、日志面板（等宽字体，WARNING 黄 / ERROR 红）都跟随主题；
    谱图预览、历史叠加对比、峰标注、稳定性曲线的网格线 / 坐标轴 / 曲线颜色也随深浅色切换。
  - 不依赖任何第三方主题库：只用 Python 自带的 `ttk.Style`（以 `clam` 为底）自定义，打包和现场环境与 v3.2 完全相同。
  - **高 DPI**：在 125% / 150% 缩放的 Windows 上声明 DPI 感知并设置 Tk 缩放，文字清晰不模糊；行高、内边距、默认 / 最小窗口尺寸随缩放放大。
  - 配色对比度按 WCAG 计算并写进单元测试：正文、告警色与背景 ≥ 4.5:1，灰显 ≥ 3:1（见 `tests/test_theme.py`）。

- **登录与权限（v3.1）**：窗口顶部有登录栏。没登录 = **操作员（只看）**；**工程师**可改配置、启停服务、诊断、导出、编辑 Modbus 映射、生成报表；**管理员**另可管理账号与角色、安全设置、备份与还原、导出审计日志。账号就是 `config.json` 的 `users`（PBKDF2 哈希，和 OPC UA 登录同一套），角色在 `user_roles`；第一次使用时点“**创建管理员…**”。空闲 `desktop_idle_lock_minutes`（默认 15）分钟自动锁定回只读。服务随窗口自动启动不需要登录。
- **操作审计（v3.1）**：窗口和网页设置页的每次修改都追加到 `logs\audit.log`（时间、用户、来源、操作、修改前 / 后，密码等敏感值打码），每行带 SHA-256 哈希链，删改任何一行都能被“校验防篡改”发现。
- **中英文界面（v3.1）**：菜单“语言 / Language”或“常用设置 → 界面语言”切换中文 / English / 跟随系统（`desktop_language`），**即时刷新**；网页设置页右上角也能切换。日志内容和 OPC UA 节点名不翻译。
- 关闭窗口时如果服务在运行，会先确认“关闭窗口会停止 OPC UA 服务”。
- `ChromExtractOPC.exe --settings`（或 `open-settings.bat`）：打开主窗口但**不自动启动服务**，适合只改设置、做诊断；窗口里随时可点“启动服务”。
- 单实例：同一台电脑只能打开一个主窗口（避免两个服务抢 4840 端口），再次双击会提示“程序已在运行”。
- 改了标有“需重启”的设置（端口、加密方式等），保存后点“重启服务”即可生效，不用关窗口。
- **新告警桌面提醒（v3.0）**：新告警出现时任务栏按钮闪烁，并弹出 Windows 通知气泡（托盘图标只在窗口打开期间存在）；
  气泡不可用时改用 PowerShell 系统通知，再不行就在窗口里弹一个置顶小提示框。可在“常用设置”里关闭、只提醒严重告警，
  默认遵守“监控 › 告警 → 通知设置”里的静默时段。同一条告警只提醒一次，恢复后再出现会再提醒。
- **登录后自动打开窗口（v3.0）**：“常用设置”里勾选后，在当前用户的“启动”文件夹（`shell:startup`，即
  `%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup`）创建 `色谱提取 OPC UA 服务.lnk`，取消勾选即删除。
  这只是**登录 Windows 后打开可见的桌面窗口**，不是后台服务，也不是计划任务；配合“启动时最小化”使用最方便。
  安装程序也提供同名的可选任务（默认不勾选），卸载时删除。

### 两个 EXE

| 文件 | 用途 |
|---|---|
| `ChromExtractOPC.exe` | **桌面软件（窗口版）**：双击打开主窗口，没有黑色控制台窗口 |
| `ChromExtractOPC-cli.exe` | **命令行版**：给脚本/安装程序/技术人员用（`--selftest`、`--extract`、`--list`、`--diagnose`、`--admin` 安全管理菜单等），有控制台输出和返回码；不带参数运行时同样打开主窗口 |

窗口版也能带工具参数运行（例如 `ChromExtractOPC-cli.exe --selftest`），结果会在对话框里显示；需要输入密码的
`--admin / --harden / --add-user / --hash-password` 和需要 Ctrl+C 结束的 `--modbus-slave`、连续轮询请用命令行版。

## 快速上手

### 方式一：在 GitHub 上打包（推荐，不用装 Python）

1. 打开本仓库的 **Actions** 页，选择 **Build EXE**，点 **Run workflow**。
2. 等跑完，在这次运行的页面底部下载产物 **ChromExtractOPC-Windows**，
   里面有 `ChromExtractOPC.exe`、`ChromExtractOPC-cli.exe`、`config.json`、安装/卸载脚本和使用说明。
3. 把整个文件夹拷到现场电脑，双击 `ChromExtractOPC.exe` 即可打开主窗口。

推一个 `v*` 标签（例如 `v3.0`）也会自动触发打包。

### 方式二：在本机打包

在一台装了 Python 3.10+ 的电脑上，双击 `build_exe.bat`：先跑全部测试，再打包两个 EXE，最后用命令行版做 `--selftest` 自检，产物在 `dist\` 文件夹。

## 安装程序（推荐给现场使用）

1. 先运行 `build_exe.bat` 生成 `dist\ChromExtractOPC.exe` 和 `dist\ChromExtractOPC-cli.exe`。
2. 安装 [Inno Setup 6.3+](https://jrsoftware.org/isdl.php)（或 `winget install JRSoftware.InnoSetup`），双击 `build_installer.bat`。
3. 得到 `dist-installer\ChromExtractOPC-Setup-3.3.exe`（附 `.sha256`）。GitHub Actions 也会自动生成，产物名 **ChromExtractOPC-Setup**。

安装向导会：选数据文件夹、设置防火墙允许的地址、自检、创建开始菜单/桌面快捷方式，完成页可勾选“立即打开”。
可选任务“**登录 Windows 后自动打开程序窗口**”（默认不勾选）：在安装用户的启动文件夹 `{userstartup}` 放一个快捷方式。
**不会**注册 Windows 服务或开机自启计划任务。
- 升级：直接运行新版安装程序，会先关闭正在运行的程序窗口再替换，**保留 config.json、账号、证书和日志**；
  从 v2.8 及以前版本升级时，会自动删除旧版留下的开机自启计划任务 / Windows 服务（否则残留的后台实例会占用 4840 端口）。
- 卸载：控制面板 → 程序，或开始菜单里的"卸载"；会关闭程序、删除防火墙规则和旧版残留，并询问是否删除配置和日志（默认保留）。
- 静默安装：`ChromExtractOPC-Setup-3.3.exe /VERYSILENT /SUPPRESSMSGBOXES`（静默安装后不会自动打开窗口）。

## 代码签名（可选）

签名能让 Windows 显示发布者名称，并大幅减少 SmartScreen 拦截和杀毒软件误报。**没配置证书时一切照旧，只是生成未签名的程序。**

1. 购买代码签名证书（OV 或 EV，向 DigiCert / Sectigo / GlobalSign 等 CA 购买；EV 一般在 USB 令牌里）。
   自签名证书只能内部测试流程（`tools\make_test_cert.ps1`），消除不了警告；公司内部可通过域组策略把它下发为受信任的发布者。
2. 安装 Windows SDK 的签名工具（signtool）：`winget install Microsoft.WindowsSDK.10.0.22621`。
3. 设置环境变量（三选一），然后照常运行 `build_exe.bat` 和 `build_installer.bat`：
   - `SIGN_THUMBPRINT=证书指纹`：证书已导入 Windows 证书存储或在 USB 令牌里（EV 推荐）
   - `SIGN_PFX=证书.pfx` + `SIGN_PFX_PASSWORD=密码`
   - `SIGN_PFX_BASE64` + `SIGN_PFX_PASSWORD`：给 GitHub Actions 用，放在仓库 Settings → Secrets
4. 会签名：`ChromExtractOPC.exe`、`ChromExtractOPC-cli.exe`、安装程序 `Setup.exe`、卸载程序 `unins000.exe`。全部 SHA-256 + 时间戳（证书过期后签名依然有效），签完自动校验。

注意：`.pfx` 和密码**不要**提交到仓库（`.gitignore` 已排除 `*.pfx`）。EV 令牌一般无法用于 GitHub 托管的构建机，需在本机或自建构建机上签名。

## 部署（不用安装程序时）

1. 把 `dist` 文件夹整个拷贝到现场电脑（例如 `D:\ChromExtractOPC\`），或右键 `install.bat` 以管理员身份运行（自检 → 复制到 `C:\ChromExtractOPC` → 设数据目录 → 防火墙 → 快捷方式）。
2. 双击 `ChromExtractOPC.exe` 打开主窗口，在“数据 › 导出 CSV / 数据源”页点“选择数据目录…”，选存放 `*_V3.db` / `.mbd` 的文件夹。
3. 窗口顶部显示 `● 服务运行中：opc.tcp://0.0.0.0:4840/ChromExtract` 即成功。
4. Windows 防火墙首次弹窗时选择“允许访问”（或用 `setup-firewall.bat` 只放行指定地址）。

## 网页设置（推荐，不用手改 config.json）

页面分为 4 个标签页（地址栏 `#status` / `#alerts` / `#tools` / `#system` 可直接打开对应页）：

| 标签页 | 内容 |
|---|---|
| 运行状态 | 运行告警与静默状态、设备检测、通道告警设置（各通道状态） |
| 告警与通知 | 告警阈值、群机器人、静默时段、邮件通知、各渠道级别 |
| 诊断工具 | 驱动与软件环境检测、连接测试、稳定性测试、多目标对比 |
| 系统设置 | 数据源、OPC UA 服务、CSV 导出、高级设置、登录账号、安全体检 |

- 底部固定"保存设置"栏：改过的输入框黄框标出，栏里显示有几项未保存、在哪些标签页（标签上有黄点）；有未保存修改时关闭页面会提醒。
- 标签上的红/黄数字：运行状态 = 当前告警数，系统设置 = 安全体检风险数。



桌面主窗口是本机默认入口；需要用浏览器（例如远程查看）时，服务运行期间同时提供**设置网页**：
<http://127.0.0.1:8840/>，主窗口顶部有“打开网页设置页”按钮（服务没运行时点它也会临时开启网页）。
网页随服务停止/窗口关闭而关闭，不会在后台常驻。

- 可修改：监控目录、扫描周期、endpoint、安全模式、匿名开关、远程导出、日志等；添加/删除账号、一键加固。
- 保存前按服务启动时的同一套规则校验，不合法不会写入；写入前自动备份为 `config.json.bak`。
- 能热加载的项保存后自动生效，需要重启的项页面上标有"需重启"。
- 默认只监听 `127.0.0.1`（只有本机能打开）。若把 `web_host` 改为对外地址，需用 OPC UA 账号登录；
  此时自动启用 **HTTPS**（`web_https=auto`），密码加密传输。不需要时可设 `web_ui=false` 关闭。
- HTTPS 证书：默认自动生成设置页面专用的自签名证书 `certs\web_cert.pem`（与 OPC UA 证书分开）；
  浏览器首次会提示"不安全"，核对页面/日志里显示的 SHA-256 指纹一致后继续即可，
  或把 `web_cert.pem` 导入"受信任的根证书颁发机构"。有公司证书时填 `web_cert_file` / `web_key_file`（PEM）。

## 设备检测（网络 / 串口设备接入告警）

服务运行时按设定间隔自动检测关键设备，连不上就告警：

1. 在"连接测试"里选好类型和参数，先点"开始测试"测通；
2. 填名称、检测间隔（10 秒～1 天）、连续失败几次告警（默认 3 次，避免偶发丢包误报）、级别（警告 / 严重），点"加为设备检测"。

- 支持 Ping、TCP 端口、DNS、OPC UA、Modbus TCP、Modbus RTU、串口收发，最多 32 个。
- 告警走现有渠道：日志、网页、OPC UA `Alarms`、群机器人、邮件；遵守静默时段和渠道级别（例如设为"严重"的检测会发邮件）。一次成功自动恢复。
- "设备检测"表显示每项的状态、最近结果、最近 60 次的成功/失败条和可用率；可立即检测、编辑、停用、删除。停用或删除时告警直接移除，不发"恢复"。
- 改动立即生效，不用重启服务。OPC UA 登录密码以系统加密保存。
- 串口互斥：设备检测、单次测试、稳定性测试共用每个串口的锁，绝不同时打开同一个串口；串口被占用的那次检测不计入失败。

## 驱动与软件环境检测

设置页面"驱动与软件环境检测"或命令行 `ChromExtractOPC-cli.exe --drivercheck`。只读检查，不安装、不修改：

| 检查项 | 内容 |
|---|---|
| 串口设备与驱动 | 每个 COM 口的芯片（CH340/CH341、FTDI、CP210x、PL2303 等）、驱动厂商、版本、日期、是否签名 |
| 有问题的设备 | 设备管理器里带黄色感叹号或未装驱动的串口设备，翻译错误代码（如 28 没装驱动、10 无法启动），按芯片给出驱动下载提示；PL2303 假芯片单独提示 |
| 运行库 | asyncua、cryptography、pyserial 是否可用及版本 |
| 系统 | 操作系统版本、Windows 防火墙服务、OPC UA 端口是否在监听；检测到旧版本留下的开机自启计划任务 / Windows 服务时提示清理（会占用端口） |
| 数据目录 | 监控目录是否存在、可读，里面有几个数据文件；提示 SYSTEM 账号看不到映射盘符 |

结果按"问题 / 注意 / 正常"排序，每项附处理办法。

**启动时自动检测**（默认开启）：服务启动约 8 秒后在后台做一次环境检测（不拖慢启动），之后每 `env_check_hours` 小时（默认 6，0 = 只在启动时）复查一次。
- "问题"级别的项（如串口驱动没装、设备报错、运行库缺失）→ 警告级告警，走现有渠道；复查时问题消失自动恢复，同一问题不重复通知。
- "注意"级别只记日志（每项只记一次），不打扰人。数据目录问题已有"没有数据"告警，不重复报。
- 设置页面显示上次自动检测的时间和结果；服务运行中点"开始检测"也会同步更新告警。
- 配置：`env_check_on_start`（需重启）、`env_check_hours`（立即生效）。

## 连接测试（网络 / RS-232 / RS-485）

现场排查用，在设置页面"连接测试"里操作（也可用命令行），测试在**运行本服务的电脑**上执行：

| 测试 | 用途 |
|---|---|
| Ping | 网络是否通、延迟；对方禁 ping 时改用 TCP 端口测试 |
| TCP 端口 | 端口是否开放；区分"超时（网络/防火墙）"和"拒绝（服务没开）"；可发一段文本看回应 |
| DNS 解析 | 主机名能否解析 |
| 本机网卡 | 列出本机 IP，确认和 DCS 是否同网段 |
| OPC UA | 连接任意 OPC UA 服务器（不加密），读状态并列出 Objects；可用来自测本服务 |
| Modbus TCP | 按站号/功能码（01～04）/地址读数据，显示原始报文和解析值 |
| 串口列表 | 列出 COM 口（含 USB 转 485/232 的厂商信息） |
| 串口收发 232/485 | 按波特率/数据位/校验/停止位打开串口，发送十六进制或文本，显示收到的数据 |
| 串口回环自检 | TX/RX 短接后自检，判断是串口本身坏了还是线缆/设备的问题 |
| Modbus RTU | 通过 RS-485/232 读从站寄存器，自动去掉 485 回显，CRC/异常码给出人话解释 |

- 没有自动收发切换的 485 转换器，勾选"RTS 控制收发方向"。
- 地址从 0 开始：手册上的 40001 填 0，40010 填 9。
- 串口被组态软件或串口助手占用时会明确提示。同一时间只运行一个测试。
- 只做读操作（Modbus 只支持读功能码），不会改写现场设备。

### 长时间稳定性测试

单次测试只能看"通不通"，间歇性故障（接头松动、485 干扰、交换机丢包）要靠长时间测试才能暴露。
在"连接测试"下方选好测试类型和参数，设置**间隔**（0.2～3600 秒，Ping 最小 0.5 秒）和**时长**（10 分钟～72 小时），点"开始稳定性测试"：

- 实时显示：进度、成功/失败次数、**失败率（丢包率）**、**最长连续失败**及发生时间、延迟**最小/平均/P95/P99/最大**、**抖动**。
- 趋势图：蓝线为每段平均延迟，红柱为该段失败比例，一眼看出故障集中在什么时间。
- 错误分布：同类错误合并计数（如"CRC 校验错误 12 次""无应答 3 次"），并给出**排查建议**（屏蔽接地、终端电阻、端子松动等）。
- 结论：稳定 / 基本稳定 / 不稳定（疑似间歇断线、延迟尖峰等）。
- 明细 CSV：每次测试一行，保存在 `logs\stability\`（保留最近 20 个），页面上可下载；运行中每 20 次写盘一次。
- 关掉浏览器页面测试也会在后台继续；同一时间只运行一个；正在测试的串口不能被单次测试占用。
- 支持：Ping、TCP 端口、DNS、OPC UA、Modbus TCP、Modbus RTU、串口收发（收到数据算成功）。Ping 自动改为每次 1 个包，按次统计丢包。

### 多目标并行测试

同时测多台设备，并对比**失败是否同时发生**，用来区分"公共部分坏了"还是"单台设备的问题"：

1. 在"连接测试"里选好一个目标的参数，填名称（如 GC-1），点"加入对比列表"；重复添加，最多 16 个。列表保存在浏览器里，下次打开还在。
2. 设置间隔和时长，点"开始多目标测试"。

结果是一张对比表，包括每个目标的失败率、最长连续失败、延迟和失败时间分布条（红色 = 失败，各行时间对齐），以及总体结论：

| 结论 | 含义 |
|---|---|
| 只有某一个目标失败 | 问题在这台设备本身或它的支路（端子、通讯模块、站号、那段线） |
| 多个目标在相同时段一起失败 | 问题在共用部分：交换机/网关、485 主干或终端电阻、本机网卡/USB 转换器、公共电源或接地 |
| 多个目标零散失败、时间不重合 | 各自支路的问题，从失败率最高的查起 |

- **同一串口上的多个站**（同一条 485 总线）自动**按顺序轮询**：485 是半双工，不能同时通信；这些目标的串口参数必须一致。不同串口、网络目标真正并行。
- 结束后生成对比汇总 `logs\stability\stability_multi_时间.csv`，每个目标另有明细 CSV。
- 命令行：`ChromExtractOPC-cli.exe --stability-multi 目标.json interval=1 minutes=60`，目标文件格式见 `tools\stability_targets_example.json`。

命令行示例：
```
ChromExtractOPC-cli.exe --stability modbus_rtu port=COM3 baud=9600 unit=1 interval=1 minutes=60
ChromExtractOPC-cli.exe --stability ping 192.168.1.10 interval=1 minutes=1440
ChromExtractOPC-cli.exe --nettest ping 192.168.1.10
ChromExtractOPC-cli.exe --nettest tcp 192.168.1.10 4840
ChromExtractOPC-cli.exe --nettest serial_list
ChromExtractOPC-cli.exe --nettest modbus_rtu port=COM3 baud=9600 parity=N unit=1 addr=0 count=10
ChromExtractOPC-cli.exe --nettest modbus_tcp 192.168.1.20 502 unit=1 func=3 addr=0 count=10
```

## 异常告警

服务运行时持续检查以下情况，**出现和恢复时各记录/推送一次**，不会刷屏：

| 告警 | 级别 | 触发条件 |
|---|---|---|
| 扫描卡死 | 严重 | 超过 3 个扫描周期（至少 2 分钟）没有完成一次扫描（独立定时检查，扫描线程卡住也能发现） |
| 扫描出错 | 严重 | 连续 `alert_scan_errors` 次（默认 3）扫描出错，例如数据库被锁、网络盘断开 |
| 没有数据 | 警告 | 监控目录里一个谱图都没找到 |
| 数据源丢失 | 警告 | 之前有的通道读不到了（对应节点 `Good=False`） |
| 通道不更新 | 警告 | 某通道超过 `alert_stale_minutes` 分钟（默认 120）没有新周期，分析仪可能停机 |

告警会出现在这些地方：
- 日志 `logs\server.log`
- 网页设置页顶部的"运行告警"（每 15 秒刷新，有告警时浏览器标签显示 ⚠）
- 桌面主窗口状态栏
- OPC UA 节点 `Chromatograph/Alarms`：`ActiveCount`、`Severity`（0 正常 / 1 警告 / 2 严重）、`Text`、`LastChange`，DCS 订阅 `Severity` 即可接入报警
- 可选邮件通知（见下）
- 可选推送 `alert_webhook`：企业微信 / 钉钉 / 飞书群机器人或任意 https 地址（只允许 https），网页上可"发送测试消息"

### 按级别分配渠道

每个渠道可以单独选择发送级别（设置页面"告警设置"里的下拉框，改完立即生效）：

| 设置值 | 含义 |
|---|---|
| `all` | 严重和警告都发 |
| `critical` | 只发严重（扫描卡死、连续扫描出错） |
| `off` | 不发 |

默认：群机器人 `all`，邮件 `critical`（邮件只在服务真出问题时打扰人）。
恢复通知只发给收到过该告警的渠道，不会出现"只收到已恢复、却不知道出过什么事"。
日志、网页、窗口和 OPC UA `Alarms` 节点始终显示全部告警，不受此设置影响。

### 按通道屏蔽告警

设置页面"通道告警设置"表里列出所有通道（最后周期、多久没更新、是否在告警），每个通道可以：

- **屏蔽告警**：长期停用或检修中的流路不再报"无新周期""数据源丢失"。屏蔽时该通道已有的告警直接移除，**不发"恢复"**，避免误以为恢复正常；可填**到期时间**，到期自动恢复告警。
- **单独设置无新周期分钟数**：轮换间隔长的流路设大一些，其它通道仍用全局 `alert_stale_minutes`。
- 屏蔽只影响通道类告警；扫描卡死、扫描出错、没有数据这类整体告警不受影响。
- 屏蔽记录会写入日志和"最近的告警记录"。OPC UA 节点数据照常更新（数据源丢失时仍是 `Good=False`）。

### 静默时段（计划停机 / 检修）

在设置页面"告警设置 → 静默时段"里管理，添加后立即生效：

- **临时静默**：一键静默 2 / 8 / 24 小时（最长 72 小时），可随时"立即结束静默"。
- **一次性时段**：如 `2026-11-23 08:00 ～ 18:00 大修`，最长 31 天，过期后自动从列表清除。
- **每天重复**：如每周一至周五 `22:00 ～ 06:00`，结束早于开始表示跨午夜；可只选部分星期。

规则：
- 静默只停**推送**（群机器人和邮件）；日志、网页、桌面主窗口、OPC UA `Alarms` 节点照常显示全部告警。
  OPC UA 新增 `Alarms.NotifySilenced`，DCS 可据此显示"推送已静默"。
- 静默结束时：仍未恢复的告警补发一次"出现"；静默前已通知、静默中已恢复的补发"恢复"；
  静默中出现又恢复的不再打扰。
- 时间按本机时间（现场电脑的系统时区）。

### 邮件通知

在设置页面"告警设置 → 邮件通知"里填写，保存后点"发送测试邮件"确认：

| 邮箱 | SMTP 服务器 | 端口 / 加密 | 密码 |
|---|---|---|---|
| 腾讯企业邮 | `smtp.exmail.qq.com` | 465 / SSL | 客户端专用密码 |
| QQ 邮箱 | `smtp.qq.com` | 465 / SSL | 授权码 |
| 163 邮箱 | `smtp.163.com` | 465 / SSL | 授权码 |
| Microsoft 365 | `smtp.office365.com` | 587 / STARTTLS | 需管理员开启 SMTP AUTH |
| 公司内网中继 | 问 IT | 25 / 不加密，用户名留空 | 无 |

- 告警出现、恢复时各发一封；每小时最多 20 封，超出的合并到下一封里说明。
- SMTP 密码不能只存哈希（发信时要用），Windows 上用系统 DPAPI 加密后写进 `config.json`，**拷到别的电脑无法解密**，换电脑需要重新设置；网页上永远不显示密码。
- 只要填了用户名，就必须用 SSL 或 STARTTLS，并校验服务器证书，密码不会明文传输。
- 现场电脑若不能上外网，需要防火墙放行到邮件服务器的 465/587 端口，或使用公司内网邮件中继。

`alert_stale_minutes` 请按分析周期设置（例如周期 10 分钟设 60）；流路轮换间隔较长的仪器要设大一些，避免误报。

## 配置（config.json）

| 键 | 默认值 | 说明 |
|---|---|---|
| `endpoint` | `opc.tcp://0.0.0.0:4840/ChromExtract` | 监听地址与端口 |
| `server_name` | 色谱提取 OPC UA 服务 | 客户端看到的服务器名称 |
| `watch_dirs` | `["data"]` | 要监控的数据目录列表，目录里的 `*_V3.db` 和 `*.mbd` 都会被解析 |
| `poll_seconds` | `30` | 扫描周期（秒），最小 5 |
| `last_n` | `5` | 每个流路取最近 N 个周期参与“最新值”比较 |
| `security` | `none` | 安全模式：`none` / `sign` / `sign_encrypt`，非 none 时首次启动自动生成自签名证书到 `certs\` |
| `csv_export_dir` | `谱图导出` | CSV 导出的默认输出目录 |
| `log_file` | `logs/server.log` | 日志文件 |
| `max_points` | `20000` | 单条曲线发布到 OPC UA 的最大点数（超出自动等间隔抽点） |
| `web_ui` | `true` | 是否开启网页设置页面 |
| `web_host` | `127.0.0.1` | 设置页面监听地址（非本机地址需要登录） |
| `web_port` | `8840` | 设置页面端口 |
| `alert_stale_minutes` | `120` | 通道多少分钟无新周期就告警，0 = 不检查 |
| `alert_scan_errors` | `3` | 连续扫描出错多少次告警，0 = 不检查 |
| `alert_webhook` | 空 | 告警推送地址（https） |
| `alert_email_to` | 空 | 告警邮件收件人，逗号隔开 |
| `smtp_host` / `smtp_port` / `smtp_security` | 空 / 465 / ssl | 邮件服务器，`ssl` / `starttls` / `none` |
| `alert_webhook_level` / `alert_email_level` | `all` / `critical` | 各渠道发送级别：`all` / `critical` / `off` |
| `alert_channel_rules` | `[]` | 按通道屏蔽 / 单独设置分钟数，请在设置页面通道表里设置 |
| `env_check_on_start` / `env_check_hours` | `true` / `6` | 启动时自动环境检测 / 复查间隔（小时，0 = 只启动时） |
| `alert_quiet` | `[]` | 静默时段，请在设置页面里添加，不建议手写 |
| `smtp_user` / `smtp_from` | 空 | 登录用户名 / 发件人（留空同用户名）；密码在设置页面里设置 |
| `web_https` | `auto` | `auto` 对外开放时自动 HTTPS / `on` 始终 / `off` 不用 |
| `web_cert_file` / `web_key_file` | 空 | 自有证书和私钥（PEM），留空自动生成 |
| `allow_test_send` | `true` | 是否允许远程调用 `SendTestData` 发送测试数据（仅写 `Station_TEST` 测试通道） |
| `test_send_min_interval_sec` | `5` | 发送测试数据的最短间隔（秒），防反复调用 |
| `transmission_stale_sec` | `7200` | 数据超过多少秒没更新视为"数据较旧"（`Diagnostics.TransmissionStatus`） |
| `desktop_notify` | `true` | （v3.0）新告警出现时桌面提醒：任务栏闪烁 + Windows 通知气泡 |
| `desktop_notify_level` | `all` | （v3.0）提醒级别：`all` 严重和警告 / `critical` 只提醒严重 |
| `desktop_notify_quiet` | `true` | （v3.0）静默时段（`alert_quiet`）内不弹桌面提醒 |
| `desktop_auto_start_service` | `true` | （v3.0）打开窗口后自动启动服务；`--settings` 打开时一律不自动启动 |
| `desktop_start_minimized` | `false` | （v3.0）打开窗口时最小化到任务栏 |

| `desktop_language` | `auto` | （v3.1）界面语言：`auto`（按 Windows 系统界面语言）/ `zh` / `en` |
| `backup_keep` | `10` | （v3.1）还原前自动备份 `backups\自动备份_*.zip` 保留个数 |
| `history_enabled` / `history_file` | `true` / `history/history.db` | （v3.1）历史数据库（周期曲线 + 运行事件），需重启 |
| `history_retention_days` / `history_max_mb` | `90` / `1024` | （v3.1）保留天数 / 曲线容量上限（MB），超出从最旧的删起，需重启 |
| `peak_min_height` / `peak_min_width` / `peak_noise_factor` / `peak_smooth` | `0` / `0` / `5` / `5` | （v3.1）峰识别：最小峰高（0 = 只按噪声阈值）、最小半峰宽（秒）、阈值 = 噪声 × 倍数、平滑点数 |
| `peak_start` / `peak_end` / `peak_series` | `0` / `0` / `value` | （v3.1）积分起止（秒，终点 0 = 到最后）、用哪列找峰（`value` / `uv` / `raw`） |
| `peaks_publish` / `peaks_publish_max` | `false` / `50` | （v3.1）在每个通道下发布 `Peaks` 节点、最多几个峰（发布开关需重启） |
| `modbus_server_enabled` / `modbus_server_host` / `modbus_server_port` | `false` / `127.0.0.1` / `502` | （v3.1）Modbus TCP 只读转发，需重启；改成对外地址时窗口会安全提示 |
| `modbus_server_allow` / `modbus_server_unit` / `modbus_server_order` | `[]` / `0` / `ABCD` | （v3.1）来源白名单（IP / CIDR）、站号（0 = 任意）、32 位字节序 |
| `modbus_server_map` | `[]` | （v3.1）寄存器映射表，在窗口“Modbus 转发”页编辑（保存后下一轮扫描生效） |
| `desktop_report_auto` / `desktop_report_shifts` / `desktop_report_dir` | `off` / 白班 08:00、夜班 20:00 / `运行报表` | （v3.1）报表自动生成 `off` / `daily` / `shift`、班次、输出目录 |
| `desktop_auth` / `desktop_idle_lock_minutes` | `true` / `15` | （v3.1）桌面窗口需要登录、空闲自动锁定分钟数（0 = 不锁定） |
| `user_roles` | `{}` | （v3.1）`{"用户名": "operator/engineer/admin"}`，在“系统 › 权限与审计 → 账号与角色”里设置 |
| `desktop_theme` | `auto` | （v3.3）界面主题：`light` 浅色 / `dark` 深色 / `auto` 跟随 Windows 应用模式。在“视图 → 主题”或常用设置里切换即可，不用手改；写错不报错，自动回退 `auto` |
| `desktop_last_page` / `desktop_geometry` | `overview` / 空 | （v3.2）窗口关闭时自动记下的上次页面（`overview` / `channels` / `preview` / `alarms` / `history` / `export` / `reports` / `clients` / `modbus` / `commdiag` / `tools` / `quick` / `security` / `audit` / `backup`）和窗口大小位置（`宽x高+X+Y`）；写错不报错，自动回退总览 / 默认 1100x720 |

`desktop_*` 只影响本机桌面窗口，保存后窗口立即使用，与服务的热加载 / 重启无关；只能写 `true` / `false`（级别只能 `all` / `critical`），写错时启动会提示哪一项不对。

## OPC UA 地址空间

根节点：`Objects → Chromatograph`（命名空间 URI：`urn:chromextract:opcua`）

```
Chromatograph
├─ ServerVersion                 String   服务版本
├─ WatchDirs                     String   监控目录
├─ Heartbeat / LastScanTime      Int64/String  心跳（每轮扫描 +1）/ 最近扫描时间
├─ Diagnostics/                  只读诊断：TestSignal、TestCounter、ChannelCount、
│                                GoodChannelCount、TotalPoints、LastDataChangeTime、
│                                DataAgeSeconds、TransmissionStatus、ServerStartTime、
│                                UptimeSeconds、DiagnosisLevel、DiagnosisSummary、LastDiagnosisTime
├─ ExportCSV()                   方法     远程触发 CSV 导出，返回输出文件夹路径
├─ Alarms                      ActiveCount / Severity / Text / LastChange / NotifySilenced（异常告警）
├─ SendTestData()                方法     发送合成测试谱图到 Station_TEST，返回 [说明, 点数]
├─ EchoTest(text)                方法     原样回显，返回 [回显, 服务端时间, 计数]（证明双向传输）
└─ Station_<仪器序列号>
   ├─ Info
   │  ├─ SerialNumber            String   仪器序列号
   │  └─ SourceFile              String   数据来源文件名
   └─ App<应用号>_Stream<流路号>_Det<检测器号>
      ├─ LatestCycle             周期元数据（时间、编号、点数、采样间隔等）
      ├─ Trace                   时间 / 原始计数 / 微伏 / 显示值 四条数组
      ├─ Status                  Revision（每次刷新 +1）、LastUpdate、Good
      └─ Peaks（v3.1，peaks_publish=true 时）  Count、RetentionTimes、Heights、Areas、AreaPercents、Widths（Double 数组）
```

接入建议：订阅 `LatestCycle.CycleTime`（或 `Status.Revision`）判断新周期，
新周期到来时批量读取 `Trace.ValueArray`（时间对应用 `Trace.TimeArray`）。

## 命令行工具（原有 CSV 提取功能完整保留，窗口“数据 › 导出 CSV / 数据源”页也能做）

```
ChromExtractOPC-cli.exe --extract 数据文件夹 -o 输出文件夹 --last 20
ChromExtractOPC-cli.exe --list 数据文件夹          :: 查看里面有什么
ChromExtractOPC-cli.exe --selftest                 :: 自检（临时目录起真实服务并读取，不影响现有配置）
ChromExtractOPC-cli.exe --check-transmission       :: 数据传输检测（连接/读/订阅/Echo 逐步验证，需窗口里服务在运行）
ChromExtractOPC-cli.exe --check-transmission --send-test-data   :: 检测时顺带发送测试数据
ChromExtractOPC-cli.exe --diagnose                 :: 智能诊断（五层证据 + 处理清单，异常返回非 0）
ChromExtractOPC.exe                                :: 打开桌面主窗口（服务随窗口启动）
ChromExtractOPC.exe --settings                     :: 打开主窗口但不自动启动服务
ChromExtractOPC-cli.exe --backup D:\备份\cfg.zip --encrypt     :: （v3.1）导出配置备份（--encrypt 提示输入密码；--with-logs 含日志）
ChromExtractOPC-cli.exe --restore D:\备份\cfg.zip              :: （v3.1）校验并预览后还原（--yes 不再询问）
```

- 备份 / 还原的密码也可以用环境变量 `CHROMEXTRACT_BACKUP_PASSWORD` 传入（脚本用）。`--restore` 需要在命令行版里运行；还原后请在窗口里点“重启服务”。

- **数据传输检测**证明数据真的在传（不止端口通）：建会话、读版本、订阅
  `Diagnostics/TestSignal`+`Heartbeat`、读真实曲线并核对点数、`EchoTest` 往返；
  GUI 里有「数据传输检测」「发送测试数据」按钮；验收客户端
  `python tools\opcua_test_client.py <endpoint> --transmission` 同逻辑。
- **智能诊断**（纯规则、离线可用）：一键收齐配置—服务—数据—传输—日志五层证据，
  逐项给通过/注意/失败与具体处理步骤，结论分正常/注意/异常；GUI 里有「智能诊断」
  按钮，`Diagnostics/DiagnosisLevel` 等节点是服务端轻量摘要（完整诊断跑 `--diagnose`）。

- `--extract` 导出结果：`index.csv`（总清单）+ `csv\`（每条谱图一个 CSV：
  时间、原始计数、微伏、显示值）。
- 服务运行中也可**远程触发**导出：调用 `Chromatograph → ExportCSV` 方法即可。
- 读取数据库使用**副本**，不影响 DataBrowser 正常运行。

## 目录结构

| 文件 | 作用 |
|---|---|
| `server_app.py` | 主程序：OPC UA 服务 + 数据监控 + CSV 导出 + 命令行工具 + 程序入口 |
| `desktop_ui.py` | 桌面主窗口（tkinter）：顶部工具栏、左侧分组导航 + 右侧内容区（v3.2）、各页面的界面（服务启停、数据目录/导出、通道数据、谱图预览、客户端连接、常用设置、告警、诊断、设置……） |
| `commscan.py` | （v3.0）通讯诊断：IP 范围 / 端口扫描、ARP 与反向解析、串口列表、波特率探测、Modbus RTU 站号扫描（基于 nettest，可注入假实现测试） |
| `desktop_features.py` | （v3.0）桌面新功能的逻辑层，不依赖 tkinter：谱图坐标/抽点、快照来源、通道表、常用配置校验与保存、会话列表、告警提醒判定与 Windows 通知、登录后自动打开窗口的快捷方式 |
| `i18n.py` | （v3.1）中英文界面：翻译字典（以中文原文为键，缺失回退中文）、`tr()` / `tr_msg()`、跟随系统语言、窗口即时切换用的文字替换 |
| `backup_tools.py` | （v3.1）配置备份与还原：manifest + SHA-256、PBKDF2 + AES-256-GCM 加密、路径穿越 / 大小防护、预览、自动备份、校验失败回滚、跨机清空 DPAPI 密码 |
| `history.py` | （v3.1）历史数据与运行事件（SQLite）：周期曲线压缩存储、清理、查询、叠加对比坐标、CSV 导出 |
| `peaks.py` | （v3.1）峰识别（纯 Python）：基线、平滑、噪声估计、找峰、积分、半峰宽、峰表 CSV、OPC UA 数组 |
| `modbus_server.py` | （v3.1）Modbus TCP 只读从站：帧解析、寄存器映射与编码、白名单、映射表 CSV |
| `reports.py` | （v3.1）运行报表：日 / 班统计、标准库生成 .xlsx、.html、.csv、自动生成判定 |
| `audit.py` | （v3.1）角色权限、登录会话与空闲锁定、带哈希链的审计日志 |
| `ui_layout.py` | （v3.2）主窗口导航结构，不依赖 tkinter：分组、页面标识、所需角色、页面由哪些区域组成、v3.1 标签页 → 新位置对照、懒加载状态机、记住页面 / 窗口大小、总览卡片与状态栏数值 |
| `theme.py` | （v3.3）界面主题，不依赖 tkinter：浅色 / 深色调色板、字体与间距、DPI 缩放、跟随系统（注册表 AppsUseLightTheme）、WCAG 对比度、ttk 样式表（以 clam 为底）、经典控件按角色着色 |
| `instance_lock.py` | 单实例（同一台电脑只开一个主窗口） |
| `chrom_core.py` | 谱图解析核心库（BinTrc 解码、数据库/mbd 读取、CSV 输出） |
| `config.json` | 配置文件（端口、监控目录、扫描周期、安全模式等） |
| `build_exe.bat` | 一键打包为 EXE（在有 Python 的电脑上运行一次即可） |
| `start-gui.bat` | 打开桌面主窗口（优先用打包好的 EXE，其次用 pythonw 运行源码，不弹黑窗口） |
| `open-settings.bat` | 打开主窗口但不自动启动服务 |
| `install.bat` / `uninstall.bat` | 不用安装程序时的一键安装 / 卸载（含旧版后台残留清理） |
| `tests\server_runner.py` | 仅供自动测试：无界面启动一个服务子进程，不打包、不发布 |
| `requirements.txt` | 依赖清单 |
| `tools\make_demo_db.py` | 生成演示数据库，用于验收测试 |
| `tools\opcua_test_client.py` | OPC UA 验收测试客户端 |
| `.github\workflows\build-exe.yml` | GitHub Actions 打包工作流（在 GitHub 上打 EXE） |

## 验收

- 用任意 OPC UA 客户端连接 `opc.tcp://<本机IP>:4840/ChromExtract`，浏览
  `Objects → Chromatograph` 即可看到数据；或用本项目自带的测试客户端：
  ```
  python tools\opcua_test_client.py opc.tcp://127.0.0.1:4840/ChromExtract/
  ```
- 生成测试数据：`python tools\make_demo_db.py data\demo_V3.db`。

## 常见问题

| 现象 | 处理 |
|---|---|
| 客户端连不上 | 检查防火墙是否放行 4840；`netstat -ano \| findstr 4840` 确认在监听 |
| 端口被占用 | 改 `config.json` 的 `endpoint` 端口（如 4841），客户端同步修改 |
| 看不到数据 | 确认 `watch_dirs` 路径正确且包含 `*_V3.db` 或 `*.mbd`；查看 `logs\server.log` |
| 改了 config 不生效 | 能热加载的项下一轮扫描生效；标“需重启”的项在主窗口点“重启服务” |
| 窗口里服务启动失败、提示端口被占用 | 多半是旧版本（v2.8 及以前）的后台服务/计划任务还在运行：右键 `uninstall.bat` 以管理员身份运行清理，或在“通讯 › 驱动 / 连接测试 → 驱动与环境”里查看“旧版后台运行残留” |
| 关掉窗口后 DCS 读不到数据 | 正常：v2.9 起服务随窗口运行，关闭窗口即停止。需要持续提供数据时保持窗口打开（可最小化）；可在“常用设置”勾选“登录后自动打开窗口”+“启动时最小化” |
| 没有看到告警通知气泡 | 检查 Windows“设置 → 系统 → 通知”是否允许通知、是否开着“专注助手 / 勿扰”；“常用设置 → 发送一条测试提醒”可测试；任务栏闪烁和窗口内提示框不受通知设置影响 |
| 通讯诊断 IP 扫描找不到某台设备 | 对方可能禁 ping：勾选它会开放的端口（如 502）一起扫；MAC 只能取到与本机同一网段的设备（跨路由器的显示空） |
| 波特率探测 / 站号扫描提示“正被其它测试使用” | 该串口正被设备检测或稳定性测试占用，先在“监控 › 告警 → 设备检测”停用对应检测项，或等它结束 |
| “客户端连接”页显示“无法获取” | asyncua 版本差异导致取不到内部会话信息，不影响服务本身；可用 `netstat -ano \| findstr 4840` 查看连接 |
| 谱图预览没有曲线 | 服务没运行且没设置数据目录，或数据目录里没有谱图；先在“数据 › 导出 CSV / 数据源”页选择数据目录或启动服务 |
| 窗口里按钮点了提示“需要工程师 / 管理员权限” | v3.1 起窗口默认需要登录：点顶部“登录”；还没有管理员时点“创建管理员…”。忘记管理员密码：用命令行版 `--add-user 用户名` 重设密码（需能改 config.json 的人） |
| 还原备份提示“密码错误，或备份包已被改动” | 输入导出时设置的备份密码；若确认密码正确，说明备份文件损坏或被改过，换一个备份 |
| 还原后邮件发不出去 | 备份来自另一台电脑时 SMTP 密码（Windows DPAPI 本机加密）无法解密，还原时已清空，在“监控 › 告警 → 通知设置”里重新填写 |
| Modbus 转发启动失败 | 502 端口被别的程序占用（例如 Modbus Slave 模拟器或其它网关软件），看运行日志；可改端口 |
| 历史对比提示“还没有历史数据” | 服务运行并扫描到新周期后才开始记录（`history_enabled=true`） |
| 英文界面里个别诊断细节仍是中文 | 正常：只翻译界面文字；后台返回的个别错误详情、日志内容和 OPC UA 节点名保持不变 |
| 加密模式客户端报证书错误 | 把 `certs\server_cert.der` 导入客户端受信任列表，或先用 `none` 模式排通 |

## 版本

- **v3.3（界面换成现代主题风格；功能不变，仍然没有任何后台运行，也没有新增依赖）**：
  - 新模块 `theme.py`：浅色 / 深色两套调色板（主色、背景、卡片、边框、文字主 / 次、成功 / 警告 / 严重 / 信息色）、
    字体（Windows 优先 Microsoft YaHei UI / Segoe UI，依次回退）、间距常量；“跟随系统”读注册表 `AppsUseLightTheme`，失败按浅色；
  - 基于 `ttk.Style`（以 `clam` 为底）自定义全部样式：导航、工具栏、卡片、表格（斑马纹、告警行浅红底）、三种按钮、输入框、
    子标签、进度条、滚动条、状态栏、日志面板（等宽、级别着色）；谱图 / 历史对比 / 峰标注 / 稳定性图的配色跟随主题；
  - 菜单“视图 → 主题”和“常用设置 → 界面语言与主题”即时切换，新配置键 `desktop_theme`（`light` / `dark` / `auto`，宽松校验，无效回退 `auto`）；
  - 高 DPI：Windows 下 `SetProcessDpiAwareness` + `tk scaling`，字体、行高、窗口默认 / 最小尺寸随缩放；
  - 900×600、英文界面下：总览卡片自动排成 3 / 2 列并换行，工具栏放不下时“当前用户”只显示用户名 / 角色，不截断；
  - 两个 EXE 的 hidden-import 都加入 `theme`，新增 `tests/test_theme.py`（调色板完整性、对比度、跟随系统、配置回退、样式名、着色、DPI）。
- **v3.2（主窗口界面整理；功能不变，仍然没有任何后台运行）**：
  - 14 个平铺标签页改为“**左侧分组导航（监控 / 数据 / 通讯 / 系统，可折叠）+ 右侧内容区**”，一级入口 4 组、每组 3～4 项；
    零散页面合并（“系统设置”的各区域分到“导出 CSV / 数据源”“常用设置”“安全与账号”，“备份与审计”拆成“权限与审计”“备份与还原”，
    “运行状态 + 告警与通知”合成“告警”），内容多的页面用子标签；运行日志改为底部可折叠面板；
  - 新增“**总览**”仪表盘（7 张卡片，点击跳转）；顶部工具栏（指示灯 + 启停、当前用户与角色、锁定、语言、网页设置）；底部状态栏
    （服务状态、端口、连接数、告警数、最后扫描时间）；
  - 页面按需懒加载、定时刷新只刷新可见页面；记住上次页面和窗口大小（新配置键 `desktop_last_page` / `desktop_geometry`）；
    默认 1100×720、最小 900×600，导航宽度按最长文字自适应；
  - 无权限的导航项**带锁灰显**（不隐藏），点击说明所需角色并可直接登录；注销 / 锁定后若当前页面无权限，自动回到总览；
  - 导航结构放在不依赖 tkinter 的 `ui_layout.py`（两个 EXE 的 hidden-import 都已加入），新增 `tests/test_ui_layout.py`。
- **v3.1（备份还原、中英文界面、历史对比、峰表、Modbus 转发、运行报表、权限与审计；仍然没有任何后台运行）**：
  - 配置备份与还原（`backup_tools.py`，窗口“备份与审计”页 + `--backup` / `--restore`）；
  - 中英文界面（`i18n.py`），窗口即时切换，网页设置页也可切换；
  - 历史数据（`history.py`，SQLite）与“历史对比”页；峰识别与峰表（`peaks.py`），可选发布 OPC UA `Peaks` 节点；
  - Modbus TCP 只读转发（`modbus_server.py`，纯标准库）；运行报表（`reports.py`，标准库生成 xlsx）；
  - 桌面登录、角色权限、空闲锁定与带哈希链的操作审计（`audit.py`），网页设置页的修改也记审计；
  - 两个 EXE 的 hidden-import 加入 7 个新模块；没有新增第三方依赖。
- **v3.0（桌面窗口功能增强，仍然没有任何后台运行）**：
  - 新增“通道数据”页（每 5 秒刷新，双击跳到谱图）、“谱图预览”页（Canvas 画曲线，原始值 / 微伏 / 值，随窗口缩放）、
    “客户端连接”页（会话地址 / 名称 / 用户 / 连接时间、连接数 / 上限）、“常用设置”页（端口、扫描周期、告警阈值、导出目录、
    网页等；保存校验与“自动生效 / 需重启”提示、保存并重启服务）。
  - 新告警桌面提醒：任务栏闪烁（FlashWindowEx）+ 托盘气泡（Shell_NotifyIcon）→ PowerShell 通知 → 窗口内置顶提示框，
    可关闭、可只提醒严重、遵守静默时段。
  - 登录后自动打开窗口（当前用户启动文件夹快捷方式，不是服务 / 计划任务）、打开窗口后自动启动服务、启动时最小化；
    安装程序新增可选任务“登录 Windows 后自动打开程序窗口”，卸载时删除该快捷方式（`卸载.bat` 也会删除）。
  - 新配置键 `desktop_notify` / `desktop_notify_level` / `desktop_notify_quiet` / `desktop_auto_start_service` /
    `desktop_start_minimized`（DEFAULT_CONFIG、网页可编辑项、启动校验都已加入）。
  - 新增“通讯诊断”页（`commscan.py`）：IP 扫描（Ping / 主机名 / MAC / 工业端口）、端口扫描、串口列表（VID/PID 芯片）、
    RS232/485/422 接线提示、波特率自动探测、Modbus RTU 站号扫描、环回、原始收发；进度条 + 停止 + CSV 导出；与设备检测共用串口锁。
  - 新模块 `desktop_features.py`、`commscan.py`（逻辑与 tkinter 解耦）+ `tests/test_desktop_features.py`、`tests/test_commscan.py`；
    两个 EXE 的打包都加了 `--hidden-import desktop_features --hidden-import commscan`。
- **v2.9（桌面软件化，取消后台运行）**：
  - 默认双击即打开桌面主窗口（窗口版 EXE 无黑色控制台），服务在窗口内启动/停止/重启，关闭窗口即停止服务（先确认）；新增“数据与导出”页（选择数据目录、查看数据源、导出 CSV）、顶部“自检 / 打开网页设置页 / 打开日志文件夹”、日志窗“清空显示 / 打开日志文件”。
  - **删除**：`--background`、`--status`、`--stop`、`--service`、`--install-service`、`--uninstall-service`、`--start-service`、`--stop-service`、`--service-status` 参数（旧参数会提示并返回 2）；`bgrun.py`、`winservice.py`、`install_autostart.ps1`、`后台启动.bat`、`停止后台服务.bat`、`安装为Windows服务.bat`、`卸载Windows服务.bat`、`安装开机自启.bat`、`启动服务.bat`；安装程序里的“开机自动在后台运行 / 注册 Windows 服务 / 计划任务”选项；`tests/test_background.py`、`tests/test_winservice.py`。
  - 单实例改由 `instance_lock.py` 提供；驱动检测的“开机自启任务”改为“旧版后台运行残留”提示；安装程序和 `安装.bat`/`卸载.bat` 会清理旧版的计划任务和 Windows 服务（只删除，不创建）。
  - 打包改为两个 EXE：`ChromExtractOPC.exe`（`--windowed`）+ `ChromExtractOPC-cli.exe`（`--console`，自检/脚本用）；CI 静默安装测试改为验证“没有任何计划任务、服务和常驻进程”。
  - 新增 `tests/test_desktop_app.py`（服务控制器启停/重启/端口占用、数据目录与导出、单实例、旧参数拒绝、残留检测）；`test_security` / `test_transmission` 改用 `tests/server_runner.py` 启动服务子进程。
- v2.0：OPC UA 服务版（监控 + 发布 + 远程导出 + GUI 监控窗口）。
- v2.0.1（修复）：
  - 修复 `security` 设为 `sign` / `sign_encrypt` 时服务启动即崩溃的问题（安全策略名称错误、证书/私钥未 await 加载）。
  - 证书里的应用 URI 与服务端对齐，旧版本生成的证书会自动重新生成；去掉 `utcnow` 弃用警告。
  - 修复 GUI 窗口关闭时服务停止信号不安全的问题（Python 3.8/3.9 会报错）；节点刷新加锁，避免并发重复建节点。
  - 修复 `启动服务.bat` 换行符为 LF 导致 Windows 下跳转失效的问题（改为 CRLF）。
  - 补回缺失的 `.github/workflows/build-exe.yml`；`tools/opcua_test_client.py` 的加密连接写法已更正。
- v2.1（安全加固与优化，详见 `安全检查报告.md`）：
  - **修复严重漏洞**：asyncua 默认登录管理器会让"用户名 admin + 任意密码"获得管理员权限、可改写数据；已替换为只读登录管理器。
  - 新增：账号登录（密码哈希）、错误登录锁定、客户端证书白名单、加密模式只开加密端点、连接数上限、`--check-security` 安全体检、`--hash-password`、防火墙脚本。
  - 输入防护：谱图点数/大小上限、先抽点再展开、MBD 头严格校验、数据库只读且禁止写入类 SQL、文本清洗、CSV 公式注入防护。
  - 可靠性：数据库未变化时不再重复拷贝；数据源丢失时节点 `Good=False`；新增 `Heartbeat`/`LastScanTime`；日志轮转；端口占用提示；相对路径按程序目录解析。
  - 新增 `tests/test_security.py`（49 条）；打包流程加入测试门禁和 SHA256 校验；依赖版本收紧并提供 `requirements-lock.txt`；Python 要求提高到 3.10。
- v2.2（易用性与可运维性升级）：
  - 新增 `安全管理.bat`（交互菜单）以及命令行 `--admin / --harden / --add-user / --remove-user / --list-users`：不用手改 JSON 就能开启加密、管理账号；密码强度检查，拦截弱口令；用户名只允许安全字符。
  - 配置**热加载**：账号、匿名开关、导出限制、监控目录、扫描间隔改完自动生效，无需重启；写坏或不合法的配置会被忽略并记录日志，不影响运行中的服务；需要重启的项会明确提示。
  - 配置文件写入改为"备份 → 临时文件 → 原子替换"，不会因断电或出错留下写了一半的文件；只修改被要求修改的项。
  - 窗口模式新增"安全设置…"面板和安全体检摘要。
  - 新增登录成功的审计日志；新增 `安装开机自启.bat`（未在 Windows 上实测）。
  - 密码相关函数拆到 `config_tools.py`；测试扩充到 76 条。
- v2.3（修复"打包后装不上、用不了"）：
  - **修复**：`build_exe.bat` 之前只复制 3 个文件到 `dist`，缺了安装开机自启、防火墙、安全管理脚本，导致打出来的文件夹没法安装；现在补全，并有测试防止再漏。
  - **修复**：开机自启改用 PowerShell 注册（`install_autostart.ps1`）。旧的 `schtasks` 方式默认会在运行满 72 小时后强制结束服务，且崩溃后不重启；新任务不限时、崩溃 1 分钟后自动重启。
  - **修复**：双击 EXE 出错（端口占用、配置错）时窗口不再一闪而过，会停住显示原因；未预期的崩溃写入 `logs/crash.log`。
  - **修复**：`设置防火墙.bat` 传多个地址（逗号分隔）时第二个地址被当成端口的问题；`build_exe.bat` 能识别并跳过 Microsoft Store 的假 python.exe；横幅版本号不再写死。
  - 新增 `--selftest`：在临时目录造演示数据、启动真实服务、用客户端读取，一条命令判断 EXE 本身有没有问题。`build_exe.bat` 和 CI 打包后都会自动跑，不通过就报失败。
  - 新增 `安装.bat` / `卸载.bat` 一键安装卸载；`--set-watch-dir` 不用手改 JSON 设置数据目录；启动时检查监控目录并给出明确提示；`启动图形界面.bat`（自动隐藏黑窗口）；`--version`。
  - 测试扩充到 89 条。
- v2.4（网页设置 + HTTPS）：
  - 新增浏览器设置页面（`web_settings.py`），可修改全部常用配置、管理账号、一键加固，不用再手改 JSON；`打开设置页面.bat`、`--settings`。
  - 设置页面支持 HTTPS：对外开放时自动启用，自签名证书自动生成并在地址变化时更新，也可用自有证书；安全体检会提示对外明文访问的风险。
  - 新增 Inno Setup 安装程序（`installer\ChromExtractOPC.iss`、`build_installer.bat`）：向导式安装、开始菜单/桌面快捷方式、升级保留配置、卸载清理计划任务和防火墙；CI 自动生成并做静默安装/卸载测试。
  - 新增程序图标 `assets\app.ico`（16～256 多尺寸）：EXE、安装程序、开始菜单/桌面快捷方式、监控窗口、设置网页标签页都使用它。
  - 新增可选代码签名（`sign.ps1`）：EXE、安装程序、卸载程序均可签名并加时间戳；支持证书存储/USB 令牌、.pfx 文件、GitHub 机密三种方式；未配置证书时自动跳过。
  - 新增异常告警（`alerts.py`）：扫描卡死、扫描出错、无数据、数据源丢失、通道长时间不更新；日志、网页、窗口、OPC UA `Alarms` 节点、企业微信/钉钉/飞书推送和邮件通知（SMTP 密码 DPAPI 加密保存、发送限流），各渠道可按级别分别设置（全部 / 只发严重 / 不发）；支持静默时段（临时、一次性、每天重复），结束后补发未恢复的告警；可按通道屏蔽告警或单独设置无新周期分钟数（可设到期时间）。
  - 新增连接测试（`nettest.py`）：Ping、TCP 端口、DNS、本机网卡、OPC UA、Modbus TCP；串口列表、RS-232/485 收发、回环自检、Modbus RTU；网页和命令行 `--nettest` 均可使用。新增依赖 pyserial；长时间稳定性测试（`stability.py`）：成功率/丢包率、延迟百分位、抖动、最长连续失败、错误分布与排查建议、趋势图和 CSV 明细，网页和命令行 `--stability`；多目标并行测试（最多 16 个，同一 485 总线自动轮询，失败时间关联分析判断公共故障还是单台故障，对比汇总 CSV，`--stability-multi`）。
  - 新增设备检测（`probes.py`）：定时检测 Ping / 端口 / OPC UA / Modbus / 串口设备，连续失败达到次数走告警，自动恢复，可用率统计；串口全局互斥锁。
  - 新增驱动与软件环境检测（`drivercheck.py`、`--drivercheck`）：串口驱动和芯片识别、异常设备与错误代码、运行库、防火墙、自启任务、端口、数据目录；服务启动时自动检测并定期复查（`envwatch.py`），问题项接入告警。
  - （v2.9 已移除）后台静默运行（`bgrun.py`）：`--background` 无窗口运行、日志只写文件；单实例互斥；`--status` / `--stop` 正常停止；开机自启任务改为后台模式、低优先级；新增 `后台启动.bat`、`停止后台服务.bat`。
  - （v2.9 已移除）注册为真正的 Windows 服务（`winservice.py`，纯 ctypes，无新依赖）：services.msc 可启停、延迟自动启动、崩溃自动重启、关机时正常停止；安装程序和 `安装.bat` 可选服务或计划任务；CI 增加服务注册、启停、卸载测试。
  - 打包：本地 `build_exe.bat` 和 GitHub Actions 都会先跑测试再打包，打包后自检（OPC UA + HTTPS 设置页面），生成 `ChromExtractOPC.exe.sha256` 校验文件。
- v2.5（在 v2.4 网页版基础上合并数据传输检测与发送 + 智能诊断）：
  - 新增只读 `Diagnostics` 诊断节点（测试信号/计数、通道计数、数据年龄、传输状态、运行时长、诊断摘要），每轮扫描更新；无新谱图时订阅 `TestSignal` 也能证明传输活着。
  - 新增方法 `SendTestData`（合成谱图只写 `Station_TEST` 测试通道，受 `allow_test_send` 开关与限流控制，不改真实数据、不开写权限）与 `EchoTest`（双向回显）。
  - 新增 `--check-transmission [--send-test-data] [--check-seconds N]` 客户端检测与 GUI「数据传输检测 / 发送测试数据」按钮；`tools/opcua_test_client.py --transmission` 同逻辑。
  - 新增智能诊断 `--diagnose` 与 GUI「智能诊断」按钮：纯规则五层诊断（配置/目录/存活/通道/新鲜度/传输/日志），逐项给证据数字与可执行处理步骤；`Diagnostics` 新增 `DiagnosisLevel/DiagnosisSummary/LastDiagnosisTime` 轻量摘要。
  - 新增配置 `allow_test_send`、`test_send_min_interval_sec`、`transmission_stale_sec`（均支持热加载）。
  - 新增 RS-485 数据配型自诊断（`nettest.diagnose_rtu485`）：自动试波特率/校验/停止位/站号，只读 Modbus RTU 寄存器（功能码 03/04，绝不写），把 int16/uint16/int32/uint32/float32/float64 × 字节序 ABCD/CDAB/BADC/DCBA 全部解码打分，连读两次看稳定性，输出推荐配型与可粘贴配置片段。入口：`--diagnose-485 COM3 [--slave N] [--scan-slaves] [--register 地址] [--count 个数] [--function 3|4] [--baud 波特率] [--timeout-ms 毫秒]`、`--list-serial`、GUI「485配型诊断」按钮。无设备时明确报未找到并给排查步骤。
  - 测试扩充到 230 条（线上 197 + 传输/诊断 23 + 485 配型 10）。
