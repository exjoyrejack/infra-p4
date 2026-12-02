lb-nginx-package:
  pkg.installed:
    - name: nginx

lb-nginx-service:
  service.running:
    - name: nginx
    - enable: True
    - require:
      - pkg: lb-nginx-package
