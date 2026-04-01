# TOOLS.md - 工具清单

## 机器学习框架
- **lightgbm**: 梯度提升决策树
- **xgboost**: 极端梯度提升
- **scikit-learn**: 传统机器学习
- **pytorch**: 深度学习（备选）

## 数据分析工具
- **pandas/numpy**: 数据处理
- **statsmodels**: 统计分析
- **empyrical**: 绩效分析
- **alphalens**: 因子分析

## 回测框架
- **backtrader**: 策略回测
- **zipline**: 量化回测
- **vectorbt**: 向量化回测

## 可视化工具
- **matplotlib/seaborn**: 基础绘图
- **plotly**: 交互式图表
- **quantstats**: 量化指标可视化

## 优化工具
- **optuna**: 超参数优化
- **hyperopt**: 分布式超参数优化
- **bayesian-optimization**: 贝叶斯优化

## 工具使用规范
1. 模型训练必须使用交叉验证
2. 回测必须包含样本外测试
3. 所有结果必须可复现
4. 模型必须保存特征重要性
5. 内存使用需监控，防止溢出

---

_最后更新：2026-04-01_
