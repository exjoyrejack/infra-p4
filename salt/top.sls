base:
  '*':
    - base.common
    - base.time

  'role:web':
    - match: grain
    - roles.web

  'role:db':
    - match: grain
    - roles.db

  'role:lb':
    - match: grain
    - roles.lb
