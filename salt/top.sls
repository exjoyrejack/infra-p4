base:
  'role:web':
    - match: grain
    - roles.web

  'role:db':
    - match: grain
    - roles.db

  'role:lb':
    - match: grain
    - roles.lb
