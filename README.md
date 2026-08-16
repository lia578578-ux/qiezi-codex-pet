# 茄子 Codex 桌宠

一只会陪 Codex 工作、休息和等待的紫色手绘茄子，适用于支持自定义桌宠和 `spriteVersionNumber: 2` 的 Codex 桌面版。

![茄子桌宠动作预览](assets/qiezi-actions.png)

## 安装方法

### macOS

1. 点击仓库页面右侧的 **Releases**，下载最新的 `qiezi-codex-pet-v1.0.0.zip`。
2. 将 ZIP 完整解压。
3. 双击 `安装茄子桌宠.command`。
4. 完全退出 Codex（按 `Command+Q`），重新打开后在桌宠列表中选择“茄子”。

如果 macOS 第一次阻止脚本运行，请在 Finder 中按住 Control 点击脚本，再选择“打开”。

### Windows

1. 点击仓库页面右侧的 **Releases**，下载最新的 `qiezi-codex-pet-v1.0.0.zip`。
2. 将 ZIP 完整解压。
3. 右键 `安装茄子桌宠.ps1`，选择 **“使用 PowerShell 运行”**。如果系统阻止脚本执行，先在本目录打开 PowerShell 执行一次：

   ```powershell
   Set-ExecutionPolicy -Scope Process Bypass
   ```

   或直接在 PowerShell 中运行：

   ```powershell
   powershell -ExecutionPolicy Bypass -File ".\安装茄子桌宠.ps1"
   ```

4. 完全退出 Codex（退出托盘/任务栏里的全部进程）后重新打开，在桌宠列表中选择“茄子”。

脚本会把整个 `qiezi` 文件夹安装到 `%USERPROFILE%\.codex\pets\qiezi`（即 `C:\Users\<你的用户名>\.codex\pets\qiezi`），并自动完成图集分片合并、SHA256 校验，以及同名旧桌宠的备份。

## 手动安装

将整个 `qiezi` 文件夹复制到：

- macOS：`~/.codex/pets/qiezi`
- Windows：`%USERPROFILE%\.codex\pets\qiezi`（即 `C:\Users\<你的用户名>\.codex\pets\qiezi`）

然后完全退出并重新打开 Codex。

## 兼容性说明

- 桌宠图集规格为 Codex v2：8×11，单格 192×208，配置包含 `spriteVersionNumber: 2`。
- 本仓库只安装桌宠文件，不修改 Codex 应用程序。
- 拍照、神灯、锻炼、看电脑、画画等画面都在图集中；具体动作映射和播放速度由使用者安装的 Codex 版本决定。
- 如果已存在同名桌宠，一键安装脚本会先创建带时间戳的备份。

## 阿拉丁茄完整出厂设置（可选）

最新的阿拉丁出场设计为：动画用 3 秒完整播放，最后一帧继续停留，到第 8 秒结束；每次重新打开桌宠时触发。普通安装只安装桌宠图集，不会改变 Codex 的播放逻辑。

如果你使用的 Codex 桌面版恰好是 **26.803.61601（Build 6396）**，并且希望得到与作者当前版本一致的完整出场效果，可以选择对应平台的脚本：

- macOS：双击 `安装茄子完整出厂设置.command`
- Windows：右键 `安装茄子完整出厂设置.ps1` → **“使用 PowerShell 运行”**（Windows 版需以管理员身份运行；商店版 Codex 还可能需要取得 WindowsApps 目录所有权）

高级安装会先显示风险说明并等待输入 `YES`，随后安装桌宠、备份 `app.asar` 并应用严格限版本的补丁。该补丁会使 Codex 应用的代码签名校验失败，Codex 更新也可能覆盖它；脚本不会在版本或代码特征不匹配时强行修改。恢复时使用对应的 `恢复Codex应用原始文件.command` / `恢复Codex应用原始文件.ps1`。

## 仓库内容

- `qiezi/pet.json`：桌宠名称、说明和 v2 配置
- Release ZIP 中的 `qiezi/spritesheet.webp`：完整透明动画图集
- 仓库源码中的 `qiezi/parts/`：为适应上传通道而拆分的图集；安装脚本会自动合并并校验
- `安装茄子桌宠.command`：macOS 一键安装脚本
- `安装茄子桌宠.ps1`：Windows 一键安装脚本
- `安装茄子完整出厂设置.command`：macOS 可选的 26.803.61601 阿拉丁出场补丁
- `安装茄子完整出厂设置.ps1`：Windows 可选的 26.803.61601 阿拉丁出场补丁
- `恢复Codex应用原始文件.command`：macOS 恢复高级安装前自动备份的应用文件
- `恢复Codex应用原始文件.ps1`：Windows 恢复高级安装前自动备份的应用文件
- `scripts/windows-common.ps1`：Windows 脚本共用函数
- `assets/qiezi-actions.png`：动作预览图

## 许可

代码和美术素材均按 [MIT License](LICENSE) 开放分享。Codex 是 OpenAI 的产品；本项目为个人创作的非官方桌宠，与 OpenAI 无隶属或背书关系。仓库不包含 Codex/ChatGPT 的 `app.asar` 或其他 OpenAI 应用文件。