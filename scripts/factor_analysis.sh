#!/bin/bash
#================================================================
# AlphaHunter 量化因子分析脚本
# 基于DataSmith的股票数据进行因子分析
#================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA_DIR="$SCRIPT_DIR/../../data-engineer/data"
REPORT_DIR="$SCRIPT_DIR/../reports"
LOG_DIR="$SCRIPT_DIR/../logs"
MODEL_DIR="$SCRIPT_DIR/../models"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

source "$SCRIPT_DIR/../../data-engineer/config/push_config.sh"

[ ! -d "$REPORT_DIR" ] && mkdir -p "$REPORT_DIR"
[ ! -d "$LOG_DIR" ] && mkdir -p "$LOG_DIR"
[ ! -d "$MODEL_DIR" ] && mkdir -p "$MODEL_DIR"

log_info() { echo "[$TIMESTAMP] [INFO] $1" >> "$LOG_DIR/factor_analysis.log"; }
log_error() { echo "[$TIMESTAMP] [ERROR] $1" >> "$LOG_DIR/factor_analysis.log"; }

#================================================================
# 因子分析
#================================================================
analyze_factors() {
    python3 << 'EOF'
import pandas as pd
import numpy as np
import glob
import os
import json
from datetime import datetime

DATA_DIR = "/root/.openclaw/workspace/data-engineer/data"

# 读取所有股票数据
stocks_data = []

for f in glob.glob(f"{DATA_DIR}/*.csv"):
    try:
        df = pd.read_csv(f)
        if len(df) >= 20:  # 需要至少20天数据
            symbol = os.path.basename(f).split("_")[0]
            
            latest = df.iloc[-1]
            
            # 计算因子
            # 1. 动量因子 (5日收益率)
            returns_5d = (df['close'].iloc[-1] / df['close'].iloc[-6] - 1) * 100 if len(df) >= 6 else 0
            
            # 2. 波动率因子 (20日标准差)
            volatility = df['close'].tail(20).pct_change().std() * 100 if len(df) >= 20 else 0
            
            # 3. 趋势因子 (收盘价 vs MA20)
            ma20 = df['close'].tail(20).mean()
            trend = ((latest['close'] / ma20) - 1) * 100 if pd.notna(ma20) and ma20 > 0 else 0
            
            # 4. 成交量因子 (今日成交量 vs 10日平均)
            vol_avg = df['volume'].tail(10).mean()
            vol_ratio = (latest['volume'] / vol_avg) if vol_avg > 0 else 1
            
            # 5. RSI因子
            if 'RSI' in df.columns:
                rsi = df['RSI'].iloc[-1]
            else:
                # 手动计算RSI
                delta = df['close'].diff()
                gain = delta.where(delta > 0, 0).rolling(14).mean()
                loss = (-delta.where(delta < 0, 0)).rolling(14).mean()
                rs = gain / loss
                rsi = (100 - (100 / (1 + rs))).iloc[-1] if pd.notna(rs.iloc[-1]) else 50
            
            # 综合评分
            score = 0
            if returns_5d > 0: score += 20
            if volatility < 5: score += 15
            if trend > 0: score += 25
            if vol_ratio > 1.5: score += 20
            if 40 < rsi < 60: score += 20  # 适中区间
            
            stocks_data.append({
                "symbol": symbol,
                "close": float(latest['close']),
                "returns_5d": round(returns_5d, 2),
                "volatility": round(volatility, 2),
                "trend": round(trend, 2),
                "vol_ratio": round(vol_ratio, 2),
                "rsi": round(rsi, 1),
                "score": int(score)
            })
    except Exception as e:
        pass

# 按评分排序
stocks_data.sort(key=lambda x: x['score'], reverse=True)

# 生成信号
signals = []
for s in stocks_data:
    signal = "观望"
    if s['score'] >= 75:
        signal = "强烈买入📈"
    elif s['score'] >= 60:
        signal = "适度买入✅"
    elif s['score'] <= 25:
        signal = "注意风险⚠️"
    s['signal'] = signal
    signals.append(s)

# 保存分析结果
result_file = f"/root/.openclaw/workspace/quant-researcher/reports/factor_analysis_{datetime.now().strftime('%Y%m%d')}.json"
with open(result_file, 'w', encoding='utf-8') as f:
    json.dump(signals, f, ensure_ascii=False, indent=2)

# 输出Top5和Bottom5
top5 = signals[:5]
bottom5 = signals[-5:] if len(signals) >= 5 else signals[-1:]

print("SUCCESS")
print("TOP5:" + ",".join([f"{s['symbol']}:{s['score']}:{s['signal']}" for s in top5]))
print("BOTTOM5:" + ",".join([f"{s['symbol']}:{s['score']}:{s['signal']}" for s in bottom5]))
print(f"TOTAL:{len(signals)}")

EOF
}

#================================================================
# 主流程
#================================================================
main() {
    log_info "========== AlphaHunter 因子分析开始 =========="
    
    result=$(analyze_factors)
    
    if [[ "$result" == SUCCESS* ]]; then
        # 解析结果
        top_line=$(echo "$result" | grep "^TOP5")
        bottom_line=$(echo "$result" | grep "^BOTTOM5")
        total_line=$(echo "$result" | grep "^TOTAL")
        
        top=$(echo "$top_line" | cut -d: -f2-)
        bottom=$(echo "$bottom_line" | cut -d: -f2-)
        total=$(echo "$total_line" | cut -d: -f2)
        
        # 生成飞书消息
        message="【AlphaHunter 因子分析报告】
$TIMESTAMP
═══════════════════════════════

📈 强势股票 TOP5：
"
        
        IFS=',' read -ra TOP <<< "$top"
        for item in "${TOP[@]}"; do
            IFS=':' read -r sym score signal <<< "$item"
            message+="\n$sym | 评分:$score | $signal"
        done
        
        message+="\n\n⚠️ 弱势股票：
"
        
        IFS=',' read -ra BOTTOM <<< "$bottom"
        for item in "${BOTTOM[@]}"; do
            IFS=':' read -r sym score signal <<< "$item"
            message+="\n$sym | 评分:$score | $signal"
        done
        
        message+="\n═══════════════════════════════"
        message+="\n分析股票总数: $total"
        message+="\n因子: 动量/波动率/趋势/成交量/RSI"
        
        # 推送
        curl -s -X POST "$FEISHU_WEBHOOK" \
            -H "Content-Type: application/json" \
            -d "{\"msg_type\": \"text\", \"content\": {\"text\": \"$message\"}}" \
            > /dev/null 2>&1 &
        
        log_info "因子分析完成: $total 只股票"
        echo "✅ 因子分析完成: $total 只股票"
    else
        log_error "因子分析失败"
        echo "❌ 因子分析失败"
    fi
    
    log_info "========== AlphaHunter 因子分析完成 =========="
}

main "$@"
