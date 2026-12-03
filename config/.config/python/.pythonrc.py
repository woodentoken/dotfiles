# ~/.pythonrc.py
import os

print(f"loaded pythonrc from {os.path.abspath(__file__)}")

try:
    import numpy as np

    np.set_printoptions(precision=3, suppress=True)
except ImportError:
    pass

try:
    import pandas as pd

    pd.set_option("display.precision", 3)
except ImportError:
    pass


try:
    import polars as pl

    pl.Config.set_float_precision(3)  # digits after the decimal
    pl.Config.set_fmt_float("mixed")
except ImportError:
    pass

try:
    from rich import print
except ImportError:
    print("rich not installed, using default print function")
    pass
