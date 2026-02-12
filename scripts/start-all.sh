#!/bin/bash
# ========================================
#  HIIT 전체 개발 환경 실행 스크립트
#  사용법: ./scripts/start-all.sh
# ========================================

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
BE_DIR="$PROJECT_ROOT/HIIT_BE"
FE_DIR="$PROJECT_ROOT/HIIT_FE"

echo ""
echo "🔥🔥🔥 HIIT 개발 환경 시작 🔥🔥🔥"
echo "========================================"

# 1. MySQL 확인
echo ""
echo "📦 [1/4] MySQL 확인 중..."
if mysqladmin ping -h localhost -u hiit_user -phiit_password --silent 2>/dev/null; then
    echo "  ✅ MySQL 실행 중"
else
    echo "  ❌ MySQL이 실행되지 않았습니다!"
    echo "     시스템 설정 → MySQL → Start 버튼을 눌러주세요."
    exit 1
fi

# 2. 포트 정리
echo ""
echo "🔌 [2/4] 포트 8080 확인..."
PORT=8080
if lsof -ti:$PORT > /dev/null 2>&1; then
    echo "  ⚠️  포트 $PORT 사용 중 — 해제 중..."
    lsof -ti:$PORT | xargs kill -9 2>/dev/null || true
    sleep 1
fi
echo "  ✅ 포트 $PORT 사용 가능"

# 3. 백엔드 실행 (백그라운드)
echo ""
echo "🚀 [3/4] Spring Boot 백그라운드 실행..."
cd "$BE_DIR"
nohup ./gradlew bootRun --args='--spring.profiles.active=local' > "$PROJECT_ROOT/backend.log" 2>&1 &
BACKEND_PID=$!
echo "  ✅ 백엔드 PID: $BACKEND_PID"
echo "  📄 로그: $PROJECT_ROOT/backend.log"

# 4. 서버 IP 표시
echo ""
echo "📱 [4/4] 네트워크 정보"
SERVER_IP=$(ipconfig getifaddr en0 2>/dev/null || echo "알 수 없음")
echo "  ✅ 서버 IP: $SERVER_IP"
echo "  ✅ API URL: http://$SERVER_IP:$PORT"

# 5. 결과 요약
echo ""
echo "========================================"
echo "✅ 모든 서비스 실행 완료!"
echo ""
echo "  🖥  백엔드: http://$SERVER_IP:$PORT"
echo "  📄 로그 확인: tail -f $PROJECT_ROOT/backend.log"
echo "  🛑 전체 종료: ./scripts/stop-all.sh"
echo ""
echo "  💡 Xcode 열기: open $FE_DIR/HIIT.xcodeproj"
echo "========================================"
echo ""

# iOS APIClient에서 사용하는 IP가 현재 IP와 다르면 경고
CURRENT_IP_IN_CODE=$(grep -o 'http://[0-9.]*:8080' "$FE_DIR/HIIT/Config/Environment.swift" 2>/dev/null | head -1 | sed 's|http://||;s|:8080||')
if [ -n "$CURRENT_IP_IN_CODE" ] && [ "$CURRENT_IP_IN_CODE" != "$SERVER_IP" ]; then
    echo "  ⚠️  주의: Environment.swift의 IP($CURRENT_IP_IN_CODE)가"
    echo "     현재 Mac IP($SERVER_IP)와 다릅니다!"
    echo "     Environment.swift를 업데이트해주세요."
    echo ""
fi
