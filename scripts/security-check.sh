#!/bin/bash
# ============================================================
# Ansible 프로젝트 보안 검사 스크립트
# 
# Push 전에 로컬에서 실행하여 보안 문제를 사전에 확인합니다.
#
# 사용법:
#   chmod +x scripts/security-check.sh
#   ./scripts/security-check.sh
#
# 필요한 도구 설치:
#   pip install ansible ansible-lint yamllint
#   brew install gitleaks    # macOS
# ============================================================

set -e

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color
BOLD='\033[1m'

# 프로젝트 루트로 이동
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_ROOT"

# 카운터
PASS=0
FAIL=0
WARN=0

# 구분선
divider() {
    echo ""
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

# 헤더
header() {
    echo ""
    echo -e "${BOLD}${BLUE}🔒 Ansible 프로젝트 보안 검사${NC}"
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "   프로젝트: ${PROJECT_ROOT}"
    echo -e "   시간: $(date '+%Y-%m-%d %H:%M:%S')"
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

header

# ──────────────────────────────────────────
# 1. YAML 문법 검사 (yamllint)
# ──────────────────────────────────────────
divider
echo -e "${BOLD}📋 [1/5] YAML 문법 검사 (yamllint)${NC}"
echo ""

if command -v yamllint &> /dev/null; then
    if yamllint -d relaxed . 2>/dev/null; then
        echo -e "   ${GREEN}✅ YAML 문법 검사 통과${NC}"
        ((PASS++))
    else
        echo -e "   ${YELLOW}⚠️  YAML 문법 경고가 있습니다 (위 내용 확인)${NC}"
        ((WARN++))
    fi
else
    echo -e "   ${YELLOW}⚠️  yamllint가 설치되지 않았습니다${NC}"
    echo -e "   ${CYAN}설치: pip install yamllint${NC}"
    ((WARN++))
fi

# ──────────────────────────────────────────
# 2. Ansible-lint (보안 포함 품질 검사)
# ──────────────────────────────────────────
divider
echo -e "${BOLD}🔍 [2/5] Ansible Lint 검사${NC}"
echo ""

if command -v ansible-lint &> /dev/null; then
    if ansible-lint --exclude .github/ --force-color 2>/dev/null; then
        echo -e "   ${GREEN}✅ Ansible Lint 검사 통과${NC}"
        ((PASS++))
    else
        echo -e "   ${YELLOW}⚠️  Ansible Lint 경고/오류가 있습니다${NC}"
        ((WARN++))
    fi
else
    echo -e "   ${YELLOW}⚠️  ansible-lint가 설치되지 않았습니다${NC}"
    echo -e "   ${CYAN}설치: pip install ansible-lint${NC}"
    ((WARN++))
fi

# ──────────────────────────────────────────
# 3. Playbook Syntax Check
# ──────────────────────────────────────────
divider
echo -e "${BOLD}📝 [3/5] Playbook 문법 검사 (ansible-playbook --syntax-check)${NC}"
echo ""

if command -v ansible-playbook &> /dev/null; then
    SYNTAX_ERRORS=0
    while IFS= read -r file; do
        if head -5 "$file" | grep -q "hosts:"; then
            if ansible-playbook "$file" --syntax-check 2>/dev/null; then
                : # 성공
            else
                echo -e "   ${RED}❌ 문법 오류: $file${NC}"
                ((SYNTAX_ERRORS++))
            fi
        fi
    done < <(find . -name "*.yml" -not -path "./.github/*" -not -path "*/roles/*/meta/*")

    if [ "$SYNTAX_ERRORS" -eq 0 ]; then
        echo -e "   ${GREEN}✅ 모든 Playbook 문법 검사 통과${NC}"
        ((PASS++))
    else
        echo -e "   ${RED}❌ ${SYNTAX_ERRORS}개의 Playbook에서 문법 오류 발견${NC}"
        ((FAIL++))
    fi
else
    echo -e "   ${YELLOW}⚠️  ansible-playbook이 설치되지 않았습니다${NC}"
    echo -e "   ${CYAN}설치: pip install ansible${NC}"
    ((WARN++))
fi

# ──────────────────────────────────────────
# 4. 시크릿 유출 탐지 (gitleaks)
# ──────────────────────────────────────────
divider
echo -e "${BOLD}🔐 [4/5] 시크릿 유출 탐지 (gitleaks)${NC}"
echo ""

if command -v gitleaks &> /dev/null; then
    if gitleaks detect --source . --no-banner -v 2>/dev/null; then
        echo -e "   ${GREEN}✅ 시크릿 유출 없음${NC}"
        ((PASS++))
    else
        echo -e "   ${RED}❌ 시크릿 유출이 감지되었습니다! (위 내용 확인)${NC}"
        echo -e "   ${YELLOW}   → 커밋 전에 반드시 제거하세요${NC}"
        ((FAIL++))
    fi
else
    echo -e "   ${YELLOW}⚠️  gitleaks가 설치되지 않았습니다${NC}"
    echo -e "   ${CYAN}설치: brew install gitleaks${NC}"
    echo ""
    echo -e "   ${BLUE}대안: 수동으로 하드코딩된 시크릿을 검색합니다...${NC}"
    echo ""

    # 수동 패턴 매칭 (gitleaks 없을 때 대안)
    FOUND_SECRETS=0
    
    # 일반적인 시크릿 패턴 검색
    PATTERNS=(
        "password\s*[:=]"
        "api_key\s*[:=]"
        "secret\s*[:=]"
        "token\s*[:=]"
        "private_key"
        "AWS_ACCESS_KEY"
        "AWS_SECRET_KEY"
        "AKIA[0-9A-Z]{16}"
    )

    for pattern in "${PATTERNS[@]}"; do
        MATCHES=$(grep -rn -i "$pattern" --include="*.yml" --include="*.yaml" --include="*.cfg" --include="*.conf" --include="*.env" . 2>/dev/null | grep -v ".vault" | grep -v "example" | grep -v "vault_pass" | grep -v "README" | grep -v ".git/" || true)
        if [ -n "$MATCHES" ]; then
            echo -e "   ${YELLOW}⚠️  패턴 감지 [$pattern]:${NC}"
            echo "$MATCHES" | while read -r line; do
                echo -e "      ${line}"
            done
            ((FOUND_SECRETS++))
        fi
    done

    if [ "$FOUND_SECRETS" -eq 0 ]; then
        echo -e "   ${GREEN}✅ 의심스러운 시크릿 패턴 없음 (수동 검사)${NC}"
        ((PASS++))
    else
        echo -e ""
        echo -e "   ${YELLOW}⚠️  ${FOUND_SECRETS}개의 의심스러운 패턴이 감지되었습니다${NC}"
        echo -e "   ${YELLOW}   → Ansible Vault로 암호화되었는지 확인하세요${NC}"
        ((WARN++))
    fi
fi

# ──────────────────────────────────────────
# 5. 파일 권한 검사
# ──────────────────────────────────────────
divider
echo -e "${BOLD}🛡️  [5/5] 파일 권한 검사${NC}"
echo ""

PERM_ISSUES=0

# 민감한 파일이 너무 넓은 권한을 가지고 있는지 확인
SENSITIVE_FILES=$(find . -name "*.pem" -o -name "*.key" -o -name "vault_pass*" -o -name ".vault_pass*" 2>/dev/null || true)
if [ -n "$SENSITIVE_FILES" ]; then
    while IFS= read -r sfile; do
        PERMS=$(stat -f "%Lp" "$sfile" 2>/dev/null || stat -c "%a" "$sfile" 2>/dev/null)
        if [ "$PERMS" != "600" ] && [ "$PERMS" != "400" ]; then
            echo -e "   ${YELLOW}⚠️  $sfile 의 권한이 ${PERMS}입니다 (권장: 600)${NC}"
            ((PERM_ISSUES++))
        fi
    done <<< "$SENSITIVE_FILES"
fi

# .gitignore에 민감 파일이 포함되어 있는지 확인
if [ -f ".gitignore" ]; then
    MISSING_IGNORES=()
    for pattern in "*.pem" "*.key" ".vault_pass*" "vault_pass*" ".env"; do
        if ! grep -q "$pattern" .gitignore 2>/dev/null; then
            MISSING_IGNORES+=("$pattern")
        fi
    done
    if [ ${#MISSING_IGNORES[@]} -gt 0 ]; then
        echo -e "   ${YELLOW}⚠️  .gitignore에 다음 패턴 추가를 권장합니다:${NC}"
        for mi in "${MISSING_IGNORES[@]}"; do
            echo -e "      ${CYAN}$mi${NC}"
        done
        ((WARN++))
    fi
fi

if [ "$PERM_ISSUES" -eq 0 ]; then
    echo -e "   ${GREEN}✅ 파일 권한 검사 통과${NC}"
    ((PASS++))
else
    ((WARN++))
fi

# ──────────────────────────────────────────
# 결과 요약
# ──────────────────────────────────────────
divider
echo ""
echo -e "${BOLD}📊 검사 결과 요약${NC}"
echo ""
echo -e "   ${GREEN}✅ 통과: ${PASS}${NC}"
echo -e "   ${YELLOW}⚠️  경고: ${WARN}${NC}"
echo -e "   ${RED}❌ 실패: ${FAIL}${NC}"
echo ""

if [ "$FAIL" -gt 0 ]; then
    echo -e "${RED}${BOLD}❌ 보안 문제가 발견되었습니다. Push 전에 수정하세요!${NC}"
    exit 1
elif [ "$WARN" -gt 0 ]; then
    echo -e "${YELLOW}${BOLD}⚠️  경고가 있습니다. 확인 후 Push를 진행하세요.${NC}"
    exit 0
else
    echo -e "${GREEN}${BOLD}✅ 모든 보안 검사를 통과했습니다. Push 가능합니다!${NC}"
    exit 0
fi
