# Step 8: 보안 (Ansible Vault)

## 이 폴더의 파일

```
08_ansible_vault/
├── README.md                  # 이 문서
├── ansible.cfg
├── inventory/
│   ├── hosts.ini
│   └── group_vars/
│       └── all.yml            # 일반 변수 + 민감 변수
└── playbooks/
    └── vault_example.yml      # Vault 활용 Playbook
```

---

## Ansible Vault란?

Ansible Vault는 비밀번호, API 키, 인증서 등 **민감한 데이터를 암호화**하여 안전하게 관리하는 도구입니다.

---

## 기본 사용법

### 파일 암호화

```bash
# 새 암호화 파일 생성
ansible-vault create secrets.yml

# 기존 파일 암호화
ansible-vault encrypt group_vars/all.yml

# 암호화된 파일 보기
ansible-vault view secrets.yml

# 암호화된 파일 편집
ansible-vault edit secrets.yml

# 복호화
ansible-vault decrypt secrets.yml

# 비밀번호 변경
ansible-vault rekey secrets.yml
```

### 암호화된 변수 사용

```bash
# 암호화된 문자열 생성
ansible-vault encrypt_string 'my_secret_password' --name 'db_password'

# 출력:
# db_password: !vault |
#   $ANSIBLE_VAULT;1.1;AES256
#   6531313963336...
```

이 출력을 변수 파일에 붙여넣으면 됩니다:

```yaml
# group_vars/all.yml
db_user: admin
db_password: !vault |
  $ANSIBLE_VAULT;1.1;AES256
  6531313963336...
```

---

## Vault와 Playbook 함께 실행

```bash
# 비밀번호 직접 입력
ansible-playbook playbooks/vault_example.yml --ask-vault-pass

# 비밀번호 파일 사용 (자동화에 적합)
echo "my_vault_password" > .vault_pass
chmod 600 .vault_pass
ansible-playbook playbooks/vault_example.yml --vault-password-file .vault_pass
```

### ansible.cfg로 Vault 비밀번호 파일 지정

```ini
[defaults]
vault_password_file = .vault_pass
```

---

## 보안 Best Practices

| 원칙 | 설명 |
|------|------|
| `.vault_pass`를 `.gitignore`에 추가 | 비밀번호 파일은 절대 Git에 커밋하지 않기 |
| 환경별 Vault 분리 | dev, staging, prod 별로 다른 Vault 비밀번호 사용 |
| 최소 권한 원칙 | 필요한 변수만 암호화 |
| SSH 키 인증 사용 | 비밀번호 인증보다 SSH 키 인증 권장 |
| 정기적 비밀번호 교체 | `ansible-vault rekey`로 주기적 교체 |

---

## SSH 키 관리 Best Practices

```bash
# 1. 전용 SSH 키 생성
ssh-keygen -t ed25519 -C "ansible-deploy" -f ~/.ssh/ansible_deploy

# 2. 키 권한 설정
chmod 600 ~/.ssh/ansible_deploy
chmod 644 ~/.ssh/ansible_deploy.pub

# 3. Inventory에서 키 지정
# ansible_ssh_private_key_file=~/.ssh/ansible_deploy

# 4. SSH 에이전트 활용
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/ansible_deploy
```

---

## .gitignore 예시

```
# Vault 비밀번호 파일
.vault_pass
*.vault_pass

# SSH 키
*.pem
*.key

# Retry 파일
*.retry

# 임시 파일
*.pyc
__pycache__/
```

---

## 다음 단계

👉 [Step 9: 실무 예제](../09_real_world_examples/)로 이동
