# t0fv404-overlay

[English](README.md) | **简体中文**

`t0fv404` 是我为个人使用维护的 Gentoo overlay。所有软件包均使用 `9999` 版本的 live ebuild，直接拉取上游最新源码构建。这些软件包针对我的个人环境，请谨慎使用。

**注意：** 大部分 ebuild 代码由生成式 AI 模型编写，具体模型不逐一列出，使用此 overlay 前请留意。

## 软件包说明

- **Helix：** 从 [Erasin 分支仓库的 `local-dev` 分支](https://github.com/erasin/helix/tree/local-dev)构建。定制版说明见 [`erasin/helix-config`](https://github.com/erasin/helix-config)。
- **emptty：** 从[上游仓库](https://github.com/tvrzna/emptty)构建，ebuild 参考了 [amano-kenji 的 overlay 中的 `gui-apps/emptty` 软件包](https://codeberg.org/amano.kenji/gentoo-overlay/src/branch/master/gui-apps/emptty)。
