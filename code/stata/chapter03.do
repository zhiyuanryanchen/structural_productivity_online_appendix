*==================================================
* 第3章: 工具变量、固定效应与要素份额
* 文件名: chapter03.do
* 描述: 固定效应模型与要素份额估计
*==================================================

include "$CODE/utils/setup.do"

*--------------------------------------------------
* 1. 面板数据生成
*--------------------------------------------------
clear
set obs 500                          // 500家企业

gen firm_id = _n

* 生成企业固定效应(不随时间变化)
gen firm_fe = rnormal(0, 0.8)

* 生成行业类别
gen industry = ceil(_n/100)

* 扩展为面板(N=500, T=6)
expand 6
bysort firm_id: gen year = _n

* 时间趋势
gen time_trend = year - 1

* 生成投入和产出(对数)
gen lnk = rnormal(2, 0.5) + 0.1*time_trend + firm_fe*0.3
gen lnl = rnormal(3, 0.4) + 0.05*time_trend + firm_fe*0.2

* 时变生产率冲击
gen omega = rnormal(0, 0.4) + firm_fe

* 产出(含企业固定效应)
scalar beta_k = 0.35
scalar beta_l = 0.55

gen lny = 2.0 + beta_k*lnk + beta_l*lnl + omega + rnormal(0, 0.15)

* 设置面板格式
xtset firm_id year

save "$DATA/chapter03_panel.dta", replace

*--------------------------------------------------
* 2. 混合OLS(忽略固定效应)
*--------------------------------------------------
display _newline "========================================"
display "步骤1: 混合OLS(忽略企业固定效应)"
display "========================================"

reg lny lnk lnl, robust cluster(firm_id)
estimates store pooled_ols

*--------------------------------------------------
* 3. 固定效应模型(组内估计)
*--------------------------------------------------
display _newline "========================================"
display "步骤2: 固定效应模型(Within Estimator)"
display "========================================"

xtreg lny lnk lnl, fe robust
estimates store fe_model

* 提取企业固定效应(作为TFP的估计)
predict firm_tfp, u
summarize firm_tfp, detail

*--------------------------------------------------
* 4. 一阶差分估计
*--------------------------------------------------
display _newline "========================================"
display "步骤3: 一阶差分估计"
display "========================================"

* 手动一阶差分
sort firm_id year
by firm_id: gen d_lny = lny - lny[_n-1]
by firm_id: gen d_lnk = lnk - lnk[_n-1]
by firm_id: gen d_lnl = lnl - lnl[_n-1]

* 一阶差分回归(去除固定效应)
reg d_lny d_lnk d_lnl if year > 1, robust cluster(firm_id)
estimates store fd_model

*--------------------------------------------------
* 5. 要素份额计算
*--------------------------------------------------
display _newline "========================================"
display "步骤4: 要素份额计算"
display "========================================"

* 生成水平值
gen y = exp(lny)
gen k = exp(lnk)
gen l = exp(lnl)

* 假设的工资和资本成本(模拟)
gen wage = 5 + rnormal(0, 0.5)
gen rental_rate = 0.1 + rnormal(0, 0.02)

* 要素支出
gen labor_cost = wage*l
gen capital_cost = rental_rate*k

* 要素份额
gen labor_share = labor_cost / y
gen capital_share = capital_cost / y

* 描述统计
display _newline "要素份额描述统计:"
summarize labor_share capital_share

* 份额一致性检验(应接近OLS弹性)
display _newline "劳动份额均值 vs OLS beta_l:"
display "劳动份额均值: " r(mean)
display "OLS beta_l: " _b[lnl]

*--------------------------------------------------
* 6. 结果输出
*--------------------------------------------------
esttab pooled_ols fe_model fd_model using "$TABLES/chapter03_fe_comparison.csv", ///
    replace ///
    b(%9.4f) se(%9.4f) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    scalars("r2 R方" "N_clust 企业数") ///
    title("表3.1 混合OLS、固定效应与一阶差分比较")

* 保存固定效应估计
collapse (mean) firm_tfp, by(firm_id industry)
save "$OUTPUT/chapter03_firm_fe.dta", replace

display _newline "========================================"
display "第3章代码运行完成"
display "========================================"
