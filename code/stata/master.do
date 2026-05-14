*==================================================
* 主运行脚本
* 文件名: master.do
* 描述: 顺序运行所有章节代码
*==================================================

include "$CODE/utils/setup.do"

display "========================================"
display "开始运行全书Stata代码"
display "开始时间: " c(current_date) " " c(current_time)
display "========================================"

local chapters "01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17"

foreach ch of local chapters {
    display _newline "========================================"
    display "运行第`ch'章..."
    display "========================================"

    capture noisily do "$CODE/chapter`ch'.do"

    if _rc {
        display "ERROR: 第`ch'章运行失败 (错误码: " _rc ")"
    }
    else {
        display "第`ch'章运行完成"
    }
}

display _newline "========================================"
display "全书代码运行完毕"
display "结束时间: " c(current_date) " " c(current_time)
display "========================================"
