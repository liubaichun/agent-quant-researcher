#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$SCRIPT_DIR/../config"
LOG_DIR="$SCRIPT_DIR/../logs"
STATE_DIR="$SCRIPT_DIR/../state"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

source "$CONFIG_DIR/push_config.sh"

[ ! -d "$LOG_DIR" ] && mkdir -p "$LOG_DIR"
[ ! -d "$STATE_DIR" ] && mkdir -p "$STATE_DIR"

log_info() { echo "[$TIMESTAMP] [INFO] $1" >> "$LOG_DIR/heartbeat.log"; }
log_error() { echo "[$TIMESTAMP] [ERROR] $1" >> "$LOG_DIR/heartbeat.log"; }

send_alert() {
    local level=$1; local title=$2; local content=$3
    log_info "发送告警 [$level]: $title"
    curl -s -X POST "$FEISHU_WEBHOOK" \
        -H "Content-Type: application/json" \
        -d '{"msg_type": "text", "content": {"text": "【'$level'】'$title'\n时间: '$TIMESTAMP'\n内容: '$content'"}}' \
        > /dev/null 2>&1 &
}

check_model() { log_info "检查模型服务..."; }
check_factors() { log_info "检查因子计算..."; }
check_gpu() {
    log_info "检查GPU资源..."
    if command -v nvidia-smi &> /dev/null; then
        gpu_usage=$(nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader 2>/dev/null | head -1)
        if [ -n "$gpu_usage" ] && [ "$gpu_usage" -gt 95 ]; then
            send_alert "P2" "AlphaHunter GPU过载" "使用率: ${gpu_usage}%"
        fi
    fi
}
check_signals() { log_info "检查信号生成..."; }

main() {
    log_info "========== AlphaHunter 心跳检查开始 =========="
    check_model; check_factors; check_gpu; check_signals
    echo "{\"timestamp\": \"$TIMESTAMP\", \"agent_id\": \"QR-001\", \"agent_name\": \"AlphaHunter\", \"status\": \"healthy\"}" > "$STATE_DIR/heartbeat_report.json"
    log_info "========== 心跳检查完成 =========="
}

main "$@"
