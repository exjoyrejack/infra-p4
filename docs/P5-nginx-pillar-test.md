# P5 Nginx差异化部署实验记录

## 实验环境
- 日期：2026-12-04
- 管理工具：SaltStack 3008.5
- 操作系统：openEuler 22.03 LTS SP3

## 实现方式
- 使用节点级Pillar定义不同Web节点参数。
- 使用Jinja模板生成Nginx配置文件。
- 使用Jinja模板生成HTML网页。
- 使用Grains获取节点名称。
- 使用Salt State管理软件包、目录、防火墙及服务。

## 节点配置及验收结果

| 节点 | 监听端口 | 网站标题 |
|---|---|---|
| Web01 | 8008 | SaltStack Web01 |
| Web02 | 8009 | SaltStack Web02 |
| Web03 | 9000 | SaltStack Web03 |

## 实测结果
- 三个节点Pillar配置获取成功。
- 三个节点网站均可正常访问。
- HTML标题与H1标题均与对应Pillar一致。
- 节点名称、监听端口及站点目录由模板动态生成。
- 差异化部署验证通过。

## 验收结论
成功利用SaltStack Pillar与Jinja实现
多节点Nginx差异化配置及网站自动部署。

P5：PASS
