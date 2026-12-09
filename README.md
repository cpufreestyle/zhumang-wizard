# 助盲向导 · VisionLink AIUI Agent

> **让眼镜看见，让语音带路**

面向视障 / 低视力用户的 Rokid AIUI 智能体。通过眼镜摄像头捕捉第一人称画面，视觉大模型理解后，以不超过 50 字中文短口播播报障碍、文字、场景与方向。

- **赛事**：Spatial Joy 2026 · Rokid 全球开发大赛 · AI 赛道 · AIUI 智能体子赛道
- **平台**：Rokid AIUI（JSAR 运行时，`.ink` 页面）
- **硬件适配**：Rokid × 暴龙（Bolon）无显示款 —— 有摄像头 + 音频，无 HUD，全程靠听
- **作者**：michael ([@cpufreestyle](https://github.com/cpufreestyle))

## 四大功能模式

| 模式 | 页面 | 说明 |
|------|------|------|
| 避障 | `pages/obstacle/` | 识别前方最近障碍与危险，播报方向、距离感与绕行建议 |
| 读文字 | `pages/read_text/` | OCR 读取标牌、门牌、菜单、屏幕关键文字并念出 |
| 场景描述 | `pages/scene/` | 50 字内自然语言描述当前环境与潜在风险 |
| 指向引导 | `pages/point/` | 判断手指指向目标、相对方向与大致距离 |

## 技术架构

```
┌─────────────────────────────────────────────────┐
│  Rokid 暴龙眼镜（无显示 + 摄像头 + 扬声器）       │
├─────────────────────────────────────────────────┤
│  AIUI Runtime (.ink pages)                      │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐      │
│  │ gesture  │  │   ASR    │  │   TTS    │      │
│  │ 镜腿操作 │  │ 语音命令 │  │ 短口播   │      │
│  └────┬─────┘  └────┬─────┘  └────┬─────┘      │
│       │              │             │             │
│  ┌────┴──────────────┴─────────────┴────┐       │
│  │        Mode Router (index.ink)        │       │
│  └────────────────┬─────────────────────┘       │
│                   │                             │
│  ┌────────────────▼─────────────────────┐       │
│  │   Camera.takePhoto → vision.describeImage │   │
│  │   (wx.request → GLM-4V / Qwen-VL)    │       │
│  └────────────────┬─────────────────────┘       │
│                   │                             │
│  ┌────────────────▼─────────────────────┐       │
│  │   按模式 PROMPT 生成 ≤50字 中文口播    │       │
│  └──────────────────────────────────────┘       │
└─────────────────────────────────────────────────┘
```

### 核心设计原则

- **不编造**：无相机 / 无图时播报「正在获取眼镜画面」，绝不捏造视觉内容
- **纯口播**：无显示眼镜天然无需 HUD，所有输出通过 TTS 语音传达
- **短文本**：视觉模型输出限制 50 字以内，适合语音播报节奏
- **声纹门控**（Studio 云端版已生成）：敏感指令需已注册声纹确认

## 工程结构

```
zhumang-wizard/
├── app.json          # 入口配置：5 页路由 + 权限声明
├── app.js            # 全局逻辑：模式路由 + 无障碍设置
├── package.json      # 零外部依赖
├── pages/
│   ├── index/        # 主菜单页（滑动选模式，单击确认）
│   ├── obstacle/     # 避障
│   ├── read_text/    # 读文字 (OCR)
│   ├── scene/        # 场景描述
│   └── point/        # 指向引导
├── utils/
│   ├── camera.js           # Camera.takePhoto 封装 + base64
│   ├── vision.js           # 视觉网关（GLM-4V / Qwen-VL，按模式 PROMPT）
│   ├── tts.js              # 文字→语音口播
│   ├── asr.js              # 语音命令识别
│   ├── gesture.js          # 镜腿手势（单击/双击/滑动）
│   ├── page-shell.js       # 统一页面骨架 + 手势绑定
│   ├── pointer-gesture.js  # 指向引导手势
│   ├── voiceprint-engine.js# 声纹特征提取（MFCC 统计）
│   ├── recorder.js         # 录音管理
│   ├── recording-session.js# 录音会话持久化
│   ├── media-limits.js     # 文件大小/数量约束
│   └── tap-classify.js     # 单击 vs 双击分类
└── assets/icons/     # 图标资源
```

## 快速开始

本项目是纯 Rokid AIUI 工程，**无第三方依赖**，不需要 `npm install`。

### 导入 AIUI Studio

1. 在 [AIUI Studio](https://aiui.rokid.com/) 登录你的 Rokid 开发者账号
2. 新建智能体 → 进入编辑器 → 点击「直接上传AIX包」
3. 选择本仓库根目录下的 `.aix` 包（或自行打包）

### 打包 .aix

```bash
zip -r zhumang-wizard.aix app.json app.js package.json pages utils assets -x '*.DS_Store'
```

### 真机调试

连接 Rokid 眼镜（暴龙款 / Max / AR Lite 均可），进入 Studio「真机调试」tab：
- 智能体名称：助盲向导
- 应用类别：生活
- 权限：摄像头 + 麦克风

## 视觉模型配置

`utils/vision.js` 默认调用智谱 GLM-4V（通过 `wx.request` 兼容 OpenAI 消息格式）。可切换：

| 模型 | 适用场景 | 配置方式 |
|------|----------|----------|
| GLM-4V | 通用视觉理解 | 默认，需在 `vision.js` 填 API Key |
| Qwen-VL-Max | 中文场景更优 | 修改 model 参数 |
| 魔搭双模型 | 离线/国内合规 | DeepSeek-V4-Flash-Vision 做视觉 |

未配置 Key 时自动降级为演示模式（播报「正在获取眼镜画面」），不会编造内容。

## 数据采集与训练（规划中）

基于 `imhaojie/visionlink` 的 GPASS 迁移经验，后续计划：
- 每次真实使用产出 (画面, AI输出, 用户纠正) 三元组
- 合规通道回传（PIPL 敏感信息单独同意 + 加密 + 可删除）
- 12 周打榜期利用 AIUI 商店真实调用数据形成飞轮

## 工具链无障碍

本项目在开发过程中验证了：AIUI Studio 的「对话创建 AIUI Coding」入口允许盲人开发者通过 VoiceOver/NVDA + 键盘完成智能体搭建（仅需自然语言描述需求）。详见策划案第十一章。

## License

MIT © 2026 michael ([@cpufreestyle](https://github.com/cpufreestyle))
