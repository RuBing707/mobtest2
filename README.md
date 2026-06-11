# APKTool 解包/修改/重打包 练习项目

本项目使用 APKTool 对 AntennaPod（开源播客管理器）进行 APK 解包、资源修改、重打包及验证，作为移动应用测试课程的实操练习。

## 被测应用

- **应用名称**: AntennaPod
- **原始仓库**: <https://github.com/AntennaPod/AntennaPod>
- **许可证**: MIT License
- **原始 APK 路径**: `apk/antennapod-original.apk`

## 修改内容

| 修改项 | 说明 |
|--------|------|
| `app_name` 字符串 | `AntennaPod` → `AntennaPod-Modified` |
| `mod_marker` 字符串 | 添加标记，表明该 APK 经过 APKTool 修改 |

## 项目结构

```
mobtest2/
├── README.md                  # 本文件
├── apk/                       # 原始 APK
│   └── antennapod-original.apk
├── scripts/                   # 自动化脚本
│   ├── setup.sh               # 环境准备（下载 APKTool、检查依赖）
│   ├── decompile.sh           # APK 解包
│   ├── modify.sh              # 资源修改
│   ├── repackage.sh           # 重打包 + 签名 + 对齐
│   ├── verify.sh              # 验证（签名检查、修改确认）
│   └── run-all.sh             # 一键执行完整流程
├── output/                    # 输出目录（gitignore）
│   ├── decompiled/            # 解包后的 smali 和资源
│   ├── repackaged/            # 重打包并签名后的 APK
│   └── verify/                # 验证时的临时解包
└── apktool.jar                # APKTool（setup.sh 自动下载）
```

## 环境要求

- **JDK 11+** (已安装: OpenJDK 21)
- **APKTool** (setup.sh 自动下载 v2.11.0)
- **Android SDK Build Tools** (可选，用于 zipalign / apksigner)

## 快速开始

```bash
# 一键执行完整流程
bash scripts/run-all.sh

# 或分步执行
bash scripts/setup.sh        # 1. 准备环境
bash scripts/decompile.sh    # 2. 解包 APK
bash scripts/modify.sh       # 3. 修改资源
bash scripts/repackage.sh    # 4. 重打包 & 签名
bash scripts/verify.sh       # 5. 验证结果
```

## 执行结果

运行 `bash scripts/verify.sh` 后的验证报告将确认：

1. 修改后的 APK 文件存在且结构完整
2. APK 签名有效
3. `app_name` 已改为 `AntennaPod-Modified`
4. `mod_marker` 标记字符串已注入

## 许可证

本项目脚本使用 MIT License。被测应用 AntennaPod 同样使用 MIT License。
