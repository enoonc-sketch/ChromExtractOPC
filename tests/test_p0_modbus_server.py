#!/usr/bin/env python3
# -*- coding: utf-8 -*-
import unittest

import modbus_server


class TestModbusServerP0(unittest.TestCase):
    def test_public_bind_without_whitelist_refuses_start(self):
        for host in ("0.0.0.0", "192.168.1.10"):
            with self.subTest(host=host):
                fw = modbus_server.ModbusForwarder(host=host, port=0, allow=[])
                with self.assertRaises(modbus_server.MapError) as ctx:
                    fw.start()
                self.assertIn("白名单", str(ctx.exception))


if __name__ == "__main__":
    unittest.main()
