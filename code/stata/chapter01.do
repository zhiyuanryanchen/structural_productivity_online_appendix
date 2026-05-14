*==================================================
* 第1章: 生产函数 - 基准模型与结构性解释
* 文件名: chapter01.do
* 描述: Cobb-Douglas生产函数OLS估计与TFP计算
*==================================================

include "$CODE/utils/setup.do"

*--------------------------------------------------
* 1. 生成模拟数据
*--------------------------------------------------
clear
set obs 1000

* 企业标识
gen firm_id = _n

* 生成生产率冲击(不可观测)
gen omega = rnormal(0, 0.5)

* 生成投入变量(对数形式)
gen lnk = rnormal(2, 0.8)      // log(资本)
gen lnl = rnormal(3, 0.5)      // log(劳动)

* 生成Cobb-Douglas产出(对数形式)
* y = beta_0 + beta_k*k + beta_l*l + omega + epsilon
scalar beta_0 = 2.0
scalar beta_k = 0.35
scalar beta_l = 0.55

gen lny = beta_0 + beta_k*lnk + beta_l*lnl + omega + rnormal(0, 0.2)

* 转换为水平值
gen y = exp(lny)
gen k = exp(lnk)
gen l = exp(lnl)

* 保存模拟数据
save "$DATA/chapter01_simulation.dta", replace

*--------------------------------------------------
* 2. OLS估计Cobb-Douglas生产函数
*--------------------------------------------------

* 对数线性回归(标准OLS)
reg lny lnk lnl, robust
estimates store ols_cobb_douglas

* 输出结果
display _newline "========================================"
display "Cobb-Douglas生产函数OLS估计结果"
display "========================================"

* 计算并显示弹性系数
display _newline "产出弹性:"
display "资本弹性(beta_k): " _b[lnk]
display "劳动弹性(beta_l): " _b[lnl]
display "规模报酬(RTS): " _b[lnk] + _b[lnl]

*--------------------------------------------------
* 3. 计算TFP
*--------------------------------------------------

* 方法1: 残差法(OLS残差)
predict lny_hat, xb
predict residual, residual
gen lntfp_ols = residual
gen tfp_ols = exp(lntfp_ols)

* 方法2: 索洛余值法
gen lntfp_solow = lny - (_b[lnk]*lnk + _b[lnl]*lnl)
gen tfp_solow = exp(lntfp_solow)

* TFP描述统计
display _newline "========================================"
display "TFP描述统计"
display "========================================"
summarize tfp_ols tfp_solow, detail

*--------------------------------------------------
* 4. 结果输出到表格
*--------------------------------------------------
esttab ols_cobb_douglas using "$TABLES/chapter01_ols_results.csv", ///
    replace ///
    b(%9.4f) se(%9.4f) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    r2 ar2 N ///
    title("表1.1 Cobb-Douglas生产函数OLS估计")

*--------------------------------------------------
* 5. TFP分布可视化数据
*--------------------------------------------------
preserve
collapse (mean) tfp_ols tfp_solow, by(firm_id)
save "$OUTPUT/chapter01_tfp_distribution.dta", replace
restore

display _newline "========================================"
display "第1章代码运行完成"
display "输出文件:"
display "  - $DATA/chapter01_simulation.dta"
display "  - $TABLES/chapter01_ols_results.csv"
display "  - $OUTPUT/chapter01_tfp_distribution.dta"
display "========================================"
