# 青简开发导航

AI 编码助手的入口地图与验证配方。仓库现状与目录职责见 [CLAUDE.md](../../CLAUDE.md)，编码、提交与发版约定见 [docs/contributing.md](../contributing.md)，两处不重复。本页不写易漂移的数字（测试数量、版本号），一切以命令输出为准。

## 常见任务 → 入口

| 任务 | 入口 |
|---|---|
| 按键处理、候选、整句、英文模式、九宫格 | `crates/qingjian-core/src/engine/`（`Engine` 是唯一门面，`Translator` / `Learner` 等 trait 也在里面） |
| 词库读取、`.qj` 数据容器 | `crates/qingjian-dictionary/`、`crates/qingjian-format/` |
| 配置（TOML）、协议、候选窗摆位 | `crates/qingjian-platform/src/`；配置项按分节在 `config/` 下（`general/`、`shortcut/`、`apps/`…），新增字段同步 `config/template.rs` 注释 |
| Windows 按键链路 | `apps/windows/tsf/`（DLL 收键）→ `crates/qingjian-platform/src/protocol/` → `apps/windows/server/src/dispatch/key/`（`input.rs` 是按键分发） |
| 按键回放测试（不装真机） | `apps/windows/server/tests/engine_loop/`，协议桩在 `tests/support`；不触碰真实 TSF |
| 设置页 | `apps/settings/src/view/pages/`；界面文案在 `apps/settings/locales/`；各平台显示 / 隐藏规则在 `apps/settings/src/support/mod.rs`（新设置项登记做了的平台，没做的标「不适用」还是「待实现」） |
| 用户文档 | `docs/user/`（中文为源，`docs/user/i18n/` 是译文）；按键改动还要同步 `docs/user/getting-started/keys.md`，设置项同步 `docs/design/settings.md` |
| 实现要点 | `docs/notes/crate-notes.md`；改了实现要同步该文件 |

## 验证配方（绿 = 退出码 0）

- **单一检查命令**：Windows 用 `pwsh scripts/check.ps1`，等于依次跑 `.githooks/pre-commit`（fmt、文件长度、全 workspace clippy）与 `.githooks/pre-push`（全 workspace 测试，`--locked`）。macOS / Linux 直接 `bash .githooks/pre-commit && bash .githooks/pre-push`。
- 仓库已配 `core.hooksPath = .githooks`：commit / push 自动跑同一套检查；`--no-verify` 只允许在自己的分支临时用。
- 快速单包（改动收口先跑相关包，合并前仍要跑 check）：
  - 设置：`cargo test -p qingjian-settings`
  - Windows 按键回放：`cargo test -p qingjian-windows-server --test engine_loop`（可加 `-- english` 只跑英文用例）
  - 配置解析：`cargo test -p qingjian-platform`
- Windows 真机部署见 `apps/windows/README.md`；mac 端到端用 `osascript` 往 TextEdit 发按键（见 CLAUDE.md）。

## 已知坑

- Windows 手动跑 `cargo test --workspace` 若报 `os error 740`：Server 的 build.rs 会嵌 uiAccess manifest，未签名测试二进制起不来；钩子里已设 `QINGJIAN_UIACCESS=0`，手动跑照设。
- 沙箱内 git 钩子可能报 `sh.exe: couldn't create signal pipe`——钩子要建进程间管道，沙箱拒；在完整权限会话跑提交。