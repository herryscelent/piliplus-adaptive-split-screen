<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
</div>



<div align="center">
    <h1>PiliPlus Adaptive Split Screen</h1>
    <p>基于 <a href="https://github.com/bggRGjQaUbCoE/PiliPlus">bggRGjQaUbCoE/PiliPlus</a>（当前基线 <code>948adfe5b</code>，<code>2.2.2-pre3+</code>）的个人定制分支，新增<strong>平板 / 宽屏横屏播放页拖拽动态分栏比例调节</strong>功能。</p>
    <p>
        <a href="https://github.com/herryscelent/piliplus-adaptive-split-screen/releases/tag/v2.2.1-split-v3">下载已构建 Android 包 (v2.2.1-split-v3)</a> ·
        <a href="https://github.com/herryscelent/piliplus-adaptive-split-screen/releases">全部 Releases</a> ·
        <a href="https://github.com/bggRGjQaUbCoE/PiliPlus/compare/main...herryscelent:piliplus-adaptive-split-screen:pr/landscape-split-ratio">单提交代码 Diff</a>
    </p>
</div>

## 本分支新增：横屏播放页拖拽动态调整分栏比例

> **版本说明**：`main` 分支已同步至上游 `948adfe5b`（`2.2.2-pre3+`），并将开关移至**外观设置**（「横屏适配」下方）；现有 Release `v2.2.1-split-v3` 仍基于旧版 `2.2.1`（开关位于播放设置）。

### 下载与安装

前往 [Releases](https://github.com/herryscelent/piliplus-adaptive-split-screen/releases/tag/v2.2.1-split-v3) 下载对应架构的 APK（绝大多数现代安卓平板和手机选择 `arm64-v8a`，旧 32 位设备选择 `armeabi-v7a`，模拟器/x86 设备选择 `x86_64`）。

### 开启方式与交互说明

- **开启入口**：`设置` → `外观设置` → `允许拖动调整横屏分栏比例`（紧挨「横屏适配」下方，**默认关闭**；关闭或未拖动时完全沿用原版布局，仅在横屏左右分栏 `.HLH` 下启用，不影响竖屏、全屏、小窗 PiP 及其他布局模式）。
- **拖拽手柄**：开启后在评论区左侧垂直中央显示极简胶囊手柄（`8×28 dp` 视觉 + `44×44 dp` 触控热区），拖拽时手柄纵坐标稳定居中不随视频高度跳动，实时跟手无重绘卡顿；拖拽期间仅在播放器边缘显示简洁 `2dp` 边框与百分比徽标。
- **快捷重置与防误触**：**双击手柄**一键恢复默认比例；播放器控制栏唤出时手柄自动隐藏并禁用，避免与全屏按钮误触。
- **安全边界与持久化**：左侧视频区占比支持 `[30%, 85%]`（同时受左侧最小 `240dp`、右侧最小 `200dp` 及可用高度严格 16:9 约束），松手后自动通过 Hive 持久化保存。
- **窄宽防溢出与自适应**：左侧缩窄时 UGC / PGC 操作栏自动启用横向滚动并省略文案；右侧 `< 260dp` 时顶部「发弹幕」切换为紧凑图标；右侧拉宽时相关视频列表自动重排为双列。

### 真机实测效果

| 极限大视频模式（右侧紧凑 TabBar 无溢出） | 较大视频比例（手柄居中于评论区左侧） |
| :---: | :---: |
| <img src="assets/screenshots/split_1_wide_video.jpg" width="100%" alt="极限大视频模式" /> | <img src="assets/screenshots/split_2_large_video.jpg" width="100%" alt="较大视频比例" /> |
| **均衡分栏比例（兼顾画面与侧栏阅读）** | **宽右侧模式（左侧操作栏无溢出，右侧自动双列）** |
| <img src="assets/screenshots/split_3_balanced.jpg" width="100%" alt="均衡分栏比例" /> | <img src="assets/screenshots/split_4_wide_right.jpg" width="100%" alt="宽右侧模式" /> |

### 实现与分支说明

- **零重绘实时缩放**：`video_layout.dart` 抽出纯函数 `computeVideoSplitLayout`，由 `_RenderVideoLayout` 直接监听 `ValueListenable<double?>` 触发 `markNeedsLayout()`，拖拽过程中不重建 Widget 树，松手后仅写一次本地存储。
- **手势隔离**：`video_split_handle.dart` 仅在手柄区域通过 `RawGestureDetector`（`PanGestureRecognizer` + `DoubleTapGestureRecognizer`）接管手势，避免与评论区/Tab 滑动或播放器边缘手势冲突。
- **质量验证**：新增 `test/pages/video/video_split_layout_test.dart`（**18/18** 项单测/组件测试通过），基于 Flutter `3.50.4` 应用官方补丁后 `flutter analyze` **0 警告**、`dart format` **0 变更**。
- **干净 PR 分支**：独立单提交分支 [`pr/landscape-split-ratio`](https://github.com/bggRGjQaUbCoE/PiliPlus/compare/main...herryscelent:piliplus-adaptive-split-screen:pr/landscape-split-ratio) 保留了纯净代码改动（未混入本分支文档与截图），以便上游解除协作者限制后随时提交 PR。

---

<div align="center">
    <h1>PiliPlus</h1>
<div align="center">

中文 | [English](README.en.md)

![GitHub repo size](https://img.shields.io/github/repo-size/bggRGjQaUbCoE/PiliPlus) 
![GitHub Repo stars](https://img.shields.io/github/stars/bggRGjQaUbCoE/PiliPlus) 
![GitHub all releases](https://img.shields.io/github/downloads/bggRGjQaUbCoE/PiliPlus/total) 
</div>
    <p>使用Flutter开发的BiliBili第三方客户端</p>
    
<img src="assets/screenshots/510shots_so.png" width="32%" alt="home" />
<img src="assets/screenshots/174shots_so.png" width="32%" alt="home" />
<img src="assets/screenshots/850shots_so.png" width="32%" alt="home" />
<br/>
<img src="assets/screenshots/main_screen.png" width="96%" alt="home" />
<br/>
</div>


<br/>

## 适配平台

- [x] Android
- [x] iOS
- [x] Pad
- [x] Windows
- [x] Linux

[![Packaging status](https://repology.org/badge/vertical-allrepos/piliplus.svg)](https://repology.org/project/piliplus/versions)

## refactor

- [ ] gRPC [wip]
- [x] 用户界面
- [x] 其他

## feat

- [x] 编辑动态
- [x] DLNA 投屏
- [x] 离线缓存/播放
- [x] 移动端支持点击弹幕悬停，点赞、复制、举报 by [@My-Responsitories](https://github.com/My-Responsitories)
- [x] 播放音频
- [x] 跳过番剧片头/片尾
- [x] 安卓端 `loudnorm` 适配 by [@My-Responsitories](https://github.com/My-Responsitories)
- [x] Win/Mac 支持极验、短信登录 by [@My-Responsitories](https://github.com/My-Responsitories)
- [x] 视频截取动图 by [@My-Responsitories](https://github.com/My-Responsitories)
- [x] AI 原声翻译
- [x] SuperChat
- [x] 播放课堂视频
- [x] 发起投票
- [x] 发布动态/评论支持`富文本编辑`/`表情显示`/`@用户`
- [x] 修改消息设置
- [x] 修改聊天设置
- [x] 展示折叠消息
- [x] 查看用户图文
- [x] 动态话题
- [x] 直播分区
- [x] 分享`视频`/`番剧`/`动态`/`专栏`/`直播`至消息
- [x] 创建/修改/删除关注分组
- [x] 移除粉丝
- [x] 直播弹幕发送表情
- [x] 收藏夹排序
- [x] 稍后再看 ~~`未看`~~ / `未看完` / ~~`已看完`~~ 分类
- [x] WebDAV 备份/恢复设置
- [x] 保存评论/动态
- [x] 高级弹幕 by [@My-Responsitories](https://github.com/My-Responsitories)
- [x] 取消/置顶评论
- [x] 记笔记
- [x] 多账号支持 by [@My-Responsitories](https://github.com/My-Responsitories)
- [x] 屏蔽带货动态/评论
- [x] 互动视频
- [x] 发评/动态反诈
- [x] 高能进度条
- [x] 滑动跳转预览视频缩略图
- [x] Live Photo
- [x] 复制/移动/排序收藏夹/稍后再看视频
- [x] 超分辨率
- [x] 合并弹幕
- [x] 会员彩色弹幕
- [x] 播放全部/继续播放/倒序播放
- [x] Cookie登录
- [x] 显示视频分段信息
- [x] 调节字幕大小
- [x] 调节全屏弹幕大小
- [x] 收藏夹/稍后再看多选删除
- [x] 搜索用户动态
- [x] 直播弹幕
- [x] 修改头像/用户名/签名/性别/生日
- [x] 创建/编辑/删除收藏夹
- [x] 评论楼中楼查看对话
- [x] 评论楼中楼定位点击查看的评论
- [x] 评论楼中楼按热度/时间排序
- [x] 评论点踩
- [x] 私信发图
- [x] 投币动画
- [x] 取消/追番，更新追番状态
- [x] 取消/订阅合集
- [x] SponsorBlock
- [x] 显示视频完整合集
- [x] 三连动画
- [x] 番剧三连
- [x] 带图评论
- [x] 视频TAG
- [x] 筛选搜索
- [x] 转发动态
- [x] 合集图片
- [x] 删除/置顶/撤回私信
- [x] 举报用户/评论/视频/动态
- [x] 删除/发布/置顶文本/图片动态
- [x] 其他

## opt

- [x] 专栏界面
- [x] 私信界面
- [x] 收藏面板
- [x] PIP
- [x] 视频封面
- [x] 回复界面
- [x] 系统通知
- [x] 评论显示
- [x] 亮度调节
- [x] 视频播放
- [x] 视频staff
- [x] 防止bottomsheet遮挡全屏视频
- [x] 其他

## fix

- [x] 番剧分集点赞/投币/收藏
- [x] bugs

<br/>

## 功能

- [x] 推荐视频列表(app端)
- [x] 最热视频列表
- [x] 热门直播
- [x] 番剧列表
- [x] 屏蔽黑名单内用户视频
- [x] 无痕模式（播放视为未登录）
- [x] 游客模式（推荐视为未登录）

- [x] 用户相关
  - [x] 粉丝、关注用户、拉黑用户查看
  - [x] 用户主页查看
  - [x] 关注/取关用户
  - [x] 离线缓存
  - [x] 稍后再看
  - [x] 观看记录
  - [x] 我的收藏
  - [x] 站内私信
  
- [x] 动态相关
  - [x] 全部、投稿、番剧分类查看
  - [x] 动态评论查看
  - [x] 动态评论回复功能

- [x] 视频播放相关
  - [x] 双击快进/快退
  - [x] 双击播放/暂停
  - [x] 垂直方向调节亮度/音量
  - [x] 垂直方向上滑全屏、下滑退出全屏
  - [x] 水平方向手势快进/快退
  - [x] 全屏方向设置
  - [x] 倍速选择/长按2倍速
  - [x] 硬件加速（视机型而定）
  - [x] 画质选择（高清画质未解锁）
  - [x] 音质选择（视视频而定）
  - [x] 解码格式选择（视视频而定）
  - [x] 弹幕
  - [x] 字幕
  - [x] 记忆播放
  - [x] 视频比例：高度/宽度适应、填充、包含等
     
- [x] 搜索相关
  - [x] 热搜
  - [x] 搜索历史
  - [x] 默认搜索词
  - [x] 投稿、番剧、直播间、用户搜索
  - [x] 视频搜索排序、按时长筛选
    
- [x] 视频详情页相关
  - [x] 视频选集(分p)切换
  - [x] 点赞、投币、收藏/取消收藏
  - [x] 相关视频查看
  - [x] 评论用户身份标识
  - [x] 评论(排序)查看、二楼评论查看
  - [x] 主楼、二楼评论回复功能
  - [x] 评论点赞
  - [x] 评论笔记图片查看、保存

- [x] 设置相关
  - [x] 画质、音质、解码方式预设      
  - [x] 图片质量设定
  - [x] 主题模式：亮色/暗色/跟随系统
  - [x] 震动反馈(可选)
  - [x] 高帧率
  - [x] 自动全屏
  - [x] 横屏适配
- [ ] 等等

<br/>

## 下载

可以从 [Releases](https://github.com/bggRGjQaUbCoE/PiliPlus/releases) 下载，或克隆仓库拉取代码后在本地编译。

<br/>

## 声明

此项目（PiliPlus）是个人为了兴趣而开发，仅用于学习和测试，请于下载后24小时内删除。
所用API皆从官方网站收集，不提供任何破解内容。
在此致敬原作者：[guozhigq/pilipala](https://github.com/guozhigq/pilipala)
在此致敬上游作者：[orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
本仓库做了更激进的修改，感谢原作者的开源精神。

感谢使用


<br/>

## 致谢

- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- 等等

<br/>
<br/>
<br/>

## Star History

<a href="https://star-history.dera.page/#bggRGjQaUbCoE/PiliPlus&Date">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://star-history.dera.page/svg?repos=bggRGjQaUbCoE/PiliPlus&type=Date&theme=dark" />
   <source media="(prefers-color-scheme: light)" srcset="https://star-history.dera.page/svg?repos=bggRGjQaUbCoE/PiliPlus&type=Date" />
   <img alt="Star History Chart" src="https://star-history.dera.page/svg?repos=bggRGjQaUbCoE/PiliPlus&type=Date" />
 </picture>
</a>
