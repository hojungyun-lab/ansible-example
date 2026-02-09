# Step 7: Roles와 Galaxy

## 이 폴더의 파일

```
07_roles/
├── README.md                          # 이 문서
├── ansible.cfg
├── inventory/
│   └── hosts.ini
├── site.yml                           # Role 사용 Playbook
└── roles/
    └── webserver/                     # webserver Role
        ├── defaults/main.yml          # 기본 변수
        ├── tasks/main.yml             # 작업 정의
        ├── handlers/main.yml          # 핸들러
        ├── templates/
        │   └── nginx.conf.j2          # 설정 템플릿
        └── files/
            └── index.html             # 정적 파일
```

---

## Role이란?

Role은 관련된 tasks, handlers, templates, vars를 **하나의 재사용 가능한 단위**로 묶은 것입니다.

### Role vs Playbook

```
Playbook: 모든 것이 하나의 파일에
Role:     기능별로 파일을 분리하여 재사용
```

### Role 디렉토리 구조

```
roles/
  └── <role_name>/
      ├── tasks/main.yml        # 필수: 실행할 작업
      ├── handlers/main.yml     # 핸들러 (서비스 재시작 등)
      ├── templates/            # Jinja2 템플릿 파일
      ├── files/                # 정적 파일 (그대로 복사)
      ├── vars/main.yml         # 변수 (높은 우선순위)
      ├── defaults/main.yml     # 기본값 (낮은 우선순위, 오버라이드 가능)
      ├── meta/main.yml         # 메타 정보 (의존성 등)
      └── README.md             # Role 설명
```

---

## Role 생성

### 자동 생성 (ansible-galaxy)

```bash
cd 07_roles

# Role 뼈대 자동 생성
ansible-galaxy init roles/webserver
```

> ⚠️ 이 프로젝트에는 이미 `roles/webserver/`가 포함되어 있으므로 위 명령 실행 시 에러가 발생합니다.
> 새 프로젝트에서 Role을 처음 만들 때 사용하는 명령이며, 이 실습에서는 건너뛰세요.
> 재초기화가 필요하면 `--force` 옵션을 추가하면 되지만, 기존 파일이 초기화됩니다.

```bash
# 생성된 구조 확인
tree roles/webserver/
```

### 직접 생성 (이 프로젝트 방식)

이 폴더의 `roles/webserver/`에 이미 완성된 Role이 있습니다.

---

## Role 사용 Playbook

```yaml
# site.yml
---
- name: 웹서버 배포
  hosts: webservers
  become: yes

  roles:
    - webserver
```

### 실행

```bash
cd 07_roles
ansible-playbook site.yml
```

---

## Ansible Galaxy

Galaxy는 커뮤니티가 공유하는 Role 저장소입니다.

### Galaxy에서 Role 검색 및 설치

```bash
# Role 검색
ansible-galaxy search nginx

# Role 설치
ansible-galaxy install geerlingguy.nginx

# 설치된 Role 목록
ansible-galaxy list

# Role 삭제
ansible-galaxy remove geerlingguy.nginx
```

### Requirements 파일로 관리

```yaml
# requirements.yml
---
roles:
  - name: geerlingguy.nginx
    version: "3.2.0"
  - name: geerlingguy.docker
  - name: geerlingguy.certbot
```

```bash
# requirements.yml에 정의된 Role 일괄 설치
ansible-galaxy install -r requirements.yml
```

---

## 다음 단계

👉 [Step 8: 보안 (Ansible Vault)](../08_ansible_vault/)로 이동
