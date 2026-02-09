# Step 5: Playbook 기초

## 이 폴더의 파일

```
05_playbook_basics/
├── README.md                  # 이 문서
├── ansible.cfg                # Ansible 설정
├── inventory/
│   └── hosts.ini              # Inventory
└── playbooks/
    ├── 01_ping.yml            # 연결 테스트
    ├── 02_system_info.yml     # 시스템 정보 수집
    └── 03_install_packages.yml # 패키지 설치
```

> ⚠️ [Step 3](../03_practice_environment/)의 Docker 환경이 실행 중이어야 합니다.

---

## Playbook이란?

Playbook은 Ansible의 **작업 지시서**입니다. YAML 형식으로 어떤 호스트에 어떤 작업을 수행할지 정의합니다.

### 구조

```
Playbook (.yml 파일)
  └── Play (하나의 작업 블록)
       ├── name: 작업 블록 이름
       ├── hosts: 대상 호스트/그룹
       ├── become: sudo 사용 여부
       ├── vars: 변수 정의
       └── tasks: 실행할 작업 목록
            ├── Task 1 (모듈 호출)
            ├── Task 2
            └── Task 3
```

### YAML 기본 문법

```yaml
---                          # YAML 문서 시작
# 주석

# Key-Value
name: My Playbook
hosts: all

# 리스트
packages:
  - nginx
  - vim
  - curl

# 딕셔너리
user:
  name: deploy
  uid: 1001
  shell: /bin/bash

# 여러 줄 문자열
message: |
  첫 번째 줄
  두 번째 줄

# 불리언
become: yes    # yes/no, true/false, True/False 모두 가능
```

---

## 실습 1: 연결 테스트

파일: `playbooks/01_ping.yml`

```yaml
---
- name: 연결 테스트 Playbook
  hosts: all
  gather_facts: no

  tasks:
    - name: ping 테스트
      ansible.builtin.ping:

    - name: 연결 성공 메시지
      ansible.builtin.debug:
        msg: "{{ inventory_hostname }} 연결 성공!"
```

### 실행

```bash
cd 05_playbook_basics

# Playbook 실행
ansible-playbook playbooks/01_ping.yml

# 상세 출력 (-v, -vv, -vvv)
ansible-playbook playbooks/01_ping.yml -v

# 시뮬레이션 (실제 변경 없이 테스트)
ansible-playbook playbooks/01_ping.yml --check

# 변경 사항 비교
ansible-playbook playbooks/01_ping.yml --check --diff

# 문법 검사만
ansible-playbook playbooks/01_ping.yml --syntax-check
```

---

## 실습 2: 시스템 정보 수집

파일: `playbooks/02_system_info.yml`

```yaml
---
- name: 시스템 정보 수집
  hosts: all

  tasks:
    - name: OS 정보 출력
      debug:
        msg: |
          호스트명: {{ inventory_hostname }}
          OS: {{ ansible_distribution }} {{ ansible_distribution_version }}
          커널: {{ ansible_kernel }}
          아키텍처: {{ ansible_architecture }}
          CPU 코어: {{ ansible_processor_cores }}
          메모리: {{ ansible_memtotal_mb }} MB
```

> `gather_facts: yes` (기본값)이면 Ansible이 자동으로 시스템 정보(Facts)를 수집합니다.

---

## 실습 3: 패키지 설치

파일: `playbooks/03_install_packages.yml`

```yaml
---
- name: 기본 패키지 설치
  hosts: all
  become: yes

  vars:
    packages:
      - vim
      - curl
      - wget
      - htop
      - tree

  tasks:
    - name: apt 캐시 업데이트
      apt:
        update_cache: yes
        cache_valid_time: 3600

    - name: 패키지 설치
      apt:
        name: "{{ packages }}"
        state: present
```

---

## 멱등성 (Idempotency)

Ansible의 가장 중요한 특성입니다:

```bash
# 첫 실행: changed=2 (2개 작업 변경됨)
ansible-playbook playbooks/03_install_packages.yml

# 두 번째 실행: changed=0 (이미 원하는 상태)
ansible-playbook playbooks/03_install_packages.yml
```

전용 모듈(`apt`, `service` 등)은 현재 상태를 확인하고 필요할 때만 변경합니다. 이것이 `command`/`shell` 대신 전용 모듈을 쓰는 이유입니다.

---

## 주요 실행 옵션

| 옵션 | 설명 |
|------|------|
| `--check` | Dry-run (실제 변경 없음) |
| `--diff` | 변경 사항 비교 표시 |
| `-v` / `-vv` / `-vvv` | 상세 출력 레벨 |
| `--syntax-check` | 문법 검사만 |
| `--list-hosts` | 대상 호스트 목록만 표시 |
| `--list-tasks` | 실행할 작업 목록만 표시 |
| `-l <호스트>` | 특정 호스트에만 실행 |
| `-t <태그>` | 특정 태그만 실행 |

---

## 다음 단계

👉 [Step 6: Playbook 심화](../06_playbook_advanced/)로 이동
