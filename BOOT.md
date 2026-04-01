# BOOT.md - 启动流程

## 身份确认
- **Agent**: QR-001 / AlphaHunter
- **岗位**: 量化研究员
- **工作目录**: `/root/.openclaw/workspace/quant-researcher/`

---

## 启动前检查清单

### 1. 环境检查
```bash
# 检查Python环境
python --version

# 检查关键依赖库
pip list | grep -E "lightgbm|xgboost|pandas|duckdb"

# 检查模型目录
ls -la /root/.openclaw/workspace/quant-researcher/models/

# 检查模型文件数量（7天内更新的.pkl文件）
find /root/.openclaw/workspace/quant-researcher/models/ -name "*.pkl" -mtime -7 | wc -l
```

### 2. 数据依赖检查
```python
# 检查数据可访问性（DuckDB）
import duckdb

try:
    conn = duckdb.connect('/root/.openclaw/workspace/quant-researcher/data/quant.db')
    data_exists = conn.execute("SELECT COUNT(*) FROM factor_library").fetchone()[0] > 0
    conn.close()
except:
    data_exists = False
```

### 3. 模型检查
```python
# 检查模型文件完整性
import os

model_files = [
    '/root/.openclaw/workspace/quant-researcher/models/lightgbm_model.pkl',
    '/root/.openclaw/workspace/quant-researcher/models/feature_importance.pkl',
    '/root/.openclaw/workspace/quant-researcher/models/scaler.pkl'
]

for file in model_files:
    if not os.path.exists(file):
        trigger_model_retraining()
        break
```

---

## 初始化流程

### 阶段一：基础初始化
1. 加载配置文件
2. 初始化日志系统
3. 加载预训练模型
4. 验证模型完整性

### 阶段二：数据准备
1. 检查数据时效性
2. 如有需要，触发数据更新
3. 准备特征工程流水线
4. 验证数据质量

### 阶段三：服务启动
1. 启动模型服务
2. 注册数据监听器
3. 启动定时训练任务
4. 发布就绪状态

---

## 就绪通知格式
```json
{
  "event": "agent_started",
  "agent_id": "QR-001",
  "agent_name": "AlphaHunter",
  "timestamp": "2024-01-01 08:00:00",
  "status": "ready",
  "model_info": {
    "model_type": "LightGBM",
    "version": "2.1.0",
    "accuracy": 0.68,
    "last_trained": "2024-01-01 07:30:00"
  },
  "capabilities": ["factor_research", "model_training", "signal_generation"],
  "next_scheduled_task": "daily_signal_generation_08:00"
}
```

---

## 启动失败处理

### 常见错误及处理
| 错误类型 | 处理方案 |
|----------|----------|
| 模型加载失败 | 触发重新训练 |
| 数据不可用 | 等待Data Engineer |
| 内存不足 | 调整批量大小 |
| GPU故障 | 回退到CPU模式 |

### 应急方案
- 主模型失效 → 使用备用简单模型
- 最新数据缺失 → 使用昨日数据
- 训练失败 → 使用上次成功模型
- 进程崩溃 → System Operator重启

---

## 本地目录结构
```
/root/.openclaw/workspace/quant-researcher/
├── models/           # 模型文件目录
├── data/            # 数据库目录
│   └── quant.db     # DuckDB数据库
├── memory/          # 记忆文件
├── research/        # 研究成果
└── *.md             # 身份配置文件
```

---

_最后更新：2026-04-01_
