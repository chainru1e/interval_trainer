#!/bin/bash
# ========================================
#  HIIT 전체 서비스 종료 스크립트
#  사용법: ./scripts/stop-all.sh
# ========================================

echo ""
echo "🛑 HIIT 서비스 종료 중..."
echo "========================================"

# 포트 8080 (Spring Boot)
PORT=8080
if lsof -ti:$PORT > /dev/null 2>&1; then
    echo "  🔸 포트 $PORT (백엔드) 종료 중..."
    lsof -ti:$PORT | xargs kill -9 2>/dev/null || true
    echo "  ✅ 백엔드 종료 완료"
else
    echo "  ℹ️  백엔드가 실행 중이 아닙니다"
fi

# Gradle daemon 종료 (선택)
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
BE_DIR="$PROJECT_ROOT/HIIT_BE"

if [ -f "$BE_DIR/gradlew" ]; then
    echo "  🔸 Gradle daemon 종료 중..."
    cd "$BE_DIR" && ./gradlew --stop 2>/dev/null || true
    echo "  ✅ Gradle daemon 종료 완료"
fi

echo ""
echo "========================================"
echo "✅ 모든 서비스 종료 완료!"
echo "========================================"
echo ""
