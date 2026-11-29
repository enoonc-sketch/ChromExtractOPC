#!/usr/bin/env python3
# -*- coding: utf-8 -*-
import types
import unittest

import web_settings


class TestWebSettingsPublicViewP0(unittest.TestCase):
    def test_public_view_strips_probe_password_enc_and_sets_flag(self):
        cfg_mod = types.SimpleNamespace(
            DEFAULT_CONFIG={
                "web_ui": True,
                "web_host": "127.0.0.1",
                "web_port": 8840,
                "web_https": "auto",
                "web_cert_file": "",
                "web_key_file": "",
                "alert_probes": [],
            }
        )
        raw = {
            "users": {"admin": "pbkdf2:sha256:fakehash"},
            "smtp_password": "dpapi:FAKE_SMTP_SECRET",
            "alert_probes": [
                {
                    "id": "p1",
                    "kind": "opcua",
                    "label": "OPC-With-PW",
                    "params": {
                        "endpoint": "opc.tcp://127.0.0.1:4840/ChromExtract",
                        "username": "op",
                        "password_enc": "dpapi:FAKE_PROBE_SECRET",
                    },
                },
                {
                    "id": "p2",
                    "kind": "opcua",
                    "label": "OPC-No-PW",
                    "params": {
                        "endpoint": "opc.tcp://127.0.0.1:4840/ChromExtract",
                    },
                },
            ],
        }

        view = web_settings._public_view(raw, cfg_mod)

        self.assertNotIn("smtp_password", view)
        self.assertTrue(view["smtp_password_set"])
        self.assertEqual(view["users"], ["admin"])

        probes = view["alert_probes"]
        self.assertEqual(len(probes), 2)

        p1_params = probes[0]["params"]
        self.assertNotIn("password_enc", p1_params)
        self.assertNotIn("password", p1_params)
        self.assertIs(p1_params["password_set"], True)

        p2_params = probes[1]["params"]
        self.assertNotIn("password_enc", p2_params)
        self.assertIs(p2_params["password_set"], False)

        # 确保原始 raw 未被原地篡改
        self.assertEqual(raw["alert_probes"][0]["params"]["password_enc"], "dpapi:FAKE_PROBE_SECRET")


if __name__ == "__main__":
    unittest.main()
