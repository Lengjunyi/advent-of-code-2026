import sys
from math import prod

import numpy as np

ids, counts = np.unique(np.loadtxt(sys.argv[1], dtype=np.int64), return_counts=True)
ordered = ids[np.argsort(counts)]
print(*(prod(map(int, group)) for group in (ordered[-3:], ordered[:3])), sep="\n")
