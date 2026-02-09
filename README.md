# 🚀 Ansible 단계별 학습 가이드

> **macOS에서 Ubuntu 서버를 제어하는 실전 Ansible 학습 프로젝트**

별도 서버 없이 Docker 기반 실습 환경에서 즉시 학습을 시작할 수 있습니다.

---

## 📋 선행 지식

| 분야 | 필요 수준 | 비고 |
|------|-----------|------|
| Linux 기초 | 기본 명령어 | 터미널 사용 경험 |
| SSH | SSH 접속 경험 | 키 생성은 가이드에서 다룸 |
| YAML | 없어도 됨 | 가이드에서 다룸 |
| Docker | 기본 사용법 | 실습 환경 구성에 필요 |

---

## 🗺️ 학습 로드맵

| 단계 | 주제 | 폴더 | 난이도 |
|:----:|------|------|:------:|
| 1 | **Ansible 소개** | [01_introduction](01_introduction/) | ⭐ |
| 2 | **설치 방법** | [02_installation](02_installation/) | ⭐ |
| 3 | **실습 환경 구성 (Docker)** | [03_practice_environment](03_practice_environment/) | ⭐⭐ |
| 4 | **기본 개념** | [04_basic_concepts](04_basic_concepts/) | ⭐⭐ |
| 5 | **Playbook 기초** | [05_playbook_basics](05_playbook_basics/) | ⭐⭐ |
| 6 | **Playbook 심화** | [06_playbook_advanced](06_playbook_advanced/) | ⭐⭐⭐ |
| 7 | **Roles와 Galaxy** | [07_roles](07_roles/) | ⭐⭐⭐ |
| 8 | **보안 (Ansible Vault)** | [08_ansible_vault](08_ansible_vault/) | ⭐⭐⭐ |
| 9 | **실무 예제** | [09_real_world_examples](09_real_world_examples/) | ⭐⭐⭐⭐ |
| 10 | **CI/CD 통합** | [10_cicd_integration](10_cicd_integration/) | ⭐⭐⭐⭐ |

---

## ⚡ 빠른 시작

```bash
# 1. Ansible 설치
brew install ansible

# 2. Docker 실습 환경 시작
cd 03_practice_environment
docker compose up -d --build

# 3. 연결 테스트
cd ../04_basic_concepts
ansible all -m ping
```

---

## 📖 참고 자료

- [Ansible 공식 문서](https://docs.ansible.com/)
- [Ansible Galaxy](https://galaxy.ansible.com/)
- [Jinja2 문서](https://jinja.palletsprojects.com/)
# ansible-example
