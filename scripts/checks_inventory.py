#!/usr/bin/env python3
"""Offline tests for an allowlisted public inventory, not a hardware probe."""
import importlib.util
import json
import unittest


class InventoryTests(unittest.TestCase):
    def module(self):
        spec = importlib.util.find_spec('collect_inventory')
        self.assertIsNotNone(spec, 'public inventory collector is not implemented')
        assert spec is not None and spec.loader is not None
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        return module

    def test_cpu_and_boot_inventory_excludes_persistent_identifiers(self):
        files = {
            '/proc/cpuinfo': 'processor : 0\nmodel name : Test CPU\nmicrocode : 0x38\nphysical id : 0\ncore id : 0\nSerial : PRIVATE-SERIAL\n',
            '/proc/cmdline': 'root=UUID=PRIVATE-ROOT-ID quiet dis_ucode_ldr',
            '/sys/devices/system/cpu/online': '0',
        }
        def read(path):
            if path not in files:
                raise FileNotFoundError(path)
            return files[path]
        result = self.module().collect(read=read)
        self.assertEqual(result['cpu']['models'], ['Test CPU'])
        self.assertEqual(result['cpu']['microcodes'], ['0x38'])
        self.assertTrue(result['boot']['linux_microcode_loader_disabled'])
        self.assertEqual(result['cpu']['online_mask'], '0')
        self.assertNotIn('PRIVATE', json.dumps(result))


    def test_board_and_timebase_inventory_does_not_claim_physical_identity(self):
        files = {
            '/sys/class/dmi/id/board_name': 'X99-P4',
            '/sys/class/dmi/id/board_version': 'V8.2',
            '/sys/devices/system/clocksource/clocksource0/current_clocksource': 'tsc',
            '/sys/devices/system/clocksource/clocksource0/available_clocksource': 'tsc hpet acpi_pm',
            '/proc/sys/kernel/osrelease': 'test-kernel',
        }
        def read(path):
            if path not in files:
                raise PermissionError(path)
            return files[path]
        result = self.module().collect(read=read)
        self.assertIn('dmi', result)
        self.assertEqual(result['dmi']['board_name'], 'X99-P4')
        self.assertEqual(result['dmi']['board_version'], 'V8.2')
        self.assertEqual(result['timebase']['current_clocksource'], 'tsc')
        self.assertFalse(result['timebase']['independence_validated'])
        self.assertIsNone(result['physical_pll'])
        self.assertIsNone(result['boot']['linux_microcode_loader_disabled'])
        self.assertIsNone(result['dmi']['bios_version'])
        self.assertIn('/sys/class/dmi/id/bios_version', result['unavailable'])


if __name__ == '__main__':
    unittest.main()
