Actions自动更新（已改为自动扫描 `Casks/luvx-*.rb`，不再读取本 README 表格，下方表格仅作历史参考）：

- 默认所有 `Casks/luvx-*.rb` 都会根据 cask 内的 `url`、`homepage`、`arch` 自动检查 GitHub 最新 Release，并用 `url` 匹配资产获取 sha256 后更新。
- 在 rb 文件内通过注释控制是否更新及特殊覆盖（不加注释默认开启）：
  - `# auto-update: enabled=false`：关闭该 cask 的自动更新（也可写 `# auto-update: false`）
  - `# auto-update: enabled=true`：开启自动更新
  - 可选覆盖参数（空格分隔）：`repo=owner/repo`、`arm=资产名模板`、`intel=资产名模板`（模板支持 `#{version}`、`#{arch}`）
- 指定只更新某些 cask：
  - 本地运行：`go run ./scripts/update_versions.go -only luvx-zap`（支持 `-only luvx-zap.rb`、多个逗号分隔 `-only luvx-zap,luvx-mdm`、位置参数 `go run ./scripts/update_versions.go luvx-zap`，或环境变量 `ONLY_CASKS=luvx-zap`）。
  - GitHub Actions：手动触发（Run workflow）时在 `cask` 输入框填 `luvx-zap`（可逗号分隔多个），留空则全量更新。指定 cask 时会跳过 `update.sh` 对其他包的同步，只提交目标 rb 的变更。
  - 显式指定更新会忽略该 cask 的 `enabled=false` 限制（仍要求版本更新且 sha256 全部匹配才写入）；任一指定目标处理失败时返回非零退出码，CI 不提交本次结果。

https://github.com/echoVic/clipnest
