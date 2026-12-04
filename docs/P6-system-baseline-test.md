# P6 系统基线与内部软件仓库管理实验记录

## 实验环境
- 日期：2026-12-04
- 操作系统：openEuler 22.03 LTS SP3
- SaltStack：3008.5
- 管理节点：salt-master
- Minion数量：5

## 实现内容
1. 配置内部软件仓库及GPG公钥。
2. 统一配置SSH安全策略，禁止root远程登录。
3. 使用Salt统一管理/etc/hosts。
4. 统一配置Asia/Shanghai时区及Chrony时间同步。
5. 创建ops用户并配置sudo权限。
6. 统一管理firewalld及基础SSH访问规则。

## 五节点实测结果

| 检查项目 | 实测结果 |
|---|---|
| 软件仓库目录 | /etc/infra-p4/repos.d |
| 仓库配置 | 文件存在 |
| GPG公钥 | 两个密钥文件存在 |
| SSH安全 | permitrootlogin no |
| Hosts一致性 | 五节点SHA256一致 |
| 系统时区 | Asia/Shanghai |
| Chronyd状态 | active |
| Chronyd开机自启 | enabled |
| 时间服务器 | 192.168.100.11 |
| ops用户 | 五节点均存在 |
| ops UID/GID | 1000:1000 |
| Sudoers检查 | 五节点均解析成功 |
| Firewalld状态 | running |
| 基础防火墙规则 | 允许SSH服务 |

## Hosts一致性校验

SHA256：
7780f6fdbf4d699d9c44caae6a0edd9f58fd71a6ac02d0ea9888ccd40c27416d

五台Minion校验值一致。

## 验收结论

通过SaltStack实现五台Minion的系统基线统一管理。

软件仓库配置、SSH安全、主机解析、时间同步、
用户权限及防火墙六项检查全部通过。

P6：PASS
