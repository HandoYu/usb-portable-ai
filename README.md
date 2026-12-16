# U盘便携AI（LM Studio + Qwen3-4B）

把大模型聊天装进 U 盘：插到任意 Windows 10/11 电脑，双击根目录的 `启动AI.cmd`，等十几秒自动打开 LM Studio 并加载 U 盘里的 Qwen3-4B，全程图形界面、离线可用。

- 软件：[LM Studio](https://lmstudio.ai/) 0.4.31（Windows x64）
- 模型：`Qwen3-4B-Instruct-2507-Q4_K_M.gguf`（约 2.5 GB，来自 [ModelScope - unsloth/Qwen3-4B-Instruct-2507-GGUF](https://www.modelscope.cn/models/unsloth/Qwen3-4B-Instruct-2507-GGUF)）
- 环境：Windows 10.0.26300 实测；启动器只用系统自带的 PowerShell 5.1 与 robocopy，无需安装 Python、无需管理员权限

## 为什么需要便携启动器

LM Studio 0.3 以后把推理引擎从安装包里拆了出来。把软件装到 U 盘只能带走程序本体，首次运行时它仍会把推理引擎和配置写到当前电脑的：

```
C:\Users\<用户名>\.lmstudio\
├─extensions\backends\   ← 推理引擎（按硬件下载，约 3GB）
├─bin\lms.exe
└─settings.json          ← 里面记录模型目录 downloadsFolder
```

换一台陌生电脑直接双击 U 盘里的 `LM Studio.exe` 会有两个问题：

1. 新电脑的 `.lmstudio` 是空的，没网就没有引擎，模型加载不了；
2. 模型目录默认不是 U 盘，Library 里看不到模型。

`AI-launcher.ps1` 把「识别 U 盘盘符 → 同步运行环境 → 把模型目录指向 U 盘 → 启动软件」合成一次双击。

## 仓库内容

```
usb-portable-ai/
├─README.md
├─使用说明.txt                 ← 放在 U 盘根目录的一页纸说明
├─docs/
│  └─U盘便携AI方案（含便携启动器）.docx   ← 完整图文方案（含逐项实测差异更正）
└─launcher/
   ├─启动AI.cmd                ← U 盘根目录双击它
   └─AI-launcher.ps1           ← 启动器脚本本体（须与 cmd 同目录）
```

**不进仓库的大文件**（见 `.gitignore`）：模型 `.gguf`、LM Studio 安装包/程序、`portable-data` 运行环境（合计约 7 GB），需要自己按下面步骤放进 U 盘。

## U 盘最终结构

```
U盘:\
├─启动AI.cmd（换电脑双击它）
├─AI-launcher.ps1（启动器脚本，别删）
├─使用说明.txt
├─AI工具\
│  ├─LM Studio\（软件本体，主程序 LM Studio.exe）
│  └─portable-data\（便携数据包，约3.8GB：extensions、bin、settings.json）
└─AI模型\
   └─unsloth\
      └─Qwen3-4B-Instruct-2507-GGUF\
         └─Qwen3-4B-Instruct-2507-Q4_K_M.gguf
```

## 换一台电脑怎么用

1. 把 U 盘插到电脑上（Windows 10/11，USB3.0 蓝色口更快）。
2. 双击 U 盘根目录的 `启动AI.cmd`。若弹出「Windows 已保护你的电脑」，点「更多信息」→「仍要运行」。
3. 黑色窗口依次显示「正在准备运行环境」「模型目录已指向：<盘符>:\AI模型」，首次约 10~60 秒（本机实测约 12 秒），随后自动关闭并打开 LM Studio。
4. 左侧 **Library** 应出现 `qwen3-4b-instruct-2507`（2.5 GB），右下角模型目录为 `<盘符>:\AI模型`。
5. 左侧 **Chat** → 底部模型框选 `Qwen3-4B-Instruct-2507` → `Load` → 加载窗口保持默认（Context Length 8192、GPU Offload 36）点 `Load Model` → 开始聊天。
6. 用完关闭 LM Studio，直接拔 U 盘。

## 启动器做了什么

| 步骤 | 说明 |
|---|---|
| 识别盘符 | 以 `启动AI.cmd` 所在盘符为准（E:/F:/G: 均可），也可传 `-UsbRoot` 手动指定 |
| 同步运行环境 | `robocopy` 把 `AI工具\portable-data\{extensions,bin}` 同步到 `%USERPROFILE%\.lmstudio`；首次约 4GB（实测约 12 秒），之后增量同步 |
| 改写模型目录 | 读取 `portable-data\settings.json` 模板，把 `downloadsFolder` 改写为 `<当前盘符>:\AI模型` 后写入 `%USERPROFILE%\.lmstudio\settings.json` |
| 启动软件 | 启动 `AI工具\LM Studio\LM Studio.exe`；缺文件或复制失败时窗口停住并红字提示 |

## 自己复现一套 U 盘

1. 把 U 盘格式化为 **exFAT**、分配单元 **128KB**（FAT32 放不下 2.5GB 单文件）。
2. 在 U 盘根目录新建 `AI工具`、`AI模型` 两个文件夹。
3. 下载 LM Studio Windows x64 安装包（<https://lmstudio.ai/download/latest/win32/x64>），安装路径选 `U盘:\AI工具`。安装器会自动再建一层 `LM Studio` 文件夹，主程序在 `U盘:\AI工具\LM Studio\LM Studio.exe`。
4. 下载模型 `Qwen3-4B-Instruct-2507-Q4_K_M.gguf`，按「发布者\模型名\文件.gguf」三层放到 `U盘:\AI模型\unsloth\Qwen3-4B-Instruct-2507-GGUF\`（直接平铺在 `AI模型` 根目录识别不到）。
5. 打开 LM Studio，进入左侧 **Library**，点右下角模型目录框旁的「…」→ **Change…**，选择 `U盘:\AI模型`。
6. 把本机 `C:\Users\<用户名>\.lmstudio` 里的 `extensions`、`bin`、`settings.json` 复制到 `U盘:\AI工具\portable-data\`。
7. 把本仓库 `launcher/` 下的 `启动AI.cmd` 和 `AI-launcher.ps1` 复制到 U 盘根目录（必须同一层），`使用说明.txt` 可选。

## 实测记录

- 模拟新电脑：把本机 `C:\Users\Lenovo\.lmstudio` 整个挪走后双击 `E:\启动AI.cmd`，约 12 秒重建运行环境并自动打开 LM Studio。
- Library 自动显示 `qwen3-4b-instruct-2507`（2.5 GB），模型目录为 `E:\AI模型`；加载模型后问答正常（问「1+1等于几」回答 2）。
- 新电脑首次联网启动时，LM Studio 自动补下了适配硬件的 CUDA12 版后端（约 950MB），已同步回 U 盘的 `portable-data`，之后离线也能用。

## 注意事项与局限

- 启动器会把当前电脑的 `%USERPROFILE%\.lmstudio\settings.json` 覆盖为便携配置（模型目录指向 U 盘）。如果那台电脑本来就装着 LM Studio 并有自己的模型，用完请把模型目录改回原来的位置。
- 「电脑零残留」并不成立：程序不安装、不写注册表，但每台用过的电脑都会在 `C:\Users\<用户名>\.lmstudio` 留下一份运行引擎和配置（约 3GB）。换电脑首次同步需要 C 盘有 4~5GB 空闲；用完删掉该文件夹即可清干净。
- 不要删除 `AI-launcher.ps1` 与 `portable-data`；`启动AI.cmd` 必须和 `AI-launcher.ps1` 放在同一目录。
- 更详细的说明与和早期网传方案的逐项差异，见 [docs/U盘便携AI方案（含便携启动器）.docx](docs/U盘便携AI方案（含便携启动器）.docx)。
