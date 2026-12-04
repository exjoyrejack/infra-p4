infra-yum-repo-directory:
  file.directory:
    - name: /etc/infra-p4/repos.d
    - user: root
    - group: root
    - mode: '0755'
    - makedirs: True

infra-yum-openeuler-key:
  file.managed:
    - name: /etc/pki/rpm-gpg/INFRA-P4-openEuler
    - source: salt://base/files/RPM-GPG-KEY-openEuler
    - mode: '0644'

infra-yum-salt-key:
  file.managed:
    - name: /etc/pki/rpm-gpg/INFRA-P4-SaltProject
    - source: salt://base/files/RPM-GPG-KEY-SaltProject
    - mode: '0644'

infra-yum-repo:
  file.managed:
    - name: /etc/infra-p4/repos.d/infra-p4.repo
    - source: salt://base/files/infra-p4.repo
    - user: root
    - group: root
    - mode: '0644'
    - require:
      - file: infra-yum-repo-directory
      - file: infra-yum-openeuler-key
      - file: infra-yum-salt-key

infra-yum-offline-mode:
  ini.options_present:
    - name: /etc/dnf/dnf.conf
    - sections:
        main:
          reposdir: /etc/infra-p4/repos.d
    - strict: False
    - require:
      - file: infra-yum-repo
