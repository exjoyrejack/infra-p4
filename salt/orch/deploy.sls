deploy-db:
  salt.state:
    - tgt: salt-db01
    - highstate: True
    - expect_minions: True
    - timeout: 180

check-db:
  salt.function:
    - name: cmd.run
    - kwarg:
        shell: /bin/bash
        python_shell: True
        raise_err: True
    - tgt: salt-db01
    - expect_minions: True
    - arg:
      - 'mysql -N -e "SELECT 1;"'
    - require:
      - salt: deploy-db

deploy-lb:
  salt.state:
    - tgt: salt-lb01
    - highstate: True
    - expect_minions: True
    - timeout: 180
    - require:
      - salt: check-db

check-backends:
  cmd.run:
    - shell: /bin/bash
    - name: |
        set -e
        curl -fsS --max-time 5 http://192.168.100.31:8008/ >/dev/null
        curl -fsS --max-time 5 http://192.168.100.32:8009/ >/dev/null
        curl -fsS --max-time 5 http://192.168.100.33:9000/ >/dev/null
        curl -fsS --max-time 5 http://192.168.100.21/ >/dev/null
    - require:
      - salt: deploy-lb

{% for node, address in [
    ('salt-web01', '192.168.100.31:8008'),
    ('salt-web02', '192.168.100.32:8009'),
    ('salt-web03', '192.168.100.33:9000')
] %}
deploy-{{ node }}:
  salt.state:
    - tgt: {{ node }}
    - highstate: True
    - expect_minions: True
    - timeout: 180
    - require:
{% if loop.first %}
      - cmd: check-backends
{% else %}
      - cmd: check-salt-web0{{ loop.index - 1 }}
{% endif %}

restart-{{ node }}:
  salt.function:
    - name: cmd.run
    - kwarg:
        shell: /bin/bash
        python_shell: True
        raise_err: True
    - tgt: {{ node }}
    - expect_minions: True
    - arg:
      - 'nginx -t && systemctl restart nginx && systemctl is-active nginx'
    - require:
      - salt: deploy-{{ node }}

check-{{ node }}:
  cmd.run:
    - shell: /bin/bash
    - name: |
        set -e
        curl -fsS --max-time 5 http://{{ address }}/ >/dev/null
        curl -fsS --max-time 5 http://192.168.100.21/ >/dev/null
        echo "{{ node }} health check PASS"
    - require:
      - salt: restart-{{ node }}

{% endfor %}
