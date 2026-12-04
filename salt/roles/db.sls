mysql-server-package:
  pkg.installed:
    - name: mysql-server

mysql-data-directory:
  file.directory:
    - name: {{ pillar['mysql']['data_dir'] }}
    - user: mysql
    - group: mysql
    - mode: '{{ pillar["mysql"]["data_mode"] }}'
    - require:
      - pkg: mysql-server-package

mysql-server-config:
  file.managed:
    - name: /etc/my.cnf.d/infra-p4.cnf
    - source: salt://roles/files/infra-p4-mysql.cnf.jinja
    - template: jinja
    - user: root
    - group: root
    - mode: '0644'
    - require:
      - pkg: mysql-server-package

mysql-config-test:
  cmd.run:
    - name: mysqld --validate-config
    - runas: mysql
    - require:
      - file: mysql-data-directory
    - onchanges:
      - file: mysql-server-config

mysql-server-service:
  service.running:
    - name: mysqld
    - enable: True
    - require:
      - pkg: mysql-server-package
      - file: mysql-data-directory
      - cmd: mysql-config-test
    - watch:
      - file: mysql-server-config
