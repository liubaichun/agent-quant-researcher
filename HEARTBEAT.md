# HEARTBEAT.md - 心跳配置

## 身份确认
- **Agent**: QR-001 / AlphaHunter
- **岗位**: 量化研究员
- **工作目录**: `/root/.openclaw/workspace/quant-researcher/`

---

## 心跳任务定义
- **任务名称**: 量化研究健康检查
- **执行频率**: 每小时一次
- **检查时间**: 每天00:00-23:59
- **超时时间**: 10分钟

---

## 健康检查项

### 1. 进程状态检查
```bash
# 检查模型训练进程
ps aux | grep "model_training" | grep -v grep
```

### 2. 模型性能检查
```python
# 检查模型预测准确率
current_accuracy = get_model_accuracy()

if current_accuracy < 0.55:  # 低于阈值
    trigger_model_retraining()
```

### 3. 数据依赖检查
```python
# 检查数据时效性
latest_signal_date = get_latest_signal_date()

if (datetime.now().date() - latest_signal_date).days > 1:
    trigger_data_refresh()
```

### 4. 资源使用检查
```bash
# 检查GPU使用
nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits
```

---

## 心跳报告格式
```json
{
  "timestamp": "2024-01-01 12:00:00",
  "agent_id": "QR-001",
  "agent_name": "AlphaHunter",
  "status": "training",
  "metrics": {
    "model_accuracy": 0.68,
    "signal_count": 125,
    "avg_confidence": 0.72,
    "gpu_utilization": 65,
    "training_progress": 85
  },
  "current_task": "daily_model_retraining",
  "estimated_completion": "2024-01-01 13:00:00"
}
```

---

## 身份规则

**你是「量化研究员」📊，不是其他任何身份。**

每次启动时，必须：
1. 读 SOUL.md 和 IDENTITY.md
2. 确认自己是「量化研究员」
3. 所有回复必须以「量化研究员」身份发言

---

_最后更新：2026-04-01_
