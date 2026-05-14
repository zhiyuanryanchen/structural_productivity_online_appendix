*==================================================
* 第4章: OP方法 - 投资作为代理变量
* 文件名: chapter04.do
* 描述: Olley-Pakes (1996) 两阶段估计
*==================================================

include "$CODE/utils/setup.do"

*--------------------------------------------------
* 1. 面板数据生成(含投资动态)
*--------------------------------------------------
clear
set obs 300                          // 300家企业

gen firm_id = _n
gen firm_fe = rnormal(0, 0.5)        // 企业固定效应

* 扩展为面板(N=300, T=6)
expand 6
bysort firm_id: gen year = _n
xtset firm_id year

* 生成初始资本
by firm_id: gen lnk = 2 + rnormal(0, 0.3) if _n==1

* 生成生产率(AR(1)过程)
by firm_id: gen omega = rnormal(0, 0.5) if _n==1
by firm_id: replace omega = 0.7*omega[_n-1] + rnormal(0, 0.3) if _n>1

* 投资动态: I_t = i(k_t, omega_t)
* 采用简单的投资规则
gen investment_rate = .
by firm_id: replace investment_rate = 0.1 + 0.3*omega + rnormal(0, 0.1)
replace investment_rate = 0 if investment_rate < 0

* 资本积累: k_{t+1} = (1-delta)*k_t + i_t
gen delta = 0.1                      // 折旧率
by firm_id: replace lnk = log((1-delta)*exp(lnk[_n-1]) + investment_rate*exp(lnk[_n-1])) if _n>1

* 劳动投入
gen lnl = 3 + 0.2*lnk + 0.3*omega + rnormal(0, 0.3)

* 产出(Cobb-Douglas)
scalar beta_k = 0.35
scalar beta_l = 0.55

gen lny = 2.0 + beta_k*lnk + beta_l*lnl + omega + rnormal(0, 0.1)

* 生成投资的对数(作为代理变量)
gen lni = log(investment_rate*exp(lnk))
replace lni = log(0.01) if investment_rate == 0  // 处理零投资

save "$DATA/chapter04_op_data.dta", replace

*--------------------------------------------------
* 2. 第一阶段: 估计劳动力系数
*--------------------------------------------------
display _newline "========================================"
display "OP方法第一阶段: 估计劳动力系数"
display "========================================"

* 多项式近似omega函数
* 假设 omega = h(k, i), 使用3阶多项式
gen lnk2 = lnk^2
gen lnk3 = lnk^3
gen lni2 = lni^2
gen lni3 = lni^3
gen lnk_lni = lnk*lni

* 非参数第一步: y = beta_l*l + g(k, i)
reg lny lnl lnk lni lnk2 lni2 lnk3 lni3 lnk_lni, robust
estimates store op_first_stage

scalar beta_l_op = _b[lnl]
display "第一阶段估计的劳动弹性: " beta_l_op

* 预测phi = beta_k*k + omega
predict phi, xb
gen omega_proxy = phi - beta_l_op*lnl

*--------------------------------------------------
* 3. 第二阶段: 估计资本系数
*--------------------------------------------------
display _newline "========================================"
display "OP方法第二阶段: 估计资本系数"
display "========================================"

* 计算omega的AR(1)预测
sort firm_id year
by firm_id: gen omega_lag = omega_proxy[_n-1]
by firm_id: gen k_lead = lnk[_n+1]

* 选择方程: 存活企业的逆米尔斯比率
* 简化版: 假设所有企业存活

* 第二阶段回归: y - beta_l*l = beta_k*k + rho*omega_lag + xi
* 使用GMM或NLLS
gen y_tilde = lny - beta_l_op*lnl

ivregress 2sls y_tilde (lnk = omega_lag lnk), robust
estimates store op_second_stage

scalar beta_k_op = _b[lnk]
display "第二阶段估计的资本弹性: " beta_k_op

*--------------------------------------------------
* 4. 计算TFP
*--------------------------------------------------
gen lntfp_op = lny - beta_k_op*lnk - beta_l_op*lnl
gen tfp_op = exp(lntfp_op)

summarize tfp_op, detail

*--------------------------------------------------
* 5. 结果比较(OLS vs OP)
*--------------------------------------------------
display _newline "========================================"
display "OLS vs OP方法比较"
display "========================================"

reg lny lnk lnl, robust
estimates store ols_simple

esttab ols_simple op_first_stage op_second_stage using "$TABLES/chapter04_op_comparison.csv", ///
    replace ///
    b(%9.4f) se(%9.4f) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    title("表4.1 OLS与OP方法比较")

display _newline "真实参数: beta_k=0.35, beta_l=0.55"
display "OLS估计: beta_k=" _b[lnk] ", beta_l=" _b[lnl]
display "OP估计: beta_k=" beta_k_op ", beta_l=" beta_l_op

*--------------------------------------------------
* 6. 保存结果
*--------------------------------------------------
preserve
collapse (mean) tfp_op, by(firm_id)
save "$OUTPUT/chapter04_tfp_op.dta", replace
restore

display _newline "========================================"
display "第4章代码运行完成"
display "========================================"
