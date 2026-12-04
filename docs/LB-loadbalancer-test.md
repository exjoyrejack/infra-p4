# LB01 负载均衡及故障转移测试

## 实验环境

- 日期：2026-12-04
- 负载均衡节点：192.168.100.21:80
- Web01：192.168.100.31:8008
- Web02：192.168.100.32:8009
- Web03：192.168.100.33:9000

## 实现方式

- Salt State管理软件包、配置及服务。
- Pillar管理后端节点列表。
- Jinja生成Nginx反向代理配置。
- Round Robin轮询算法。
- SELinux保持Enforcing。
- 防火墙仅允许实训内网访问80端口。
- 后端故障判定周期为10秒。

## 正常运行测试

- 请求次数：9
- 成功次数：9
- Web01：3次
- Web02：3次
- Web03：3次

## 幂等性测试

- 成功状态：27
- 变更状态：0
- 失败状态：0
- 执行耗时：1.394秒

## 故障演练

故障现象：
停止Web02的Nginx服务后，直接访问返回Connection refused。

故障诊断：
Salt service.status返回False。

故障期间：
- 请求次数：9
- 成功次数：9
- Web01：4次
- Web02：0次
- Web03：5次

恢复命令：
sudo salt 'salt-web02' state.apply --state-output=changes

恢复结果：
- 完整命令耗时：2.846秒
- Highstate内部耗时：1.411秒
- 成功状态：29
- 变更状态：1
- 失败状态：0

恢复后请求分布：
- Web01：4次
- Web02：2次
- Web03：3次
- 成功请求：9/9

## 部署异常及处理

初次Dry Run因缺少SELinux工具依赖而失败。
通过Salt安装policycoreutils-python-utils，
并在软件包状态中添加reload_modules: True。
再次Dry Run通过，正式部署后功能正常。

## 验收结论

三节点负载均衡、后端故障转移、
服务自动恢复及幂等性测试全部通过。

本测试仅验证后端服务故障，
不代表LB节点自身具备高可用能力。
