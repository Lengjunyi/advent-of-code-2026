import sys
from math import prod

import numpy as np

ids, counts = np.unique(np.loadtxt(sys.argv[1], dtype=np.int64), return_counts=True)
print(prod(map(int, ids[np.argsort(counts)[-3:]])))
