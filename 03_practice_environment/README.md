# Step 3: 실습 환경 구성 (Docker)

별도 서버 없이 Docker 컨테이너로 Ansible 실습 환경을 구성합니다.

---

## 환경 구조

```
macOS (Control Node - Ansible 설치됨)
  │
  ├── SSH:2221 ──▶ [web1 컨테이너] Ubuntu 22.04
  ├── SSH:2222 ──▶ [web2 컨테이너] Ubuntu 22.04
  └── SSH:2223 ──▶ [db1 컨테이너]  Ubuntu 22.04
```

| 노드 | 역할 | SSH 포트 | 컨테이너명 |
|------|------|:--------:|-----------|
| web1 | 웹서버 1 | 2221 | ansible-web1 |
| web2 | 웹서버 2 | 2222 | ansible-web2 |
| db1 | DB서버 | 2223 | ansible-db1 |

> 모든 노드: 사용자 `ansible`, 비밀번호 `ansible`, sudo 권한 부여

---

## 이 폴더의 파일

```
03_practice_environment/
├── README.md              # 이 문서
├── Dockerfile             # SSH 가능한 Ubuntu 컨테이너 이미지
└── docker-compose.yml     # 멀티노드 환경 정의
```

---

## 실습 환경 시작

```bash
# 이 폴더로 이동
cd 03_practice_environment

# Docker 컨테이너 빌드 및 시작
docker compose up -d --build

# 컨테이너 상태 확인
docker compose ps

# 출력 예시:
# NAME           STATUS    PORTS
# ansible-web1   running   0.0.0.0:2221->22/tcp
# ansible-web2   running   0.0.0.0:2222->22/tcp
# ansible-db1    running   0.0.0.0:2223->22/tcp
```

---

## SSH 접속 테스트

```bash
# 비밀번호 방식 접속 (비밀번호: ansible)
ssh -o StrictHostKeyChecking=no -p 2221 ansible@127.0.0.1
ssh -o StrictHostKeyChecking=no -p 2222 ansible@127.0.0.1
ssh -o StrictHostKeyChecking=no -p 2223 ansible@127.0.0.1
```

## SSH 키 복사 (비밀번호 없이 접속)

```bash
# 각 컨테이너에 공개키 복사 (비밀번호: ansible)
ssh-copy-id -o StrictHostKeyChecking=no -p 2221 ansible@127.0.0.1
ssh-copy-id -o StrictHostKeyChecking=no -p 2222 ansible@127.0.0.1
ssh-copy-id -o StrictHostKeyChecking=no -p 2223 ansible@127.0.0.1

# 키 복사 후 비밀번호 없이 접속되는지 확인
ssh -p 2221 ansible@127.0.0.1 "hostname"
# 출력: web1
```

---

## 환경 관리

```bash
# 중지 (데이터 유지)
docker compose stop

# 재시작
docker compose start

# 완전 삭제 (초기화)
docker compose down

# 재구축 (Dockerfile 변경 시)
docker compose up -d --build

# 로그 확인
docker compose logs -f

# 특정 컨테이너 쉘 접속
docker exec -it ansible-web1 bash
```

---

## 클라우드 환경 (AWS EC2) 연동

Docker 실습에 익숙해진 후 실제 클라우드 서버도 제어해 보세요.

### EC2 인스턴스 준비

```bash
# 1. AWS Console에서 Ubuntu 22.04 EC2 인스턴스 생성
# 2. 보안 그룹에서 SSH (포트 22) 허용
# 3. 키패어(.pem) 다운로드

# 키 파일 권한 설정
chmod 400 ~/Downloads/my-ansible-key.pem

# SSH 접속 테스트
ssh -i ~/Downloads/my-ansible-key.pem ubuntu@<EC2-PUBLIC-IP>
```

### 클라우드용 Inventory 예시

```ini
[cloud_webservers]
aws-web1 ansible_host=54.123.45.67 ansible_user=ubuntu ansible_ssh_private_key_file=~/Downloads/my-ansible-key.pem

[cloud_dbservers]
aws-db1 ansible_host=54.123.45.68 ansible_user=ubuntu ansible_ssh_private_key_file=~/Downloads/my-ansible-key.pem
```

---

## 문제 해결

### 포트 충돌

```bash
# 2221 포트가 이미 사용 중인 경우
# docker-compose.yml에서 포트 번호 변경 후 재시작
docker compose down && docker compose up -d
```

### 컨테이너 접속 불가

```bash
# SSH 서비스 확인
docker exec ansible-web1 service ssh status

# SSH 서비스 재시작
docker exec ansible-web1 service ssh restart
```

---

## 다음 단계

👉 [Step 4: 기본 개념](../04_basic_concepts/)으로 이동
