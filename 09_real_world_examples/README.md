# Step 9: 실무 예제

## 이 폴더의 파일

```
09_real_world_examples/
├── README.md                              # 이 문서
├── ansible.cfg
├── inventory/
│   └── hosts.ini
└── playbooks/
    ├── deploy_nginx.yml                   # Nginx 웹서버 배포
    ├── user_management.yml                # 사용자 계정 관리
    └── security_hardening.yml             # 서버 보안 강화
```

---

## 1. Nginx 웹서버 배포

실무에서 가장 흔한 패턴: 웹서버 설치 → 설정 → 페이지 배포 → 서비스 시작

```yaml
# playbooks/deploy_nginx.yml 참고
# 실행: ansible-playbook playbooks/deploy_nginx.yml
```

### 포함 내용
- Nginx 설치
- 기본 인덱스 페이지 배포
- 서비스 시작 및 자동 시작 설정
- 동작 확인 (curl 테스트)

---

## 2. 사용자 계정 관리

여러 서버에 사용자를 일괄 생성/관리하는 패턴:

```yaml
# playbooks/user_management.yml 참고
# 실행: ansible-playbook playbooks/user_management.yml
```

### 포함 내용
- 운영팀 사용자 일괄 생성 (sudo 권한)
- 개발팀 사용자 일괄 생성
- SSH 공개키 배포
- 비밀번호 설정
- 불필요한 사용자 제거

---

## 3. 서버 보안 강화

신규 서버 프로비저닝 시 기본 보안 설정:

```yaml
# playbooks/security_hardening.yml 참고
# 실행: ansible-playbook playbooks/security_hardening.yml
```

### 포함 내용
- SSH 설정 강화 (root 로그인 비활성화, 키 인증만 허용)
- 방화벽(UFW) 설정
- 자동 보안 업데이트 설정
- 불필요한 서비스 비활성화

---

## 실습

```bash
cd 09_real_world_examples

# Nginx 배포
ansible-playbook playbooks/deploy_nginx.yml

# 사용자 관리
ansible-playbook playbooks/user_management.yml

# 보안 강화 (주의: SSH 설정 변경됨)
ansible-playbook playbooks/security_hardening.yml --check  # 먼저 dry-run
```

---

## 다음 단계

👉 [Step 10: CI/CD 통합](../10_cicd_integration/)으로 이동
