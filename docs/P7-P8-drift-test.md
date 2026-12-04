# P7/P8 配置漂移检测与自动修复

## 实验环境

- 日期：2026-12-04
- 控制节点：salt-master.lab.local
- 测试节点：salt-web01
- 基线版本：57b014c
- 测试文件：/etc/hosts

## P7 漂移检测方法

向 Web01 的 hosts 文件追加测试记录：
192.0.2.99 drift-test.invalid # P7-DRIFT

执行：
salt '*' state.apply base.common test=True

检测过程与文件差异以现场截图为准。

## P8 自动修复方法

执行：
salt '*' state.apply base.common

修复后比较四台 Minion 与标准文件的 SHA256，
并再次执行干跑检测。

## 最终实测结果

验证时间：2026-12-04 09:25:06 CST

- 四台 Minion 文件 SHA256 完全一致。
- 与 Master 状态库标准文件一致。
- 成功状态数：68
- 失败状态数：0
- 剩余漂移：0

标准 SHA256：
a0f66dd3141a47e715cf435f35d3705c367890692fd96d69d980fc13676a45de
