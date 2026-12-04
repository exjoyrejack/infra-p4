nginx-package:
  pkg.installed:
    - name: nginx

selinux-tools-package:
  pkg.installed:
    - name: policycoreutils-python-utils

nginx-site-directory:
  file.directory:
    - name: {{ pillar['nginx']['site_root'] }}
    - user: nginx
    - group: nginx
    - mode: '0755'
    - makedirs: True
    - require:
      - pkg: nginx-package

nginx-site-config:
  file.managed:
    - name: /etc/nginx/conf.d/infra-p4.conf
    - source: salt://roles/files/infra-p4.conf.jinja
    - template: jinja
    - user: root
    - group: root
    - mode: '0644'
    - require:
      - pkg: nginx-package

nginx-site-index:
  file.managed:
    - name: {{ pillar['nginx']['site_root'] }}/index.html
    - source: salt://roles/files/index.html.jinja
    - template: jinja
    - user: nginx
    - group: nginx
    - mode: '0644'
    - require:
      - file: nginx-site-directory

nginx-site-context:
  cmd.run:
    - name: restorecon -RF {{ pillar['nginx']['site_root'] }}
    - require:
      - pkg: selinux-tools-package
    - onchanges:
      - file: nginx-site-directory
      - file: nginx-site-index

nginx-site-firewall:
  firewalld.present:
    - name: public
    - prune_services: False
    - prune_ports: False
    - prune_rich_rules: False
    - rich_rules:
      - 'rule family="ipv4" source address="192.168.100.0/24" port port="{{ pillar["nginx"]["listen_port"] }}" protocol="tcp" accept'

nginx-config-test:
  cmd.run:
    - name: nginx -t
    - onchanges:
      - file: nginx-site-config

nginx-service:
  service.running:
    - name: nginx
    - enable: True
    - reload: True
    - require:
      - pkg: nginx-package
      - cmd: nginx-config-test
      - cmd: nginx-site-context
      - firewalld: nginx-site-firewall
      - file: nginx-site-index
    - watch:
      - file: nginx-site-config
