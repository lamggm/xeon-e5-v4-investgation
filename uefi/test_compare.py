import io
import unittest
from contextlib import redirect_stdout
from datetime import datetime, timezone

import compare


def record(text):
    return ("XD4-UEFI-1\nrtc=2026-12-21T12:00:00\ncpuid=0x406f1\napic=0\n" +
            text + "end=1\n").encode().ljust(1023, b' ') + b'\n'


class Snapshot(unittest.TestCase):
    def test_truncated_or_uninitialized(self):
        for value in [b'', b'XD4-UEFI-1\npending\n'.ljust(1024),
                      record('hypervisor=0\nscope=E5-2680_v4_BSP\n')]:
            with self.assertRaises((KeyError, ValueError)):
                compare.parse(value)

    def test_guest(self):
        guest = record("hypervisor=1\nscope=CPUID_only\n")
        self.assertEqual(compare.parse(guest)['scope'], 'CPUID_only')
        with self.assertRaises(ValueError):
            compare.parse(guest.replace(b'end=1', b'end=2'))

    def test_native_fixture(self):
        # Synthetic values for testing normalization. No CPU access.
        fields = "".join(f"{hex(i)}=0x{i:016x}\n" for i in compare.REGS)
        data = record('hypervisor=0\nscope=E5-2680_v4_BSP\n'+fields)
        output = io.StringIO()
        with redirect_stdout(output):
            compare.compare(compare.parse(data), {'0xce':'0xce','0x610':'0x0'}, '?')
        self.assertIn(' igual', output.getvalue())
        self.assertIn(' diferente', output.getvalue())
        self.assertIn('indisponível', output.getvalue())
        with self.assertRaises(ValueError):
            compare.parse(data.replace(b'0x406f1', b'0x306f2'))

    def test_age(self):
        rtc = '2026-12-21T12:00:00'
        seconds = datetime.fromisoformat(rtc).replace(tzinfo=timezone.utc).timestamp()
        self.assertEqual(compare.check_time(rtc, seconds+35, 30), 5)
        for dt in [-5, 400]:
            with self.assertRaises(ValueError):
                compare.check_time(rtc, seconds+dt, 30)


if __name__ == '__main__':
    unittest.main()
