*==================================================
* 第2章: 内生性识别与策略
* 文件名: chapter02.do
* 描述: 工具变量(IV)与2SLS估计
*==================================================

include "$CODE/utils/setup.do"

*--------------------------------------------------
* 1. 生成模拟数据(含内生性问题)
*--------------------------------------------------
clear
set obs 1000

* 企业标识
gen firm_id = _n
gen year = 1

* 生成生产率冲击(同时影响投入和产出)
gen omega = rnormal(0, 0.5)

* 生成工具变量(外生冲击)
gen z1 = rnormal(0, 1)         // 投资税收优惠(工具变量1)
gen z2 = rnormal(0, 1)         // 能源价格冲击(工具变量2)

* 生成投入(受生产率冲击影响 - 内生性来源)
* k = pi_0 + pi_1*z + pi_2*omega + v
gen lnk = 2 + 0.8*z1 + 0.5*omega + rnormal(0, 0.3)
gen lnl = 3 + 0.6*z2 + 0.4*omega + rnormal(0, 0.3)

* 生成产出(含生产率冲击)
* y = beta_0 + beta_k*k + beta_l*l + omega + epsilon
scalar beta_0 = 2.0
scalar beta_k = 0.35
scalar beta_l = 0.55

gen lny = beta_0 + beta_k*lnk + beta_l*lnl + omega + rnormal(0, 0.2)

save "$DATA/chapter02_endogeneity.dta", replace

*--------------------------------------------------
* 2. 内生性问题诊断:OLS估计
*--------------------------------------------------
display _newline "========================================"
display "步骤1: OLS估计(存在内生性偏误)"
display "========================================"

reg lny lnk lnl, robust
estimates store ols_biased

* 检查OLS残差与投入的相关性(内生性检验)
predict u_ols, residual
reg u_ols lnk lnl, noconstant
test lnk = lnl = 0
display "内生性检验p值: " r(p)

*--------------------------------------------------
* 3. 工具变量相关性检验(第一阶段)
*--------------------------------------------------
display _newline "========================================"
display "步骤2: 第一阶段回归(工具变量相关性)"
display "========================================"

* 第一阶段: k 对工具变量回归
reg lnk z1 z2, robust
predict k_hat, xb
test z1 = z2 = 0
display "第一阶段F统计量: " r(F)

* 弱工具变量检验
ivreg2 lny (lnk = z1 z2) lnl, robust first

*--------------------------------------------------
* 4. 2SLS估计
*------------------------------------------------==
display _newline "========================================"
display "步骤3: 2SLS估计"
display "========================================"

ivregress 2sls lny (lnk = z1 z2) lnl, robust
estimates store iv_2sls

* 过度识别检验(当工具变量多于内生变量时)
ivregress 2sls lny (lnk = z1 z2) lnl, robust vce(robust)
ivregress 2sls lny (lnk = z1 z2) lnl, robust gmm
estimates store iv_gmm

*--------------------------------------------------
* 5. 结果比较
*--------------------------------------------------
display _newline "========================================"
display "结果比较: OLS vs 2SLS"
display "========================================"

esttab ols_biased iv_2sls iv_gmm using "$TABLES/chapter02_comparison.csv", ///
    replace ///
    b(%9.4f) se(%9.4f) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    scalars("F第一阶段F统计量" "Sargan过度识别检验") ///
    title("表2.1 OLS与IV估计结果比较")

* 显示偏误方向
display _newline "========================================"
display "偏误分析"
display "========================================"
display "真实参数值:"
display "  beta_k = 0.35, beta_l = 0.55"
display _newline "OLS偏误(由于投入与omega正相关):"
display "  OLS beta_k = " _b[lnk] "(高估)"
display "  OLS beta_l = " _b[lnl] "(高估)"

display _newline "========================================"
display "第2章代码运行完成"
display "========================================"
