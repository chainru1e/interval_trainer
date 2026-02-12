#!/bin/bash
# ========================================
#  HIIT Backend 실행 스크립트
#  사용법: ./scripts/start-backend.sh
# ========================================

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
BE_DIR="$PROJECT_ROOT/HIIT_BE"

echo "🔥 HIIT Backend 시작..."
echo "========================================"

# 1. MySQL 상태 확인
echo "📦 MySQL 확인 중..."
if mysqladmin ping -h localhost -u hiit_user -phiit_password --silent 2>/dev/null; then
    echo "✅ MySQL 실행 중"
else
    echo "❌ MySQL이 실행되지 않았습니다!"
    echo "   시스템 설정 → MySQL → Start 버튼을 눌러주세요."
    exit 1
fi

# 2. 포트 8080 충돌 확인
PORT=8080
if lsof -ti:$PORT > /dev/null 2>&1; then
    echo "⚠️  포트 $PORT 이미 사용 중 — 기존 프로세스 종료..."
    lsof -ti:$PORT | xargs kill -9 2>/dev/null || true
    sleep 1
    echo "✅ 포트 $PORT 해제 완료"
fi

# 3. 백엔드 실행
echo "🚀 Spring Boot 실행 중..."
echo "   프로필: local"
echo "   포트: $PORT"
echo "========================================"

cd "$BE_DIR"
./gradlew bootRun --args='--spring.profiles.active=local' 2>&1
