# Step 4: 기본 개념

## 이 폴더의 파일

```
04_basic_concepts/
├── README.md          # 이 문서
├── ansible.cfg        # Ansible 설정 파일
└── inventory/
    ├── hosts.ini      # INI 형식 Inventory
    └── hosts.yml      # YAML 형식 Inventory
```

> ⚠️ 이 폴더의 예제를 실행하려면 먼저 [Step 3](../03_practice_environment/)의 Docker 환경을 시작하세요.

---

## Inventory (호스트 목록)

Inventory는 Ansible이 관리할 서버 목록을 정의하는 파일입니다.

### INI 형식

```ini
# inventory/hosts.ini 참고

# 웹서버 그룹
[webservers]
web1 ansible_host=127.0.0.1 ansible_port=2221
web2 ansible_host=127.0.0.1 ansible_port=2222

# DB서버 그룹
[dbservers]
db1 ansible_host=127.0.0.1 ansible_port=2223

# 전체 공통 변수
[all:vars]
ansible_user=ansible
ansible_password=ansible
```

### YAML 형식

```yaml
# inventory/hosts.yml 참고
all:
  vars:
    ansible_user: ansible
    ansible_password: ansible
  children:
    webservers:
      hosts:
        web1:
          ansible_host: 127.0.0.1
          ansible_port: 2221
        web2:
          ansible_host: 127.0.0.1
          ansible_port: 2222
    dbservers:
      hosts:
        db1:
          ansible_host: 127.0.0.1
          ansible_port: 2223
```

### Inventory 확인 명령어

```bash
cd 04_basic_concepts

# 전체 호스트 목록 (JSON)
ansible-inventory --list

# 그래프 형태로 보기
ansible-inventory --graph
# @all:
#   |--@webservers:
#   |  |--web1
#   |  |--web2
#   |--@dbservers:
#   |  |--db1
```

---

## Module (모듈)

모듈은 Ansible이 원격 서버에서 실행하는 작업 단위입니다.

### 자주 사용하는 모듈

| 모듈 | 용도 | 예시 |
|------|------|------|
| `ping` | 연결 테스트 | 연결 가능 여부 확인 |
| `apt` | 패키지 관리 (Ubuntu) | 패키지 설치/삭제 |
| `copy` | 파일 복사 | 로컬→원격 파일 전송 |
| `template` | Jinja2 템플릿 배포 | 설정 파일 동적 생성 |
| `service` | 서비스 관리 | 시작/중지/재시작 |
| `user` | 사용자 관리 | 사용자 생성/삭제 |
| `file` | 파일/디렉토리 관리 | 생성/삭제/권한 변경 |
| `command` | 명령어 실행 | 단순 명령 실행 |
| `shell` | 쉘 명령어 실행 | 파이프, 리다이렉트 포함 |
| `setup` | 시스템 정보 수집 | Facts 수집 |
| `lineinfile` | 파일 내 행 편집 | 설정 파일 수정 |
| `cron` | 크론잡 관리 | 예약 작업 설정 |

---

## Ad-hoc 명령어

Playbook 없이 한 줄로 실행하는 명령입니다:

```bash
cd 04_basic_concepts

# 기본 형식
# ansible <대상> -m <모듈> -a "<인자>"

# ─────────────── 연결 테스트 ───────────────
# 모든 호스트에 ping
ansible all -m ping

# 특정 그룹에만 실행
ansible webservers -m ping

# 특정 호스트에만 실행
ansible web1 -m ping

# ─────────────── 명령 실행 ───────────────
# 원격 명령 실행
ansible all -m command -a "uptime"

# 쉘 명령 (파이프 사용 가능)
ansible all -m shell -a "df -h | head -5"

# 호스트명 확인
ansible all -m command -a "hostname"

# ─────────────── 시스템 정보 ───────────────
# 전체 Facts 수집
ansible web1 -m setup

# 특정 Fact만 필터링
ansible web1 -m setup -a "filter=ansible_distribution*"

# ─────────────── 파일 관리 ───────────────
# 파일 생성 (copy 모듈)
ansible all -m copy -a "content='Hello Ansible!\n' dest=/tmp/hello.txt"

# 파일 존재 확인
ansible all -m command -a "cat /tmp/hello.txt"

# 파일 삭제
ansible all -m file -a "path=/tmp/hello.txt state=absent"

# ─────────────── 패키지 관리 ───────────────
# 패키지 설치 (sudo 필요 → --become)
ansible webservers -m apt -a "name=nginx state=present update_cache=yes" --become

# 서비스 시작
ansible webservers -m service -a "name=nginx state=started" --become
```

---

## ansible.cfg 설정

프로젝트 디렉토리의 `ansible.cfg`는 해당 폴더에서 실행되는 모든 Ansible 명령에 적용됩니다.

```ini
[defaults]
inventory = inventory/hosts.ini    # 기본 인벤토리 파일
host_key_checking = False          # SSH 호스트 키 검사 비활성화
remote_user = ansible              # 기본 원격 사용자
stdout_callback = yaml             # 출력 형식

[privilege_escalation]
become = True                      # sudo 사용
become_method = sudo
become_user = root
become_ask_pass = False

[ssh_connection]
pipelining = True                  # SSH 파이프라이닝 (성능 향상)
```

> **설정 우선순위**: `ANSIBLE_CONFIG` 환경변수 > 현재디렉토리 `ansible.cfg` > `~/.ansible.cfg` > `/etc/ansible/ansible.cfg`

---

## 다음 단계

👉 [Step 5: Playbook 기초](../05_playbook_basics/)로 이동
