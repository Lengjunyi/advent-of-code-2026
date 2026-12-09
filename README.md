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

SQLite：两部分共用递归 CTE 和按键逻辑，`printf('%o', value)` 实现八进制按钮。第一部分限制三步；第二部分限制数值为 `0–9999`，步数固定为零，使 `UNION` 按数值去重并扩展至没有新状态。

```sh
sqlite3 /tmp/aoc2026-day05.db < day05.sql
```

从当前目录的 `input05.txt` 读取按钮；每次运行重建 `states`、`buttons` 表。去重后的两部分状态均保存在 `states(part, value)` 中，依次输出两部分答案。官方示例：`4268`、`35332647`。

## Day 6 · Obscured Airfield

Perl：任选一个角，从 `(0,0)` 开始按 `x+y` 逐条对角线铺坐标。每层先放内部点（两个前驱的共同未放置邻居），再放轴上的边界点（唯一前驱的剩余未放置邻居）。遍历一次得到整张网格；输出中心灯，再利用灯 `1→2` 的已知坐标差 `(-18,29)`，按绝对值匹配两轴、按符号确定朝向和平移，输出灯 `2026` 的坐标。时间与空间均为 `O(V+E)`。

```sh
perl day06.pl < input06.txt
```

第一部分官方示例：`6`。

第二部分沿用三个定位点的参数格式，实际只需前两点（两轴差值非零且绝对值不同）；官方示例可用 `perl day06.pl 11 20 10 22 12 20 7 < sample.txt`，输出 `6` 和 `12,22`。

## Day 7 · Lava Flows

Prolog：Python helper 只将原输入翻译成 `at(P_A, (x,y))`、`from(P_B, (dx,dy), P_A)`、`between(P_C, (P_A,P_B))` 调用，填入 `day07.template.pl` 模板。三个谓词的语义、约束库和输出逻辑均在 Prolog 模板中，坐标关系交给 `CLP(Q)` 求解。保留同名地点的全部约束，支持反向推导和循环关系，有理数精确计算。

```sh
python3 day07.py < input07.txt > /tmp/aoc2026-day07.pl
swipl -q -s /tmp/aoc2026-day07.pl
```

第一部分官方示例：`10185,13797`。生成的 Prolog 程序包含个人输入，不提交到仓库。

固定依次输出 `SHOVEL` 和 `X` 的坐标，对应两部分答案。

## Day 8 · Word Pass

Clojure（Babashka）：用惰性的 `range` 和 `map` 按需计算密码字符，不生成前缀。对于种子之后的位置，使用整数平方根找到其所属追加步骤，再反向映射到更早的位置，直到落入种子。任意精度整数避免大位置舍入误差。

```sh
bb day08.clj < input08.txt
```

第一部分官方示例：`dceacbed`。

第二部分只将起点增加 `100000000000000`；共用同一按需索引函数，固定依次输出两部分密码。

## Day 9 · Peaceful Parlor

TOSA（IREE LLVM CPU）：用 1×1 卷积收集各方向的接口状态，用 3×3 卷积检查四个邻格。损坏格从六种候选形状开始，反复删除无法与邻格候选匹配的形状；相邻接口必须同时连接或同时不连接。边界外视为障碍，收敛后只对唯一确定的格子计算 `基础时间 × (行号 + 1000 × (列号−1))`（行列从一开始）。

```sh
python -m pip install numpy iree-base-compiler iree-base-runtime ortools
python day09.py input09.txt
```

第一部分官方示例：`290521`、`50104`、`1853455`。

第二部分沿已确定的线路用 TOSA gather 倍增传播最小编号，排除会提前闭环的候选，再运行卷积。个人输入仅靠传播即可确定全部格子。其他输入若仍有歧义，才调用 OR-Tools。程序依次打印两部分耗时。
