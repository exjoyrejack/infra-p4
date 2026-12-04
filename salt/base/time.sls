include:
  - base.yum

baseline-chrony-package:
  pkg.installed:
    - name: chrony
    - require:
      - sls: base.yum

baseline-chrony-config:
  file.managed:
    - name: /etc/chrony.conf
    - source: salt://base/files/chrony.conf
    - user: root
    - group: root
    - mode: '0644'
    - require:
      - pkg: baseline-chrony-package

baseline-chrony-service:
  service.running:
    - name: chronyd
    - enable: True
    - watch:
      - file: baseline-chrony-config
