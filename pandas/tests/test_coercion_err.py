import pandas as pd
import numpy as np
import pytest

def test_ix_positional_assignment_no_coercion():
    df = pd.DataFrame(
        {
            'timestamp': [1413840976, 1413842580, 1413760580],
            'delta': [1174, 904, 161],
            'elapsed': [7673, 9277, 1470]
        }
    )

    df_expected = df.copy()

    # Named column assignment - works
    df_expected['timestamp'] = pd.to_datetime(df['timestamp'], unit='s')

    # Positional assignment with .ix should match
    df_result = df.copy()
    df_result.ix[:, 0] = pd.to_datetime(df['timestamp'], unit='s')

    # Ensure other columns are not coerced to datetime
    assert df_result['delta'].dtype == df['delta'].dtype
    assert df_result['elapsed'].dtype == df['elapsed'].dtype
    pd.testing.assert_series_equal(df_result['timestamp'], df_expected['timestamp'])
