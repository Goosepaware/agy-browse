# Antigravity Browse (`agy-browse`)

独立定制的 Antigravity 专属真实浏览器控制套件（基于 `anomalyco/browse` 架构重构与完全隔离），由三部分组成：

1. **Rust Relay & MCP Server & CLI** (`rust/` -> `bin/agy-browse.exe`)
2. **Chromium 扩展** (`src/`, `public/` -> `dist/`)
3. **Antigravity 插件包** (`plugin/` -> `~/.gemini/config/plugins/agy-browse/`)

---

## 与 OpenCode `browse` 的完全隔离设计

本版本在端口、目录、环境变量、协议上下文、Chrome 扩展 ID 与标签页分组上均做了彻底隔离，可与 `opencode/browse` 在同一台电脑、同一个 Chrome 中和平共存、互不干扰：

| 项目 | OpenCode `browse` | Antigravity `agy-browse` |
| --- | --- | --- |
| 可执行文件 | `browse.exe` | `agy-browse.exe` |
| 默认端口 / 回退端口 | `19988` / `19990–19997` | `19888` / `19890–19897` |
| 配置与数据目录 | `~/.{config,local/share,local/state,cache}/browse` | `~/.{config,local/share,local/state,cache}/agy-browse` |
| 环境变量前缀 | `OPENCODE_BROWSER_*` | `AGY_BROWSE_*` |
| 配对协议上下文 | `opencode-browser-pairing-v3` | `agy-browse-pairing-v1` |
| Chrome 扩展 ID | `afeafocngkodbmaipcngoamamfmekgfo` | `gknoikccmidhheeehmkjcjbmeoiaaled` |
| Chrome 标签页分组 | 灰色 `Agent · ...` (`\u2063`) | 蓝色 `Antigravity · ...` (`\u2062`) |
| 默认暴露工具集 | 非 OpenCode 仅 `execute`/`status`/`tabs` | 默认 `all`（全套独立工具 + `execute`） |
| 远端自动更新 | 连接 `anoma.ly/release` | **已禁用**（本地独立构建，绝不被覆盖） |

---

## 快速上手（构建、加载扩展并配对）

### 1. 一键构建（Windows）

```powershell
git clone https://github.com/Goosepaware/agy-browse.git
cd agy-browse
npm install
.\scripts\build.ps1
```

脚本会自动编译 Chrome 扩展（输出到 `dist/`）、编译 `bin/agy-browse.exe`，并将插件同步安装到 `~/.gemini/config/plugins/agy-browse/`（自动填入当前仓库下 `bin/agy-browse.exe` 的绝对路径）。

### 2. 在 Chrome 加载扩展并配对

1. 打开 Chrome（或 Edge / Brave / Chromium），访问 `chrome://extensions/`
2. 打开右上角 **开发者模式 (Developer mode)**
3. 点击 **加载已解压的扩展程序 (Load unpacked)**，选择本项目下的 `dist/` 目录。
   加载后应看到 **Antigravity Browse**，扩展 ID 为 `gknoikccmidhheeehmkjcjbmeoiaaled`。
4. 在 PowerShell 运行配对命令：
   ```powershell
   .\bin\agy-browse.exe pair
   ```
   - 终端会打印 8 位一次性配对码（如 `XXXX-XXXX`）。
   - 在 Chrome 扩展列表中点击 **Antigravity Browse → 详情 → 扩展程序选项 (Options)**，展开 **Advanced**（或在引导页点 **Pair with a code**），输入配对码并点击 **Connect**。
5. 检查状态：
   ```powershell
   .\bin\agy-browse.exe status
   ```
   显示 `Extension: connected` 即配对成功！

---

## 本地开发与手动编译

### 编译 Chrome 扩展
```powershell
npm install
npm run build
```
编译产物输出到 `dist/`，在 `chrome://extensions/` 点击刷新按钮即可生效。

### 编译 Rust Relay / MCP / CLI
```powershell
cd rust
cargo build --release --bin agy-browse
Copy-Item target\release\agy-browse.exe ..\bin\agy-browse.exe -Force
```
或直接运行 `.\scripts\build.ps1` 自动完成停止旧 Relay、重编译、更新二进制与同步插件。

---

## 常用环境变量

可在 `plugin/mcp_config.json`（或 `~/.gemini/config/plugins/agy-browse/mcp_config.json`）的 `env` 中按需配置：

- `AGY_BROWSE_TOOLS=all|plain|execute`：切换暴露的工具模式（默认 `all`）
- `AGY_BROWSE_PORT=19888`：固定 Relay 端口
- `AGY_BROWSE_AGENT_WINDOW=separate|current`：强制在独立窗口或当前窗口打开标签页
- `AGY_BROWSE_HUMAN_INPUT=0`：关闭拟人化键鼠延迟，全速输入
- `AGY_BROWSE_FILE_ROOTS=...`：允许上传/读取的额外本地目录

## License

MIT (see [LICENSE](LICENSE))
