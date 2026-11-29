#!/usr/bin/env python3
# -*- coding: utf-8 -*-
import array
import unittest

import chrom_core


class TestChromCoreP0(unittest.TestCase):
    def test_downsample_minmax_preserves_spike_and_last_point(self):
        n = 100_000
        data = [0.0] * n
        data[50003] = 1000.0

        idx = chrom_core._downsample_minmax_indices(data, 2000)

        self.assertLessEqual(len(idx), 2000)
        self.assertEqual(idx[0], 0)
        self.assertEqual(idx[-1], n - 1)
        self.assertIn(50003, idx)
        self.assertEqual(idx, sorted(idx))

        sampled_vals = [data[i] for i in idx]
        self.assertIn(1000.0, sampled_vals)

    def test_to_series_conversion_factor_applied(self):
        info = {
            "sample_period": 1.0,
            "base_freq": 0.0,
            "delay": 0.0,
            "unit_mult": 0.5,
            "y_mult": 2.0,
            "conversion_factor": 1.5,
            "x_mult": 1.0,
            "data": array.array("i", [1000]),
        }
        _t, _tx, raw, uv, val = chrom_core.to_series(info)

        self.assertEqual(raw, [1000])
        self.assertAlmostEqual(uv[0], 500.0, places=6)
        self.assertAlmostEqual(val[0], 1500.0, places=6)

    def test_to_series_conversion_factor_zero_defaults_to_one(self):
        info = {
            "sample_period": 1.0,
            "base_freq": 0.0,
            "delay": 0.0,
            "unit_mult": 0.5,
            "y_mult": 2.0,
            "conversion_factor": 0.0,
            "x_mult": 1.0,
            "data": array.array("i", [1000]),
        }
        _t, _tx, _raw, uv, val = chrom_core.to_series(info)

        self.assertAlmostEqual(uv[0], 500.0, places=6)
        self.assertAlmostEqual(val[0], 1000.0, places=6)

    def test_to_series_sample_period_zero_fallback_base_freq(self):
        info = {
            "sample_period": 0.0,
            "base_freq": 2.0,
            "delay": 10.0,
            "unit_mult": 1.0,
            "y_mult": 1.0,
            "conversion_factor": 1.0,
            "x_mult": 1.0,
            "data": array.array("i", [1, 2, 3]),
        }
        t, _tx, _raw, _uv, _val = chrom_core.to_series(info)

        self.assertEqual(len(t), 3)
        self.assertAlmostEqual(t[0], 10.0, places=6)
        self.assertAlmostEqual(t[1], 10.5, places=6)
        self.assertAlmostEqual(t[2], 11.0, places=6)


if __name__ == "__main__":
    unittest.main()
