# Step 6: Playbook 심화

## 이 폴더의 파일

```
06_playbook_advanced/
├── README.md                          # 이 문서
├── ansible.cfg
├── inventory/
│   ├── hosts.ini
│   ├── group_vars/
│   │   ├── all.yml                    # 전체 공통 변수
│   │   └── webservers.yml             # 웹서버 그룹 변수
│   └── host_vars/
│       └── web1.yml                   # web1 전용 변수
├── templates/
│   ├── nginx.conf.j2                  # Nginx 설정 템플릿
│   └── motd.j2                        # MOTD 템플릿
└── playbooks/
    ├── 01_variables.yml               # 변수 사용
    ├── 02_conditions.yml              # 조건문
    ├── 03_loops.yml                   # 반복문
    ├── 04_handlers.yml                # 핸들러
    ├── 05_templates.yml               # 템플릿
    └── 06_tags.yml                    # 태그
```

---

## 1. Variables (변수)

### 변수 정의 방법

```yaml
# 방법 1: Playbook 내 vars
- hosts: all
  vars:
    app_name: myapp
    app_port: 8080

# 방법 2: group_vars/all.yml (모든 호스트)
# 방법 3: group_vars/webservers.yml (특정 그룹)
# 방법 4: host_vars/web1.yml (특정 호스트)
# 방법 5: 명령줄 -e 옵션
#   ansible-playbook play.yml -e "app_port=9090"
```

### 변수 우선순위 (낮→높)

1. `group_vars/all.yml`
2. `group_vars/<그룹명>.yml`
3. `host_vars/<호스트명>.yml`
4. Playbook `vars:`
5. 명령줄 `-e` (가장 높음)

---

## 2. Facts (시스템 정보)

Ansible이 자동 수집하는 시스템 정보입니다:

```yaml
# 자주 쓰는 Facts (ansible_facts[] 형식 사용)
ansible_facts["hostname"]              # 호스트명
ansible_facts["distribution"]          # OS 이름 (Ubuntu)
ansible_facts["distribution_version"]  # OS 버전 (22.04)
ansible_facts["os_family"]             # OS 계열 (Debian)
ansible_facts["default_ipv4"]["address"]  # IP 주소
ansible_facts["memtotal_mb"]           # 전체 메모리
ansible_facts["processor_cores"]       # CPU 코어 수
```

---

## 3. 조건문 (when)

```yaml
tasks:
  # OS별 패키지 매니저 분기
  - name: Ubuntu에서 패키지 설치
    apt:
      name: nginx
    when: ansible_facts['os_family'] == "Debian"

  - name: CentOS에서 패키지 설치
    yum:
      name: nginx
    when: ansible_facts['os_family'] == "RedHat"

  # 변수 조건
  - name: 프로덕션에서만 실행
    debug:
      msg: "프로덕션 배포 중..."
    when: env == "production"

  # 복합 조건
  - name: Ubuntu 22.04에서만 실행
    debug:
      msg: "Ubuntu 22.04 감지"
    when:
      - ansible_facts['distribution'] == "Ubuntu"
      - ansible_facts['distribution_version'] == "22.04"
```

---

## 4. 반복문 (loop)

```yaml
tasks:
  # 기본 loop
  - name: 여러 패키지 설치
    apt:
      name: "{{ item }}"
      state: present
    loop:
      - nginx
      - vim
      - htop

  # 딕셔너리 loop
  - name: 여러 사용자 생성
    user:
      name: "{{ item.name }}"
      uid: "{{ item.uid }}"
      groups: "{{ item.groups }}"
    loop:
      - { name: deploy, uid: 1001, groups: sudo }
      - { name: monitor, uid: 1002, groups: users }

  # 인덱스 포함 loop
  - name: 번호 매기기
    debug:
      msg: "{{ idx + 1 }}번째: {{ item }}"
    loop: ["web", "db", "cache"]
    loop_control:
      index_var: idx
```

---

## 5. Handlers (핸들러)

설정 변경 시에만 서비스를 재시작하는 패턴:

```yaml
tasks:
  - name: Nginx 설정 파일 배포
    template:
      src: nginx.conf.j2
      dest: /etc/nginx/nginx.conf
    notify: Restart Nginx       # 변경 시에만 핸들러 호출

handlers:
  - name: Restart Nginx
    service:
      name: nginx
      state: restarted
```

> 핸들러는 모든 tasks가 완료된 후 한 번만 실행됩니다.

---

## 6. Templates (Jinja2 템플릿)

변수를 포함한 설정 파일을 동적으로 생성합니다:

### 템플릿 파일 (templates/motd.j2)

```jinja2
========================================
  호스트: {{ ansible_facts["hostname"] }}
  OS: {{ ansible_facts["distribution"] }} {{ ansible_facts["distribution_version"] }}
  IP: {{ ansible_facts["default_ipv4"]["address"] | default('N/A') }}
  역할: {{ server_role | default('general') }}
  관리자: Ansible
========================================
```

### Playbook에서 사용

```yaml
- name: MOTD 템플릿 배포
  template:
    src: ../templates/motd.j2
    dest: /etc/motd
    owner: root
    mode: '0644'
```

---

## 7. Tags (태그)

특정 작업만 선택 실행:

```yaml
tasks:
  - name: 패키지 설치
    apt:
      name: nginx
    tags: [install, nginx]

  - name: 설정 배포
    template:
      src: nginx.conf.j2
      dest: /etc/nginx/nginx.conf
    tags: [config, nginx]

  - name: 서비스 시작
    service:
      name: nginx
      state: started
    tags: [service, nginx]
```

```bash
# 특정 태그만 실행
ansible-playbook play.yml --tags "config"

# 특정 태그 제외
ansible-playbook play.yml --skip-tags "install"

# 태그 목록 확인
ansible-playbook play.yml --list-tags
```

---

## 실습

```bash
cd 06_playbook_advanced

# 변수 실습
ansible-playbook playbooks/01_variables.yml

# 조건문 실습
ansible-playbook playbooks/02_conditions.yml

# 반복문 실습
ansible-playbook playbooks/03_loops.yml

# 핸들러 실습
ansible-playbook playbooks/04_handlers.yml

# 템플릿 실습
ansible-playbook playbooks/05_templates.yml

# 태그 실습
ansible-playbook playbooks/06_tags.yml --tags "info"
```

---

## 다음 단계

👉 [Step 7: Roles와 Galaxy](../07_roles/)로 이동
