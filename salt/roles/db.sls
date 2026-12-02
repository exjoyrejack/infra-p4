mysql-server-package:
  pkg.installed:
    - name: mysql-server

mysql-server-service:
  service.running:
    - name: mysqld
    - enable: True
    - require:
      - pkg: mysql-server-package
