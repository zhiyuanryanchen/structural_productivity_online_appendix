# 配套代码说明

本目录由书稿项目中的 `code/` 复制而来，用于随线上附录一并发布。部分子目录保留历史章号，当前章节对应关系以下表为准。

## 环境要求

- Stata >= 16
- Python >= 3.10
- R >= 4.3

常用 Python 包包括 `numpy`, `scipy`, `pandas`, `matplotlib`, `scikit-learn`, `statsmodels`。常用 R 包包括 `tidyverse`, `data.table`, `gmm`, `fixest`, `np`, `ggplot2`, `Matrix`。Stata 示例可能使用 `prodest`, `acfest`, `opreg`, `levpet` 等生产函数估计相关命令。

## 当前章节与代码入口

| 当前章节 | 主题 | 代码目录 |
| --- | --- | --- |
| 第 2 章 | 内生性问题与识别策略、OLS 偏误模拟 | `chapter02-mc/` |
| 第 3 章 | 工具变量、固定效应与份额法 | `chapter03-classical/` |
| 第 4 章 | OP 方法 | `chapter04-op/` |
| 第 5 章 | LP、ACF 与 GNR 方法 | `chapter05-lp-acf/` |
| 第 6 章 | 多产品企业的生产函数估计 | `chapter11-multiproduct/` |
| 第 7 章 | 煤电机组效率异质性的结构估计 | `chapter06-generator/` |
| 第 8 章 | 内生生产率的识别条件 | `chapter08-endogenous/` |
| 第 9 章 | 潜在生产率与动态处理效应 | `chapter07-diagonal-mp/` |
| 第 10 章 | 数字化转型的生产率效应 | `chapter09-digitalization/` |
| 全书 | Stata 批处理与 notebook 入口 | `stata/`, `notebooks/` |

## 使用原则

书稿正文以识别逻辑和经济解释为主，代码目录只承担复现和补充说明功能。若目录名与当前章号不一致，优先采用上表对应关系。涉及受限企业数据、机组数据或商业数据库的章节只提供合成示例和程序骨架，不发布原始数据。
