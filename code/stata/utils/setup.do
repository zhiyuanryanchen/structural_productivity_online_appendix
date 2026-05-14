*==================================================
* Stata Do File 环境设置
* 文件名: setup.do
* 描述: 全局路径设置和必要包安装
*==================================================

clear all
set more off
set matsize 10000

* 设置随机种子以保证可重复性
set seed 42

* 全局路径
if "`c(os)'" == "MacOSX" {
    global ROOT "`/Users/`c(username)'/Library/CloudStorage/Dropbox/Books/Productivity'"
}
else if "`c(os)'" == "Windows" {
    global ROOT "`C:/Users/`c(username)'/Dropbox/Books/Productivity'"
}
else {
    global ROOT "`/home/`c(username)'/Dropbox/Books/Productivity'"
}

global CODE       "$ROOT/code/stata"
global DATA       "$ROOT/data"
global OUTPUT     "$ROOT/output"
global FIGURES    "$ROOT/output/figures"
global TABLES     "$ROOT/output/tables"

* 创建输出目录
shell mkdir -p "$OUTPUT"
shell mkdir -p "$FIGURES"
shell mkdir -p "$TABLES"

* 检查并安装必要的外部包
capture which estout
if _rc {
    display "正在安装 estout 包..."
    ssc install estout, replace
}

capture which reghdfe
if _rc {
    display "正在安装 reghdfe 包..."
    ssc install reghdfe, replace
}

capture which ftools
if _rc {
    display "正在安装 ftools 包..."
    ssc install ftools, replace
}

capture which ivreg2
if _rc {
    display "正在安装 ivreg2 包..."
    ssc install ivreg2, replace
}

capture which ranktest
if _rc {
    display "正在安装 ranktest 包..."
    ssc install ranktest, replace
}

capture which collin
if _rc {
    display "正在安装 collin 包..."
    ssc install collin, replace
}

display "环境设置完成"
display "工作目录: $ROOT"
