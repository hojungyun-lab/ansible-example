# Step 2: 설치 방법

## macOS에 Ansible 설치

### 방법 1: Homebrew (권장)

```bash
# Homebrew 설치 (미설치 시)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Ansible 설치
brew install ansible

# 버전 확인
ansible --version
```

### 방법 2: pip (Python 패키지)

```bash
# Python 가상환경 생성 (권장)
python3 -m venv ~/.ansible-venv
source ~/.ansible-venv/bin/activate

# Ansible 설치
pip install ansible

# 버전 확인
ansible --version
```

### 설치 확인

```bash
$ ansible --version

# 출력 예시:
# ansible [core 2.17.x]
#   config file = None
#   python version = 3.12.x
```

주요 명령어가 올바르게 설치되었는지 확인:

```bash
ansible --version          # Ansible 버전
ansible-playbook --version # Playbook 실행기
ansible-galaxy --version   # Galaxy (Role 관리)
ansible-vault --version    # Vault (암호화)
```

---

## SSH 키 설정

Ansible은 SSH로 원격 서버에 접속합니다. SSH 키를 미리 생성해 두세요:

```bash
# SSH 키 생성 (이미 있다면 건너뛰기)
ssh-keygen -t ed25519 -C "ansible-key"

# 엔터를 눌러 기본 경로 사용 (~/.ssh/id_ed25519)
# 패스프레이즈는 실습용이면 비워도 OK

# 키가 생성되었는지 확인
ls -la ~/.ssh/id_ed25519*

# 출력:
# -rw-------  1 user  staff  411 ... id_ed25519       (개인키)
# -rw-r--r--  1 user  staff   97 ... id_ed25519.pub   (공개키)
```

---

## Docker 설치

실습 환경 구성에 Docker가 필요합니다:

```bash
# Docker Desktop 설치 (Homebrew 이용)
brew install --cask docker

# 설치 후 Docker Desktop 앱 실행
# 메뉴바에서 Docker 아이콘(🐳)이 보이면 준비 완료

# Docker 동작 확인
docker --version
docker compose version
```

---

## 설치 문제 해결

### Python 관련 에러

```bash
# pip로 설치 시 "externally-managed-environment" 에러가 나면
# 가상환경을 사용하세요
python3 -m venv ~/.ansible-venv
source ~/.ansible-venv/bin/activate
pip install ansible
```

### SSH 관련 에러

```bash
# "Permission denied (publickey)" 에러 시
# SSH 에이전트에 키 추가
ssh-add ~/.ssh/id_ed25519

# SSH 에이전트 실행 확인
eval "$(ssh-agent -s)"
```

---

## 다음 단계

👉 [Step 3: 실습 환경 구성](../03_practice_environment/)으로 이동
