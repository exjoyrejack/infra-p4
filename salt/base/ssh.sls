include:
  - base.yum

baseline-ssh-package:
  pkg.installed:
    - name: openssh-server
    - require:
      - sls: base.yum

baseline-ssh-security:
  file.blockreplace:
    - name: /etc/ssh/sshd_config
    - marker_start: '# BEGIN INFRA-P4 SSH SECURITY'
    - marker_end: '# END INFRA-P4 SSH SECURITY'
    - content: |
        PermitRootLogin no
    - prepend_if_not_found: True
    - backup: '.infra-p4.bak'
    - require:
      - pkg: baseline-ssh-package

baseline-ssh-config-test:
  cmd.run:
    - name: /usr/sbin/sshd -t
    - onchanges:
      - file: baseline-ssh-security

baseline-ssh-service:
  service.running:
    - name: sshd
    - enable: True
    - reload: True
    - require:
      - cmd: baseline-ssh-config-test
    - watch:
      - file: baseline-ssh-security
