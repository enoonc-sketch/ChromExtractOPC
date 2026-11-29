#!/usr/bin/env python3
# -*- coding: utf-8 -*-
import io
import json
import os
import stat
import tempfile
import unittest
import zipfile
from unittest import mock

import backup_tools


class TestBackupSecurityP0(unittest.TestCase):
    def test_reject_symlink_entry(self):
        buf = io.BytesIO()
        with zipfile.ZipFile(buf, "w", zipfile.ZIP_DEFLATED) as z:
            zi = zipfile.ZipInfo("certs/evil_link")
            zi.create_system = 3  # Unix
            zi.external_attr = (stat.S_IFLNK | 0o777) << 16
            z.writestr(zi, b"/etc/passwd")

        buf.seek(0)
        with zipfile.ZipFile(buf, "r") as z:
            with self.assertRaises(backup_tools.BackupError) as ctx:
                backup_tools._safe_read_all(z)
        self.assertIn("符号链接", str(ctx.exception))

    def test_reject_entry_count_limit(self):
        buf = io.BytesIO()
        with zipfile.ZipFile(buf, "w", zipfile.ZIP_DEFLATED) as z:
            for i in range(4):
                z.writestr("logs/f%d.log" % i, b"ok")

        buf.seek(0)
        with mock.patch.dict(backup_tools.LIMITS, {"entries": 3}):
            with zipfile.ZipFile(buf, "r") as z:
                with self.assertRaises(backup_tools.BackupError) as ctx:
                    backup_tools._safe_read_all(z)
        self.assertIn("文件太多", str(ctx.exception))

    def test_reject_total_uncompressed_size_limit(self):
        buf = io.BytesIO()
        with zipfile.ZipFile(buf, "w", zipfile.ZIP_DEFLATED) as z:
            z.writestr("logs/a.log", b"A" * 60)
            z.writestr("logs/b.log", b"B" * 60)

        buf.seek(0)
        with mock.patch.dict(backup_tools.LIMITS, {"total": 100, "file": 100}):
            with zipfile.ZipFile(buf, "r") as z:
                with self.assertRaises(backup_tools.BackupError) as ctx:
                    backup_tools._safe_read_all(z)
        self.assertIn("太大", str(ctx.exception))

    def test_cross_machine_restore_clears_all_dpapi_fields_recursively(self):
        with tempfile.TemporaryDirectory() as tmp:
            src_dir = os.path.join(tmp, "src")
            dst_dir = os.path.join(tmp, "dst")
            os.makedirs(src_dir, exist_ok=True)
            os.makedirs(dst_dir, exist_ok=True)

            src_cfg_path = os.path.join(src_dir, "config.json")
            dst_cfg_path = os.path.join(dst_dir, "config.json")
            bak_path = os.path.join(tmp, "bak.zip")

            src_cfg = {
                "smtp_password": "dpapi:AAA_SMTP_SECRET",
                "alert_probes": [
                    {
                        "id": "p1",
                        "kind": "opcua",
                        "label": "GC-1",
                        "params": {
                            "endpoint": "opc.tcp://127.0.0.1:4840/ChromExtract",
                            "password_enc": "dpapi:BBB_PROBE_SECRET",
                        },
                    }
                ],
            }
            with open(src_cfg_path, "w", encoding="utf-8") as f:
                json.dump(src_cfg, f, ensure_ascii=False, indent=2)

            backup_tools.export_backup(
                bak_path,
                src_dir,
                src_cfg_path,
                password=None,
                machine="machine_A_id",
            )

            res = backup_tools.restore_backup(
                bak_path,
                dst_dir,
                dst_cfg_path,
                password=None,
                machine="machine_B_id",
            )

            self.assertTrue(res["smtp_cleared"])
            self.assertIn("smtp_password", res["dpapi_cleared"])
            self.assertIn("alert_probes[0].params.password_enc", res["dpapi_cleared"])

            with open(dst_cfg_path, "r", encoding="utf-8") as f:
                restored = json.load(f)
            self.assertEqual(restored["smtp_password"], "")
            self.assertEqual(restored["alert_probes"][0]["params"]["password_enc"], "")


if __name__ == "__main__":
    unittest.main()
