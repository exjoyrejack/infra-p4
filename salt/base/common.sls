include:
  - base.yum
  - base.ssh

baseline-hosts:
  file.managed:
    - name: /etc/hosts
    - source: salt://base/files/hosts
    - user: root
    - group: root
    - mode: '0644'
    - backup: minion

baseline-timezone:
  timezone.system:
    - name: Asia/Shanghai
    - utc: True

baseline-ops-user:
  user.present:
    - name: ops
    - home: /home/ops
    - shell: /bin/bash
    - createhome: True
    - remove_groups: False

baseline-sudo-package:
  pkg.installed:
    - name: sudo
    - require:
      - sls: base.yum

baseline-ops-sudo:
  file.managed:
    - name: /etc/sudoers.d/infra-p4-ops
    - contents: |
        ops ALL=(ALL) ALL
    - user: root
    - group: root
    - mode: '0440'
    - check_cmd: /usr/sbin/visudo -c -f
    - require:
      - user: baseline-ops-user
      - pkg: baseline-sudo-package

baseline-firewall-package:
  pkg.installed:
    - name: firewalld
    - require:
      - sls: base.yum

baseline-firewall-service:
  service.running:
    - name: firewalld
    - enable: True
    - require:
      - pkg: baseline-firewall-package

baseline-firewall-zone:
  firewalld.present:
    - name: public
    - services:
      - ssh
    - prune_services: False
    - prune_ports: False
    - prune_rich_rules: False
    - require:
      - service: baseline-firewall-service
