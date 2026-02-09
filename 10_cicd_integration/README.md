# Step 10: CI/CD 통합

## 이 폴더의 파일

```
프로젝트 루트/
├── .github/
│   ├── dependabot.yml                     # 의존성 취약점 자동 모니터링
│   └── workflows/
│       ├── codeql-analysis.yml            # CodeQL 정적 분석
│       └── security-checks.yml            # ansible-lint + gitleaks 보안 검사
├── scripts/
│   ├── security-check.sh                  # 로컬 보안 검사 스크립트
│   └── pre-commit                         # Git pre-commit hook
└── 10_cicd_integration/
    ├── README.md                          # 이 문서
    └── .github/workflows/
        └── ansible-deploy.yml             # 배포 워크플로우 (예시)
```

---

## Ansible과 CI/CD

Ansible을 CI/CD 파이프라인에 통합하면 코드 변경 시 자동으로 서버에 배포할 수 있습니다.

```
개발자 코드 Push → GitHub Actions 트리거 → Ansible Playbook 실행 → 서버 자동 배포
```

---

## Ansible Lint (코드 품질)

Playbook의 코드 품질을 검사하는 도구입니다:

```bash
# 설치
pip install ansible-lint

# 실행
ansible-lint playbook.yml

# 특정 룰 무시
ansible-lint -x yaml playbook.yml

# 모든 파일 검사
ansible-lint *.yml
```

### 주요 검사 항목

| 규칙 | 설명 |
|------|------|
| `name` | 모든 Task에 name 필수 |
| `command-instead-of-module` | command 대신 전용 모듈 사용 권장 |
| `no-changed-when` | command/shell 사용 시 changed_when 필요 |
| `yaml` | YAML 문법 오류 |

---

## GitHub Actions 연동

### 워크플로우 예시

```yaml
# .github/workflows/ansible-deploy.yml 참고
```

이 워크플로우는:
1. `main` 브랜치에 push 시 자동 실행
2. Ansible과 ansible-lint 설치
3. Playbook 문법 검사
4. 대상 서버에 배포

### 필요한 GitHub Secrets

| Secret 이름 | 설명 |
|-------------|------|
| `SSH_PRIVATE_KEY` | 서버 접속용 SSH 개인키 |
| `ANSIBLE_VAULT_PASSWORD` | Vault 비밀번호 |
| `DEPLOY_HOST` | 배포 대상 서버 IP |

```
GitHub 저장소 → Settings → Secrets and variables → Actions → New repository secret
```

---

## Molecule (테스트 프레임워크)

Ansible Role을 자동으로 테스트하는 도구:

```bash
# 설치
pip install molecule molecule-docker

# Role 디렉토리에서 Molecule 초기화
cd roles/webserver
molecule init scenario --driver-name docker

# 테스트 실행
molecule test

# 테스트 단계별 실행
molecule create    # 테스트 컨테이너 생성
molecule converge  # Playbook 실행
molecule verify    # 검증
molecule destroy   # 정리
```

### 테스트 흐름

```
molecule create → converge → idempotence → verify → destroy
  (환경 생성)    (실행)     (멱등성 확인)  (검증)   (정리)
```

---

## 🔒 GitHub 무료 보안 CI

GitHub에서 **무료**로 제공하는 보안 기능 3가지를 프로젝트에 적용했습니다:

### 1. CodeQL (정적 분석 — SAST)

코드에서 보안 취약점을 자동으로 탐지합니다.

| 항목 | 내용 |
|------|------|
| 파일 | `.github/workflows/codeql-analysis.yml` |
| 트리거 | `push`, `pull_request`, 매주 월요일 스케줄 |
| 탐지 항목 | SQL Injection, XSS, Command Injection, 하드코딩 자격 증명 등 |
| 결과 확인 | GitHub → **Security** 탭 → Code scanning alerts |

### 2. Dependabot (의존성 취약점 모니터링)

사용 중인 패키지의 알려진 취약점(CVE)을 자동으로 감지하고 업데이트 PR을 생성합니다.

| 항목 | 내용 |
|------|------|
| 파일 | `.github/dependabot.yml` |
| 대상 | pip 패키지 + GitHub Actions 버전 |
| 스캔 주기 | 매주 월요일 |
| 결과 확인 | GitHub → **Security** 탭 → Dependabot alerts |

### 3. Secret Scanning (시크릿 유출 탐지)

Git 히스토리에서 API 키, 토큰, 비밀번호 등의 유출을 탐지합니다.

| 항목 | 내용 |
|------|------|
| 설정 방법 | GitHub → **Settings** → Code security and analysis → Secret scanning **Enable** |
| Push Protection | 활성화하면 시크릿이 포함된 push 자체를 차단 |
| 결과 확인 | GitHub → **Security** 탭 → Secret scanning alerts |

> ⚠️ Secret Scanning은 워크플로우 파일이 아닌 **GitHub 저장소 설정**에서 활성화합니다.

### 4. Security Checks 워크플로우

ansible-lint + gitleaks를 결합한 통합 보안 검사 워크플로우입니다.

| 항목 | 내용 |
|------|------|
| 파일 | `.github/workflows/security-checks.yml` |
| 포함 검사 | ansible-lint, yamllint, Playbook 문법, gitleaks |
| 트리거 | `push`, `pull_request` |

---

## 🖥️ 로컬 보안 체크 (Push 전 실행)

Push 전에 로컬에서 보안 문제를 사전에 확인할 수 있는 도구와 명령어입니다.

### 도구 설치

```bash
# 필수 도구
pip install ansible ansible-lint yamllint

# 시크릿 유출 탐지 도구 (권장)
brew install gitleaks
```

### 개별 명령어

#### 1. YAML 문법 검사

```bash
# 전체 프로젝트
yamllint -d relaxed .

# 특정 파일
yamllint playbook.yml
```

#### 2. Ansible Lint (보안 규칙 포함)

```bash
# 전체 프로젝트 검사
ansible-lint --exclude .github/

# 특정 파일
ansible-lint playbook.yml

# 보안 관련 규칙만 확인
ansible-lint -t security playbook.yml
```

#### 3. Playbook 문법 검증

```bash
# 단일 파일
ansible-playbook playbook.yml --syntax-check

# 모든 Playbook 일괄 검사
find . -name "*.yml" -not -path "./.github/*" -exec grep -l "hosts:" {} \; | \
  xargs -I {} ansible-playbook {} --syntax-check
```

#### 4. 시크릿 유출 탐지

```bash
# gitleaks — 전체 프로젝트 스캔
gitleaks detect --source . -v

# gitleaks — Git 히스토리 전체 스캔
gitleaks detect --source . --log-opts="--all" -v

# 수동 검색 (gitleaks 없을 때)
grep -rn -i "password\s*:" --include="*.yml" . | grep -v vault | grep -v example
grep -rn -i "api_key\s*:" --include="*.yml" .
grep -rn "AKIA[0-9A-Z]\{16\}" .
```

#### 5. 파일 권한 확인

```bash
# 민감한 파일의 권한 확인
find . -name "*.pem" -o -name "*.key" -o -name "vault_pass*" | \
  xargs ls -la 2>/dev/null

# 권한 수정 (600 = 소유자만 읽기/쓰기)
chmod 600 *.pem *.key vault_pass*
```

### 통합 보안 검사 스크립트

위 모든 검사를 한 번에 실행하는 스크립트를 제공합니다:

```bash
# 실행
./scripts/security-check.sh
```

검사 항목:
1. ✅ YAML 문법 검사 (yamllint)
2. ✅ Ansible Lint (보안 규칙)
3. ✅ Playbook 문법 검증
4. ✅ 시크릿 유출 탐지 (gitleaks 또는 수동 패턴 검사)
5. ✅ 파일 권한 검사

### Git Pre-commit Hook 설정

커밋할 때마다 자동으로 보안 검사를 실행하려면:

```bash
# 방법 1: 파일 복사
cp scripts/pre-commit .git/hooks/pre-commit
chmod +x .git/hooks/pre-commit

# 방법 2: 심볼릭 링크 (스크립트 업데이트 시 자동 반영)
ln -sf ../../scripts/pre-commit .git/hooks/pre-commit

# 검사 건너뛰기 (긴급 시)
git commit --no-verify -m "hotfix: ..."
```

Pre-commit hook 검사 항목:
- 🔑 인증서/키 파일 커밋 차단 (`.pem`, `.key`)
- 🔐 환경 변수 파일 커밋 차단 (`.env`)
- 🔒 Vault 비밀번호 파일 커밋 차단
- 🕵️ 하드코딩된 시크릿 패턴 검사
- 📋 YAML 문법 검사
- 🛡️ gitleaks 스테이징 스캔

---

## 정리: 전체 학습 완료! 🎉

축하합니다! 10단계 학습을 모두 완료했습니다.

### 학습 요약

| 단계 | 핵심 내용 |
|:----:|-----------| 
| 1 | Ansible = Agentless IT 자동화 도구 |
| 2 | macOS: `brew install ansible` |
| 3 | Docker로 실습 환경 구축 |
| 4 | Inventory + Module + Ad-hoc |
| 5 | Playbook = YAML 작업 지시서 |
| 6 | 변수, 조건문, 반복문, 핸들러, 템플릿 |
| 7 | Role = 재사용 가능한 작업 묶음 |
| 8 | Vault = 민감 데이터 암호화 |
| 9 | 실무 패턴: 배포, 사용자 관리, 보안 |
| 10 | CI/CD + Lint + 보안 CI + 자동 테스트 |

### 다음 학습 추천

- 📖 [Ansible 공식 문서](https://docs.ansible.com/)
- 🌐 [Ansible Galaxy](https://galaxy.ansible.com/) - 커뮤니티 Role 탐색
- 🔧 [AWX/Tower](https://github.com/ansible/awx) - 웹 UI 기반 Ansible 관리
- ☁️ Terraform + Ansible 조합 학습
