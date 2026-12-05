# Advent of Code 2026

## Day 1 · Dusty Shed

统计 ID 的出现次数，依次输出最常见和最少见的三个 ID 的乘积。

```sh
python -m pip install -r requirements.txt
python day01.py input01.txt
```

官方示例：`186276`。个人输入不提交到仓库。

## Day 2 · Fulminating Farmland

用 `std::accumulate` 和 lambda 按顺序累积位置，每步前进 1–6 格。
第二部分按 `r → v → b → g → y → o` 分组重排：同色移动 6 格，耗尽后选择剩余颜色中距离最远的颜色。依次输出两部分答案。

```sh
c++ -std=c++17 -O2 day02.cpp -o /tmp/aoc2026-day02
/tmp/aoc2026-day02 < input02.txt
```

第一部分官方示例：`obbvb → 16`、`roygbv → 11`、`vbgyor → 30`、`vvvvvv → 35`。
第二部分官方示例：`rybryb → 32`、`vrvbvg → 33`、`groovyyoyo → 55`。

## Day 3 · Foggy Forest

Haskell：两部分共用树对枚举。只保留方向满足 `dx > 0 && dy >= 0` 的边，将边向量旋转 90° 得到另外两个顶点，用 `Data.Set` 检查是否有树。每个正方形恰好计数一次。第一部分筛选 `dy == 0`，第二部分保留全部。

```sh
runghc day03.hs < input03.txt
```

第一部分示例：间隔排列的 3×3 棵树有 `5` 个正方形，填满树的 5×5 地图有 `30` 个。

若有 `T` 棵树，时间复杂度为 `O(T² log T)`；共享列表保存找到的有向正方形是否对齐。依次输出两部分答案。

第二部分示例：间隔排列的 3×3 棵树有 `6` 个正方形，填满树的 7×7 地图有 `196` 个。

## Day 4 · Perilous Pier

Ruby：从小到大枚举周期 `k`，忽略 `?`，检查下标模 `k` 相同的已知颜色是否一致。每行最坏 `O(n²)` 时间、`O(n)` 额外空间。

```sh
ruby day04.rb < input04.txt
```

第一部分官方示例：`16`。

第二部分将所有条码直接拼接，再求最短周期。依次输出两部分答案。

## Day 5 · Rhythmic Factory

SQLite：按钮与状态存入表，`INSERT OR IGNORE ... SELECT` 每轮展开一次按键，保留旧状态并用主键去重。执行三轮后求和；`printf('%o', value)` 实现八进制按钮。

```sh
sqlite3 /tmp/aoc2026-day05.db < day05.sql
```

从当前目录的 `input05.txt` 读取按钮；每次运行重建该数据库中的 `states`、`buttons` 表及 `next_states` 视图。官方示例：`4268`。

第二部分为 `0–9999` 预计算有效按键转移，用递归 CTE 的 `UNION` 去重并扩展至没有新状态，最终可达数字写回 `states` 表。超出四位的操作无需新增状态。依次输出两部分答案；第二部分官方示例：`35332647`。
