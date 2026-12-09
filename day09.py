from pathlib import Path
import sys

import iree.compiler as compiler
import iree.runtime as runtime
import numpy as np

board = np.array([list(row) for row in Path(sys.argv[1]).read_text().split()])
tiles = np.array(list("|-F7LJ#"))
cells = np.pad(board, 1, constant_values="#")[..., None]
state = (cells == tiles) | ((cells == ".") & (tiles != "#"))

ports = np.zeros((8, 1, 1, 7), np.float32)
neighbors = np.zeros((7, 3, 3, 8), np.float32)
for tile, openings in enumerate(("UD", "LR", "DR", "DL", "UR", "UL", "")):
    for d, (side, y, x) in enumerate(zip("URDL", (0, 1, 2, 1), (1, 2, 1, 0))):
        wanted = side in openings
        ports[2*d + wanted, 0, 0, tile] = 1
        if tile < 6:
            neighbors[tile, y, x, 2*((d+2) % 4) + wanted] = 1

source = Path(__file__).with_suffix(".mlir").read_text()
source = source.replace("xHxW", f"x{cells.shape[0]}x{cells.shape[1]}").replace("xHx", f"x{cells.shape[0]}x")
height, width = cells.shape[:2]
size = height * width
source += Path(__file__).with_name("day09-paths.mlir").read_text().replace("N", str(2*size))
binary = compiler.compile_str(source, input_type="tosa", target_backends=["llvm-cpu"],
                              extra_args=["--iree-llvmcpu-target-cpu=host"])
module = runtime.load_vm_flatbuffer(binary, driver="local-task")
domain = module.solve(state[None].astype(np.float32), ports, neighbors).to_host()[0].copy()
result = domain[1:-1, 1:-1]
y, x = np.indices(board.shape)
cost = result.astype(np.int64) @ [2, 3, 5, 7, 11, 13, 0]
print((cost * (result.sum(axis=-1) == 1) * (1 + y + 1000*x)).sum())

# Each cell has at most two forced neighbors. Walk in both directions.
active = cells[..., 0] != "#"
ids_grid = np.arange(size, dtype=np.int32).reshape(height, width)
offsets = np.array([-width, 1, width, -1], dtype=np.int32)
open_ports = ports[1::2, 0, 0].T
while True:
    counts = domain @ open_ports
    forced = (counts == domain.sum(axis=-1, keepdims=True)) & active[..., None]
    adjacency = np.where(forced, ids_grid[..., None] + offsets, size)
    adj = np.sort(adjacency, axis=-1)[..., :2].reshape(size, 2)
    # At an endpoint the missing direction stays put.
    adj = np.where(adj == size, ids_grid.reshape(-1, 1), adj)
    nodes = ids_grid.ravel()
    onward = (2*adj + (adj[adj, 0] == nodes[:, None])).astype(np.int32)
    stops = adj == nodes[:, None]
    walks = np.arange(2*size, dtype=np.int32).reshape(size, 2)
    successor = np.where(stops, walks, onward).reshape(1, -1)
    low = np.repeat(nodes, 2).reshape(1, -1, 1)
    for _ in range(size.bit_length()):
        successor, low = module.jump(successor, low)
    labels = low.to_host().reshape(height, width, 2).min(axis=-1)
    if np.unique(labels[active]).size == 1:
        break
    before = domain.copy()
    for d, (dy, dx) in enumerate(((-1, 0), (0, 1), (1, 0), (0, -1))):
        same = labels == np.roll(labels, (-dy, -dx), axis=(0, 1))
        domain *= ~(same[..., None] & ~forced[..., d, None] & open_ports[:, d].astype(bool))
    if np.array_equal(before, domain):
        break
    domain = module.solve(domain[None], ports, neighbors).to_host()[0].copy()
result = domain[1:-1, 1:-1]
if np.all(result.sum(axis=-1) == 1):
    if np.unique(labels[active]).size != 1:
        raise ValueError("The repaired board contains multiple loops")
    cost = result.astype(np.int64) @ [2, 3, 5, 7, 11, 13, 0]
    print((cost * (1 + y + 1000*x)).sum())
    sys.exit(0)

# Orient each usable edge. One directed circuit visits every trace exactly once.
from ortools.sat.python import cp_model

model = cp_model.CpModel()
arcs = []
choices = {}
directions = [(-1, 0), (0, 1), (1, 0), (0, -1)]
links = []
ids = {tuple(pos): i for i, pos in enumerate(np.argwhere(board != "#"))}
for (r, c), i in ids.items():
    shapes = np.flatnonzero(result[r, c, :6])
    choices[i] = {t: model.new_bool_var("") for t in shapes}
    model.add_exactly_one(choices[i].values())
    for d, (dy, dx) in enumerate(directions):
        j = ids.get((r + dy, c + dx))
        if j is None or j <= i:
            continue
        outgoing = [v for t, v in choices[i].items() if ports[2*d+1, 0, 0, t]]
        if not outgoing:
            continue
        forward, reverse = model.new_bool_var(""), model.new_bool_var("")
        arcs.extend([(i, j, forward), (j, i, reverse)])
        model.add(forward + reverse == sum(outgoing))
        links.append((j, (d+2) % 4, forward, reverse))

for j, d, forward, reverse in links:
    model.add(forward + reverse == sum(v for t, v in choices[j].items()
                                       if ports[2*d+1, 0, 0, t]))
model.add_circuit(arcs)
solver = cp_model.CpSolver()
solver.parameters.num_workers = 1
if solver.solve(model) not in (cp_model.FEASIBLE, cp_model.OPTIMAL):
    raise ValueError("No single circuit covers the board")
prices = [2, 3, 5, 7, 11, 13]
print(sum((1 + r + 1000*c) * prices[t] for (r, c), i in ids.items()
          for t, v in choices[i].items() if solver.value(v)))
