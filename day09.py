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
binary = compiler.compile_str(source, input_type="tosa", target_backends=["llvm-cpu"],
                              extra_args=["--iree-llvmcpu-target-cpu=host"])
module = runtime.load_vm_flatbuffer(binary, driver="local-task")
result = module.solve(state[None].astype(np.float32), ports, neighbors).to_host()[0, 1:-1, 1:-1]
y, x = np.indices(board.shape)
cost = result.astype(np.int64) @ [2, 3, 5, 7, 11, 13, 0]
print((cost * (result.sum(axis=-1) == 1) * (1 + y + 1000*x)).sum())
