# P10 业务服务一键重建测试

## 实验环境

- 日期：2026-12-04
- 测试节点：salt-web01.lab.local
- IP：192.168.100.31
- Nginx端口：8008

## 故障注入

1. 记录正常运行状态及文件SHA256。
2. 停止Nginx服务。
3. 卸载Nginx及相关软件包，共7个。
4. 删除/etc/nginx/conf.d/infra-p4.conf。
5. 验证网站无法访问，返回Connection refused。

## 自动重建

执行唯一恢复命令：

sudo salt -t 180 'salt-web01' state.apply --state-output=changes

未手动安装软件或恢复业务配置文件。

## 实测结果

- 完整重建命令耗时：4.237秒
- Highstate内部耗时：2.721秒
- 成功状态：29
- 变更状态：4
- 失败状态：0
- Nginx服务：active
- 开机自启：enabled
- Nginx语法检查：通过
- 重建前后文件SHA256：完全一致
- 网站访问：恢复正常

## 幂等性复验

- 成功状态：29
- 变更状态：0
- 失败状态：0
- 执行耗时：1.305秒

## 验收结论

通过Salt Highstate实现业务服务一键重建，
恢复软件包、业务配置及服务运行状态。
重建前后配置一致，幂等性验证通过。

P10：PASS
