"""SYNTHETIC ONLY: GET01 preparation, never opens a real MSR device.
Run with python3 -B -m unittest discover -s scripts -p checks_mailbox_get01.py -v.
"""
import contextlib
import io as textio
import importlib
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
from unittest import mock
import unittest

SCRIPT = Path(__file__).with_name('mailbox_get01.py')


class SyntheticIO:
    def __init__(self, reads):
        self.reads = iter(reads)
        self.read_count = 0
        self.writes = []

    def read(self):
        self.read_count += 1
        value = next(self.reads)
        if isinstance(value, BaseException):
            raise value
        return value

    def write(self, value):
        self.writes.append(value)


class SyntheticJournal:
    def __init__(self):
        self.records = []

    def __enter__(self):
        return self

    def __exit__(self, *exc):
        self.log('synthetic_journal_closed')

    def log(self, event, **fields):
        self.records.append({'event': event, 'synthetic': True, **fields})


class MailboxTests(unittest.TestCase):
    @contextlib.contextmanager
    def execution_fixture(self):
        m = importlib.import_module('mailbox_get01')
        journal, events = SyntheticJournal(), []
        def opened(path, flags, *args):
            events.append(('open', str(path), flags))
            if str(path) == '/run/lock/xeon-override-stress38.lock':
                self.assertEqual(flags, os.O_RDONLY | os.O_CLOEXEC | os.O_NOFOLLOW)
                return 900
            if str(path) == '/dev/cpu/2/msr':
                self.assertTrue(any(r['event'] == 'start' for r in journal.records))
                return 901
            raise AssertionError('Unexpected open: ' + str(path))
        def written(fd, data, address):
            self.assertTrue(any(r['event'] == 'mailbox_intent' for r in journal.records))
            events.append(('write', fd, data.hex(), address))
            return 8
        with contextlib.ExitStack() as stack:
            patches = {
                'root': (m.os, 'geteuid', {'return_value': 0}),
                'exists': (m.os.path, 'lexists', {'return_value': False}),
                'parent': (Path, 'is_dir', {'return_value': True}),
                'identity': (m, 'read_host_identity', {'return_value': {'synthetic': True}}),
                'open': (m.os, 'open', {'side_effect': opened}),
                'close': (m.os, 'close', {'side_effect': lambda fd: events.append(('close', fd))}),
                'read': (m.os, 'pread', {'side_effect': [bytes(8), (0x725).to_bytes(8, 'little')]}),
                'write': (m.os, 'pwrite', {'side_effect': written}),
                'lock': (m.h.fcntl, 'flock', {}),
                'journal': (m.h, 'Journal', {'return_value': journal}),
            }
            env = {key: stack.enter_context(mock.patch.object(obj, name, **kw))
                   for key, (obj, name, kw) in patches.items()}
            env.update(journal_data=journal, events=events, module=m)
            env['stdout'] = stack.enter_context(contextlib.redirect_stdout(textio.StringIO()))
            env['stderr'] = stack.enter_context(contextlib.redirect_stderr(textio.StringIO()))
            yield env

    def invoke_synthetic(self, m):
        try:
            return m.main(['--execute', '--authorized-get01', '--journal', '/synthetic/new.jsonl'])
        except SystemExit as exc:
            return exc.code

    def test_fresh_journal_preflight_refuses_before_identity_lock_or_device(self):
        for key, value in (('exists', True), ('parent', False)):
            with self.subTest(key=key), self.execution_fixture() as env:
                env[key].return_value = value
                self.assertEqual(self.invoke_synthetic(env['module']), 2)
                env['identity'].assert_not_called()
                env['open'].assert_not_called()
                env['journal'].assert_not_called()
                env['write'].assert_not_called()
                self.assertIn('NEW journal in an existing directory', env['stderr'].getvalue())

    def test_identity_refusal_has_no_file_or_device_mutations(self):
        with self.execution_fixture() as env:
            env['identity'].side_effect = env['module'].Abort('Synthetic identity mismatch')
            self.assertEqual(self.invoke_synthetic(env['module']), 2)
            env['open'].assert_not_called()
            env['journal'].assert_not_called()
            env['write'].assert_not_called()

    def test_shared_lock_refusal_precedes_journal_and_device(self):
        for missing in (False, True):
            with self.subTest(missing=missing), self.execution_fixture() as env:
                if missing:
                    env['open'].side_effect = FileNotFoundError('Synthetic absent shared lock')
                else:
                    env['lock'].side_effect = BlockingIOError('Synthetic contention')
                self.assertEqual(self.invoke_synthetic(env['module']), 2)
                env['journal'].assert_not_called()
                env['read'].assert_not_called()
                env['write'].assert_not_called()
                self.assertEqual(env['close'].call_count, 0 if missing else 1)

    def test_journal_exclusive_creation_failure_precedes_device(self):
        with self.execution_fixture() as env:
            env['journal'].side_effect = FileExistsError('Synthetic journal race')
            self.assertEqual(self.invoke_synthetic(env['module']), 2)
            env['write'].assert_not_called()
            env['read'].assert_not_called()
            env['close'].assert_called_once_with(900)

    def test_reused_journal_is_exclusive_fsynced_and_preserves_existing_bytes(self):
        m = importlib.import_module('mailbox_get01')
        logdir = SCRIPT.parent.parent / 'runs/firmware-20260912/get01-preparation'
        with tempfile.TemporaryDirectory(dir=logdir, prefix='synthetic-journal-') as tmp:
            path = Path(tmp) / 'synthetic.jsonl'
            with mock.patch.object(m.os, 'fsync', wraps=m.os.fsync) as fsync:
                with m.h.Journal(path) as journal:
                    journal.log('synthetic_only', hardware_access=False)
                self.assertEqual(fsync.call_count, 2)  # directory entry then record
            original = path.read_bytes()
            self.assertEqual(path.stat().st_mode & 0o777, 0o600)
            self.assertFalse(json.loads(original)['hardware_access'])
            with self.assertRaises(FileExistsError):
                m.h.Journal(path)
            self.assertEqual(path.read_bytes(), original)
            dangling = Path(tmp) / 'dangling.jsonl'
            dangling.symlink_to(Path(tmp) / 'absent')
            self.assertTrue(os.path.lexists(dangling))
            with self.assertRaises(FileExistsError):
                m.h.Journal(dangling)
            self.assertFalse((Path(tmp) / 'absent').exists())

    def test_main_io_errors_stop_without_retry_and_close_resources(self):
        for failure in ('initial', 'write', 'response', 'short_write', 'short_read'):
            with self.subTest(failure=failure), self.execution_fixture() as env:
                if failure == 'initial':
                    env['read'].side_effect = OSError('Synthetic initial read error')
                elif failure == 'write':
                    env['write'].side_effect = OSError('Synthetic write error; outcome unknown')
                elif failure == 'response':
                    env['read'].side_effect = [bytes(8), OSError('Synthetic response read error')]
                elif failure == 'short_write':
                    env['write'].side_effect = None
                    env['write'].return_value = 7
                else:
                    env['read'].side_effect = [bytes(8), bytes(7)]
                self.assertEqual(self.invoke_synthetic(env['module']), 2)
                self.assertEqual(env['write'].call_count, 0 if failure == 'initial' else 1)
                self.assertLessEqual(env['read'].call_count, 2)
                self.assertEqual(env['events'][-2:], [('close', 901), ('close', 900)])
                self.assertIn('abort', [r['event'] for r in env['journal_data'].records])

    def test_intent_fsync_failure_prevents_submission(self):
        with self.execution_fixture() as env:
            journal = env['journal_data']
            original = journal.log
            def log(event, **fields):
                if event == 'mailbox_intent':
                    raise OSError('Synthetic intent fsync failure')
                original(event, **fields)
            journal.log = log
            self.assertEqual(self.invoke_synthetic(env['module']), 2)
            env['write'].assert_not_called()
            self.assertEqual(env['events'][-2:], [('close', 901), ('close', 900)])

    def test_post_query_identity_change_cannot_report_success(self):
        with self.execution_fixture() as env:
            env['identity'].side_effect = [{'synthetic': True}, {'synthetic': 'changed'}]
            self.assertEqual(self.invoke_synthetic(env['module']), 2)
            self.assertEqual(env['stdout'].getvalue(), '')
            env['write'].assert_called_once()

    def test_signal_cleanup_masks_closes_and_restores_handlers_and_timer(self):
        m = importlib.import_module('mailbox_get01')
        sig = m.h.signal
        for number in m.h.SIGNALS:
            with self.subTest(signal=number), self.execution_fixture() as env:
                handlers = {n: sig.getsignal(n) for n in m.h.SIGNALS}
                oldmask = sig.pthread_sigmask(sig.SIG_BLOCK, set())
                def interrupted(*args):
                    self.assertGreater(sig.getitimer(sig.ITIMER_REAL)[0], 0)
                    sig.getsignal(number)(number, None)
                def closed(fd):
                    self.assertTrue(m.h.SIGNALS <= sig.pthread_sigmask(sig.SIG_BLOCK, set()))
                    env['events'].append(('close', fd))
                env['write'].side_effect = interrupted
                env['close'].side_effect = closed
                self.assertEqual(self.invoke_synthetic(m), 2)
                env['write'].assert_called_once()
                self.assertEqual(env['events'][-2:], [('close', 901), ('close', 900)])
                self.assertEqual({n: sig.getsignal(n) for n in m.h.SIGNALS}, handlers)
                self.assertEqual(sig.getitimer(sig.ITIMER_REAL), (0.0, 0.0))
                self.assertEqual(sig.pthread_sigmask(sig.SIG_BLOCK, set()), oldmask)

    def test_failed_transport_write_consumes_budget_even_if_syscall_raises(self):
        m = importlib.import_module('mailbox_get01')
        with mock.patch.object(m.os, 'open', return_value=901), \
             mock.patch.object(m.os, 'close'), \
             mock.patch.object(m.os, 'pwrite', side_effect=OSError('Synthetic WRMSR failure')) as write:
            io = m.Mailbox()
            with self.assertRaises(OSError):
                io.write(0x8000000100000000)
            with self.assertRaises(m.Abort):
                io.write(0x8000000100000000)
            write.assert_called_once()
            io.close()

    def test_main_busy_and_completion_failures_have_no_fallback(self):
        for reads, writes in (([1 << 63], 0), ([0, 1 << 63, 1 << 63], 1), ([0, 5 << 32], 1)):
            with self.subTest(reads=reads), self.execution_fixture() as env:
                env['read'].side_effect = [r.to_bytes(8, 'little') for r in reads]
                self.assertEqual(self.invoke_synthetic(env['module']), 2)
                self.assertFalse(json.loads(env['stdout'].getvalue())['success'])
                self.assertEqual(env['write'].call_count, writes)
                self.assertEqual(env['read'].call_count, len(reads))

    def test_authorized_synthetic_main_locks_journals_submits_and_closes(self):
        with self.execution_fixture() as env:
            m = env['module']
            self.assertEqual(self.invoke_synthetic(m), 0, env['stderr'].getvalue())
            env['lock'].assert_called_once_with(900, m.h.fcntl.LOCK_EX | m.h.fcntl.LOCK_NB)
            env['write'].assert_called_once_with(901, bytes.fromhex('0000000001000080'), 0x150)
            self.assertEqual(env['identity'].call_count, 2)
            self.assertEqual(env['read'].call_count, 2)
            self.assertEqual(env['events'][-2:], [('close', 901), ('close', 900)])
            events = [r['event'] for r in env['journal_data'].records]
            self.assertEqual(events, ['start', 'mailbox_initial', 'mailbox_intent',
                                      'mailbox_result', 'exit', 'synthetic_journal_closed'])
            self.assertTrue(json.loads(env['stdout'].getvalue())['bit8_ocinit_gate'])

    def test_host_identity_checks_reviewed_cpu_topology_and_board_bios(self):
        m = importlib.import_module('mailbox_get01')
        self.assertTrue(callable(getattr(m, 'read_host_identity', None)), 'Missing host identity gate')
        dmi = {'board_vendor': 'INTEL', 'board_name': 'X99-P4', 'board_version': 'V8.2',
               'bios_version': '5.11', 'bios_date': '02/19/2025'}
        def read(path, *args, **kwargs):
            self.assertEqual(str(path.parent), '/sys/class/dmi/id')
            return dmi[path.name] + '\n'
        with mock.patch.object(m.h, 'read_identity', return_value={2: 2, 16: 2}) as cpu, \
             mock.patch.object(Path, 'read_text', autospec=True, side_effect=read), \
             mock.patch.object(m.os, 'open', side_effect=AssertionError('Unexpected device or write')):
            identity = m.read_host_identity()
            self.assertEqual(identity['dmi'], dmi)
            cpu.assert_called_once_with()
            for key in tuple(dmi):
                original = dmi[key]
                dmi[key] = 'changed'
                with self.assertRaises(m.Abort):
                    m.read_host_identity()
                dmi[key] = original
            cpu.side_effect = m.Abort('Synthetic CPU mismatch')
            with self.assertRaises(m.Abort):
                m.read_host_identity()

    def test_execute_preflight_refuses_missing_journal_or_nonroot_before_io(self):
        m = importlib.import_module('mailbox_get01')
        with mock.patch.object(m.os, 'open', side_effect=AssertionError('Unexpected open')), \
             mock.patch.object(m.os, 'geteuid', return_value=1000), \
             contextlib.redirect_stderr(textio.StringIO()) as errors:
            with self.assertRaises(SystemExit) as exc:
                m.main(['--execute', '--authorized-get01'])
            self.assertEqual(exc.exception.code, 2)
            self.assertIn('requires NEW --journal', errors.getvalue())
            self.assertEqual(m.main(['--execute', '--authorized-get01', '--journal', '/synthetic/new']), 2)
            self.assertIn('requires root', errors.getvalue())

    def test_short_transport_io_fails_closed_without_retry(self):
        m = importlib.import_module('mailbox_get01')
        with mock.patch.object(m.os, 'open', return_value=901), \
             mock.patch.object(m.os, 'close'), \
             mock.patch.object(m.os, 'pread', return_value=b'\x00' * 7), \
             mock.patch.object(m.os, 'pwrite', return_value=7) as write:
            io = m.Mailbox()
            with self.assertRaises(OSError):
                io.read()
            with self.assertRaises(OSError):
                io.write(0x8000000100000000)
            with self.assertRaises(m.Abort):
                io.write(0x8000000100000000)
            write.assert_called_once()
            io.close()

    def test_transport_only_exact_cpu2_msr150_get01_once(self):
        m = importlib.import_module('mailbox_get01')
        self.assertTrue(callable(getattr(m, 'Mailbox', None)), 'Missing strict transport')
        # All device syscalls are synthetic, including constructor and cleanup.
        with mock.patch.object(m.os, 'open', return_value=901) as opened, \
             mock.patch.object(m.os, 'close') as closed, \
             mock.patch.object(m.os, 'pread', return_value=(0x123).to_bytes(8, 'little')) as read, \
             mock.patch.object(m.os, 'pwrite', return_value=8) as write:
            io = m.Mailbox()
            opened.assert_called_once_with('/dev/cpu/2/msr', m.os.O_RDWR | m.os.O_CLOEXEC)
            self.assertEqual(io.read(), 0x123)
            read.assert_called_once_with(901, 8, 0x150)
            for forbidden in (0, 0x8000001C00000000, 0x8000010100000000,
                              0x8000000100000001, 0x8000000200000000, -1, 1 << 64,
                              float(0x8000000100000000)):
                with self.assertRaises(m.Abort):
                    io.write(forbidden)
            write.assert_not_called()
            io.write(0x8000000100000000)
            write.assert_called_once_with(901, bytes.fromhex('0000000001000080'), 0x150)
            with self.assertRaises(m.Abort):
                io.write(0x8000000100000000)
            io.close()
            closed.assert_called_once_with(901)

    def test_nonzero_completion_is_error_without_decoded_capabilities(self):
        m = importlib.import_module('mailbox_get01')
        for status in range(1, 256):
            with self.subTest(status=status):
                io = SyntheticIO([0, (status << 32) | 0x7FF, 0])
                result = m.query(io, SyntheticJournal())
                self.assertFalse(result['success'])
                self.assertEqual(result['completion_code'], status)
                self.assertEqual(result['reason'], 'nonzero_completion')
                self.assertNotIn('bit8_ocinit_gate', result)
                self.assertEqual(io.writes, [0x8000000100000000])
                self.assertEqual(io.read_count, 2)

    def test_response_busy_is_bounded_to_two_reads_without_resubmit(self):
        m = importlib.import_module('mailbox_get01')
        io = SyntheticIO([0, 1 << 63, 1 << 63, 0])
        result = m.query(io, SyntheticJournal())
        self.assertFalse(result['success'])
        self.assertEqual(result['reason'], 'busy_after_two_reads')
        self.assertEqual(io.read_count, 3)
        self.assertEqual(io.writes, [0x8000000100000000])
        io = SyntheticIO([0, 1 << 63, 0x100])
        result = m.query(io, SyntheticJournal())
        self.assertTrue(result['success'])
        self.assertTrue(result['bit8_ocinit_gate'])
        self.assertEqual(io.read_count, 3)
        self.assertEqual(io.writes, [0x8000000100000000])

    def test_initial_busy_aborts_before_intent_or_submission(self):
        m = importlib.import_module('mailbox_get01')
        io, journal = SyntheticIO([1 << 63, 0]), SyntheticJournal()
        result = m.query(io, journal)
        self.assertFalse(result['success'])
        self.assertFalse(result['submitted'])
        self.assertEqual(result['reason'], 'busy_before_submit')
        self.assertEqual(io.writes, [])
        self.assertEqual(io.read_count, 1)
        self.assertNotIn('mailbox_intent', [r['event'] for r in journal.records])

    def test_success_preserves_raw_payload_with_cautious_bit_names(self):
        m = importlib.import_module('mailbox_get01')
        self.assertTrue(callable(getattr(m, 'query', None)), 'Missing bounded query')
        for payload in (0, 0xA5, 0x100, 0x200, 0x400, 0xDEADBEEF):
            with self.subTest(payload=hex(payload)):
                raw = (0x1234 << 40) | payload
                io, journal = SyntheticIO([0, raw]), SyntheticJournal()
                result = m.query(io, journal)
                self.assertTrue(result['success'])
                self.assertEqual(result['raw_response'], f'0x{raw:016x}')
                self.assertEqual(result['raw_payload'], f'0x{payload:08x}')
                self.assertEqual(result['payload_bits7_0_raw'], payload & 255)
                self.assertEqual(result['bit8_ocinit_gate'], bool(payload & 0x100))
                self.assertEqual(result['bit9_raw_flag'], bool(payload & 0x200))
                self.assertEqual(result['bit10_raw_flag'], bool(payload & 0x400))
                self.assertIn('not verified unlock', result['interpretation'])
                self.assertNotIn('ratio', result)
                self.assertEqual(io.writes, [0x8000000100000000])
                self.assertEqual(io.read_count, 2)
                self.assertEqual(journal.records[-1]['event'], 'mailbox_result')

    def safe_cli(self, *args):
        self.assertTrue(SCRIPT.exists(), 'Missing strict GET01 CLI')
        # An audit hook fails closed on hardware/identity reads and file mutations.
        code = '''
import os, runpy, sys
sys.path.insert(0, os.path.dirname(sys.argv[1]))
def guard(event, args):
    if event == 'open':
        path, mode, flags = args
        if isinstance(path, (str, bytes)) and os.fsdecode(path).startswith(('/dev/', '/sys/', '/proc/')):
            raise AssertionError('Hardware/identity access in safe CLI')
        if flags & (os.O_WRONLY | os.O_RDWR | os.O_CREAT | os.O_TRUNC | os.O_APPEND):
            raise AssertionError('File mutation in safe CLI')
sys.addaudithook(guard)
sys.argv = sys.argv[1:]
runpy.run_path(sys.argv[0], run_name='__main__')
'''
        # Do not rely on -B to make the production CLI mutation-free.
        code = code.replace("runpy.run_path(sys.argv[0], run_name='__main__')", """
sys.dont_write_bytecode = False
try:
    runpy.run_path(sys.argv[0], run_name='__main__')
finally:
    assert sys.dont_write_bytecode, 'CLI did not suppress import cache writes'
""")
        return subprocess.run([sys.executable, '-B', '-c', code, str(SCRIPT), *args],
                              capture_output=True, text=True, timeout=5)

    def test_real_cli_rejects_scope_expansion_and_abbreviated_authorization(self):
        for option in ('--opcode', '--domain', '--payload', '--cpu', '--msr', '--set',
                       '--voltage', '--restore', '--retry', '--max-response-reads', '--authorized'):
            with self.subTest(option=option):
                result = self.safe_cli(option, '1')
                self.assertEqual(result.returncode, 2)
                self.assertIn('unrecognized arguments', result.stderr)
                self.assertNotIn('AssertionError', result.stderr)

    def test_explicit_dry_run_ignores_journal_and_authorization_without_access(self):
        result = self.safe_cli('--dry-run', '--authorized-get01', '--journal', '/not-created/get01.jsonl')
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertFalse(json.loads(result.stdout)['hardware_access'])

    def test_dry_plan_discloses_write_semantics_gate_and_safety_limits(self):
        result = self.safe_cli()
        self.assertEqual(result.returncode, 0, result.stderr)
        plan = json.loads(result.stdout)
        self.assertIn('limitations', plan, 'Missing operator safety disclosure')
        self.assertIn('kernel taint', plan['limitations'])
        self.assertIn('firmware/kernel concurrency', plan['limitations'])
        self.assertIn('SIGKILL', plan['limitations'])
        self.assertIn('not verified unlock', plan['decode_note'])
        self.assertEqual(plan['runtime_alarm_seconds'], 60)
        self.assertTrue(plan['requires_wrmsr'])
        self.assertFalse(plan['voltage_changes'])
        self.assertFalse(plan['set_or_fallback'])
        self.assertEqual(plan['authorization'], '--execute requires --authorized-get01')
        self.assertTrue(plan['shared_lock_must_already_exist'])

    def test_real_cli_no_authorization_refuses_before_any_side_effect(self):
        for args in (('--execute',), ('--execute', '--journal', '/nonexistent/get01.jsonl')):
            result = self.safe_cli(*args)
            self.assertEqual(result.returncode, 2, result.stderr)
            self.assertIn('--execute requires --authorized-get01', result.stderr)
            self.assertNotIn('AssertionError', result.stderr)

    def test_real_cli_default_dry_run_has_no_hardware_access(self):
        result = self.safe_cli()
        self.assertEqual(result.returncode, 0, result.stderr)
        plan = json.loads(result.stdout)
        self.assertFalse(plan['hardware_access'])
        self.assertEqual(plan['request'], '0x8000000100000000')
        self.assertEqual((plan['cpu'], plan['msr'], plan['domain']), (2, '0x150', 0))
        self.assertEqual((plan['max_submissions'], plan['max_response_reads']), (1, 2))
        self.assertFalse(plan['restore_mailbox'])


if __name__ == '__main__':
    unittest.main(verbosity=2)
