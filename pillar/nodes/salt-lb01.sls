loadbalancer:
  listen_port: 80
  server_name: "192.168.100.21 salt-lb01.lab.local salt-lb01"
  backends:
    - 192.168.100.31:8008
    - 192.168.100.32:8009
    - 192.168.100.33:9000
