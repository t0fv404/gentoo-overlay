# t0fv404-overlay

**English** | [简体中文](README.zh-CN.md)

`t0fv404` is a Gentoo overlay that I maintain for my own use. All packages are live ebuilds with the `9999` version number and build directly from the latest upstream source code. These packages are intended for my personal setup, so use them with caution.

**Note:** Most of the ebuild code was written by generative AI models. The individual models are not listed here. Please keep this in mind before using the overlay.

## Package notes

- **Helix:** Builds from the [`local-dev` branch of Erasin’s fork](https://github.com/erasin/helix/tree/local-dev). See [`erasin/helix-config`](https://github.com/erasin/helix-config) for details about this customized build.
- **emptty:** Builds from [upstream](https://github.com/tvrzna/emptty). The ebuild uses the [`gui-apps/emptty` package in amano-kenji’s overlay](https://codeberg.org/amano.kenji/gentoo-overlay/src/branch/master/gui-apps/emptty) as a reference.
