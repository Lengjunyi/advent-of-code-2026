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

Haskell：将每行编码为任意精度整数。对边长 `d`，将相距 `d` 行的两个位图及各自右移 `d` 位的结果取交集，再用 `popCount` 统计正方形。

```sh
runghc day03.hs < input03.txt
```

第一部分示例：间隔排列的 3×3 棵树有 `5` 个正方形，填满树的 5×5 地图有 `30` 个。
