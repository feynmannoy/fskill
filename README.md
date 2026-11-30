# fskill

个人维护的 Pi Skills 集合。这个包只加载 `skills/`，不包含扩展、流程命令或个人 Pi 设置。

## 安装

本地 checkout 位于 `~/fskill` 时，运行：

```sh
pi install "$HOME/fskill"
```

安装后重启 Pi 或运行 `/reload`。需要明确调用时用 `/skill:<name>`。

## 收录范围

`code-review`、`codebase-design`、`domain-modeling`、`handoff`、`impeccable`、`interview-me`、`pr`、`prototype`、`research`、`retro`、`tdd`。

`codegraph` 和 `design-antipatterns` 在各自的仓库维护，不在本包重复收录。各技能原有的许可和来源说明随其目录保留。
