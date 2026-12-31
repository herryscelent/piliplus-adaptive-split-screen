<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png" alt="PiliPlus logo">
    <h1>PiliPlus Adaptive Split Screen</h1>
    <p>A custom fork of <a href="https://github.com/bggRGjQaUbCoE/PiliPlus">bggRGjQaUbCoE/PiliPlus</a> (base commit <code>948adfe5b</code>, <code>2.2.2-pre3+</code>) adding <strong>interactive draggable split-pane resizing</strong> for tablet / wide-screen landscape video pages.</p>
    <p>
        <a href="https://github.com/herryscelent/piliplus-adaptive-split-screen/releases/tag/v2.2.1-split-v3">Download Android Build (v2.2.1-split-v3)</a> ·
        <a href="https://github.com/herryscelent/piliplus-adaptive-split-screen/releases">All Releases</a> ·
        <a href="https://github.com/bggRGjQaUbCoE/PiliPlus/compare/main...herryscelent:piliplus-adaptive-split-screen:pr/landscape-split-ratio">Clean PR Branch Diff</a>
    </p>
</div>

## Fork Feature: Draggable Landscape Split-Pane Ratio

> **Version note**: `main` is synced to upstream `948adfe5b` (`2.2.2-pre3+`) with the toggle moved to **Appearance Settings** (right below 「横屏适配」). The existing `v2.2.1-split-v3` release was built from `2.2.1` (toggle under Play Settings).

- **How to enable**: `Settings` → `Appearance Settings` → `允许拖动调整横屏分栏比例` (right below 「横屏适配」, **off by default**). Applies only to the landscape split layout (`.HLH`), leaving portrait, fullscreen, PiP, other layout modes, and the default width formula untouched.
- **Ergonomic handle & live resize**: A minimal capsule handle (`8×28 dp` visual / `44×44 dp` touch target) stays vertically centered on the left edge of the comment pane while dragging. `_RenderVideoLayout` listens directly to `ValueListenable<double?>` for zero-rebuild resizing, showing only a clean `2dp` border and percentage badge around the player.
- **Reset & safety**: **Double-tap** the handle to restore the default ratio; auto-hides and disables when player controls appear. Ratio is clamped to `[30%, 85%]` (respecting `240dp` min left, `200dp` min right, and strict 16:9 height bounds) and persisted via Hive on release.
- **Overflow protection**: Action bars scroll horizontally with ellipsis when narrow; the right-pane TabBar switches to a compact danmaku icon below `260dp`, and related videos reflow into two columns when widened.
- **Verification**: `18/18` tests passing in `test/pages/video/video_split_layout_test.dart`, `flutter analyze` clean (Flutter `3.50.4` with upstream patches). The single-commit branch [`pr/landscape-split-ratio`](https://github.com/bggRGjQaUbCoE/PiliPlus/compare/main...herryscelent:piliplus-adaptive-split-screen:pr/landscape-split-ratio) is kept free of docs/screenshots for easy upstream PR submission.

| Wide Video (compact TabBar) | Large Video (centered handle) |
| :---: | :---: |
| <img src="assets/screenshots/split_1_wide_video.jpg" width="100%" alt="Wide video mode" /> | <img src="assets/screenshots/split_2_large_video.jpg" width="100%" alt="Large video mode" /> |
| **Balanced Split** | **Wide Right Pane (2-column reflow)** |
| <img src="assets/screenshots/split_3_balanced.jpg" width="100%" alt="Balanced split mode" /> | <img src="assets/screenshots/split_4_wide_right.jpg" width="100%" alt="Wide right pane mode" /> |

---

<div align="center">
    <h1>PiliPlus</h1>
</div>

<div align="center">

[中文](README.md) | English

![GitHub repo size](https://img.shields.io/github/repo-size/bggRGjQaUbCoE/PiliPlus)
![GitHub Repo stars](https://img.shields.io/github/stars/bggRGjQaUbCoE/PiliPlus)
![GitHub all releases](https://img.shields.io/github/downloads/bggRGjQaUbCoE/PiliPlus/total)

</div>

<div align="center">
    <p>A third-party Bilibili client built with Flutter</p>

<img src="assets/screenshots/510shots_so.png" width="32%" alt="PiliPlus mobile screenshot" />
<img src="assets/screenshots/174shots_so.png" width="32%" alt="PiliPlus mobile screenshot" />
<img src="assets/screenshots/850shots_so.png" width="32%" alt="PiliPlus mobile screenshot" />
<br/>
<img src="assets/screenshots/main_screen.png" width="96%" alt="PiliPlus desktop screenshot" />
<br/>
</div>

<br/>

## Download

Download a build from [Releases](https://github.com/bggRGjQaUbCoE/PiliPlus/releases), or clone the repository and build it locally.

## Disclaimer

PiliPlus is a personal project developed for educational purposes, intended only for learning and testing. Please delete it within 24 hours of downloading.
All APIs used were collected from the official website. This project does not provide any cracked content.

Credit to the original project: [guozhigq/pilipala](https://github.com/guozhigq/pilipala).
Credit to the upstream project: [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX).
This repository makes more extensive changes. Thank you to the original authors for sharing their work as open source.

Thank you for using PiliPlus.

## Acknowledgements

- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- And others

## Star History

<a href="https://star-history.dera.page/#bggRGjQaUbCoE/PiliPlus&Date">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://star-history.dera.page/svg?repos=bggRGjQaUbCoE/PiliPlus&type=Date&theme=dark" />
   <source media="(prefers-color-scheme: light)" srcset="https://star-history.dera.page/svg?repos=bggRGjQaUbCoE/PiliPlus&type=Date" />
   <img alt="Star History Chart" src="https://star-history.dera.page/svg?repos=bggRGjQaUbCoE/PiliPlus&type=Date" />
 </picture>
</a>