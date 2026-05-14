# Jupyter Notebooks 使用说明

本书配套的交互式Jupyter Notebook，支持Stata代码执行。

## 前置要求

1. **Stata** (>= 16)
2. **Python** (>= 3.10)

## 安装步骤

### 1. 安装Python依赖

```bash
cd code/notebooks
pip install -r requirements.txt
```

### 2. 配置Stata Kernel

```bash
python -m stata_kernel.install
```

如果Stata不在系统PATH中，需要手动配置路径：

```bash
# 查看配置文件位置
python -c "import stata_kernel; print(stata_kernel.config_file)"

# 编辑配置文件，添加Stata路径
# Mac示例:
{
    "stata_path": "/Applications/Stata/StataSE.app/Contents/MacOS/StataSE"
}

# Windows示例:
{
    "stata_path": "C:/Program Files/Stata17/StataSE-64.exe"
}
```

### 3. 启动Jupyter

```bash
jupyter notebook
```

或

```bash
jupyter lab
```

## 笔记本结构

每个笔记本对应一章：

| 笔记本 | 内容 |
|--------|------|
| `01_introduction.ipynb` | 第1章：生产函数基础与OLS估计 |
| `02_identification.ipynb` | 第2章：工具变量与2SLS |
| `03_fixed_effects.ipynb` | 第3章：固定效应与要素份额 |
| `04_op_method.ipynb` | 第4章：OP方法（投资代理变量） |
| `05_lp_acf.ipynb` | 第5章：LP与ACF方法 |

## 使用说明

1. **Markdown单元**: 理论讲解和公式说明
2. **Stata代码单元**: 可执行的Stata代码
3. **Python单元**: 数据可视化（使用matplotlib/seaborn）

## 数据流

```
Stata生成数据 → 保存.dta文件 → Python读取并可视化
```

## 常见问题

### Q: Stata kernel无法启动
A: 检查`stata_path`配置是否正确，确保Stata可执行文件存在。

### Q: 无法导入pandas/read_stata
A: 确保在Python单元中运行，而非Stata单元。

### Q: 中文显示乱码
A: 在Stata中设置：`set locale_ui chinese`
