# 个人 TCL 适配仓库约束

- 本仓库及 `tcl-no-self-update` 分支仅用于用户个人 TCL 电视的兼容适配。
- 禁止向官方上游仓库 `qiin2333/moonlight-vplus` 创建、提交或更新 Pull Request。
- 禁止向官方上游仓库推送分支、提交、标签或 Release。
- 所有代码提交和发布操作仅允许作用于个人 Fork：`git0207/moonlight-vplus-Android_TCL_TV`。
- 除非用户以后明确修改本规则，否则不得创建任何以官方上游为目标的 Pull Request。
- 若某项操作可能影响官方上游，必须停止执行并先向用户说明。

# 本机 Release 构建

- 本机使用 `./build-release.ps1` 构建已签名的 Release APK；脚本自动读取 `signing/release-credential.xml` 中由 Windows DPAPI 加密的凭据，无需每次询问密码。
- `signing/` 已被本地 Git 排除。不得提交密钥或凭据，不得输出密码或改为明文保存。该凭据仅能由本机当前 Windows 用户解密。
