# 《生产率的结构估计与应用》线上附录

本目录用于放置书稿正文之外的证明、补充说明、有限样本实验和估计程序。书稿末尾不再保留原“附录 A 蒙特卡洛实验与代码说明”；相关内容统一转为线上附录并随 GitHub 仓库维护。

公开仓库地址：

<https://github.com/zhiyuanryanchen/structural_productivity_online_appendix.git>

## 文件结构

```text
online_appendix/
├── online_appendix.tex   # 证明、补充解释和程序说明
├── README.md             # 本说明文件
└── code/                 # 从书稿项目 code/ 复制而来的配套程序
```

## 当前章节与代码目录对应

部分代码目录保留修订过程中的历史命名。为避免误解，当前 13 章结构与代码入口对应如下。

| 当前章节 | 主题 | 代码入口 |
| --- | --- | --- |
| 第 2--5 章 | 传统方法、OP、LP/ACF 与统一有限样本平台 | `code/chapter02-mc/`, `code/chapter03-classical/`, `code/chapter04-op/`, `code/chapter05-lp-acf/` |
| 第 6 章 | 多产品企业的生产函数估计 | `code/chapter11-multiproduct/` |
| 第 7 章 | 煤电机组效率异质性的结构估计 | `code/chapter06-generator/` |
| 第 8 章 | 内生生产率的识别条件 | `code/chapter08-endogenous/` |
| 第 9 章 | 潜在生产率与动态处理效应 | `code/chapter07-diagonal-mp/` |
| 第 10 章 | 数字化转型的生产率效应 | `code/chapter09-digitalization/` |
| 全书 | Stata 示例与 notebook | `code/stata/`, `code/notebooks/` |

## 内容分工

线上附录 A 提供正文引用的证明与代数推导，包括 OLS 偏误、LP/ACF 识别问题、多产品不可识别性和动态处理效应识别。

线上附录 B 说明有限样本实验的统一数据生成过程、参数校准、报告口径和补充图表安排。

线上附录 C 说明代码仓库结构、估计程序入口和数据公开状态。涉及受限企业数据或机组数据的章节只发布合成示例、变量说明和程序骨架，不发布原始保密数据。
