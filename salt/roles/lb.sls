lb-nginx-package:
  pkg.installed:
    - name: nginx

lb-selinux-tools:
  pkg.installed:
    - name: policycoreutils-python-utils
    - reload_modules: True

lb-selinux-network:
  selinux.boolean:
    - name: httpd_can_network_connect
    - value: True
    - persist: True
    - require:
      - pkg: lb-selinux-tools

lb-nginx-config:
  file.managed:
    - name: /etc/nginx/conf.d/infra-p4-lb.conf
    - source: salt://roles/files/infra-p4-lb.conf.jinja
    - template: jinja
    - user: root
    - group: root
    - mode: '0644'
    - require:
      - pkg: lb-nginx-package

lb-nginx-firewall:
  firewalld.present:
    - name: public
    - prune_services: False
    - prune_ports: False
    - prune_rich_rules: False
    - rich_rules:
      - 'rule family="ipv4" source address="192.168.100.0/24" port port="{{ pillar["loadbalancer"]["listen_port"] }}" protocol="tcp" accept'

lb-nginx-config-test:
  cmd.run:
    - name: nginx -t
    - onchanges:
      - file: lb-nginx-config

lb-nginx-service:
  service.running:
    - name: nginx
    - enable: True
    - reload: True
    - require:
      - pkg: lb-nginx-package
      - selinux: lb-selinux-network
      - firewalld: lb-nginx-firewall
      - cmd: lb-nginx-config-test
    - watch:
      - file: lb-nginx-config
