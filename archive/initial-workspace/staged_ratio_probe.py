"""Bounded staging probe; never activates override or claims effective OC."""
REGISTERS = (0xCE, 0x194, 0x1AC, 0x1AD, 0x1AE)
STOCK = 0x2020202020212323

def probe(io, journal):
    before = {a: io.read(a) for a in REGISTERS}
    if not (before[0xCE] & (1 << 28)) or before[0x194] & (1 << 20):
        raise ValueError('Ratio capability absent or OC lock set')
    if before[0x1AC] != 0:
        raise ValueError('Override register is not zero; refusing staging write')
    if before[0x1AD] != STOCK or before[0x1AE] != 0x2020202020202020:
        raise ValueError('Original ratio tables differ from inspected stock values')
    candidate = (before[0x1AD] & ~255) | 36
    journal({'event': 'before_write', 'original': {hex(k): hex(v) for k, v in before.items()},
             'candidate': hex(candidate), 'activation_requested': False})
    result = {'staged_value_echoed': False, 'restored': False,
              'effective_overclock_proven': False}
    try:
        io.write(0x1AD, candidate)
        staged = io.read(0x1AD)
        result['staged_value_echoed'] = staged == candidate
        result['staged_readback'] = hex(staged)
        result['override_readback'] = hex(io.read(0x1AC))
    except BaseException as exc:
        result['error'] = f'{type(exc).__name__}: {exc}'
    finally:
        # No activation writes. Restore even after partial/failed writes.
        try:
            io.write(0x1AD, before[0x1AD])
        except BaseException as exc:
            result['restore_write_error'] = f'{type(exc).__name__}: {exc}'
        try:
            after = {a: io.read(a) for a in REGISTERS}
            result['restored'] = after == before
            result['after'] = {hex(k): hex(v) for k, v in after.items()}
        except BaseException as exc:
            result['restore_verification_error'] = f'{type(exc).__name__}: {exc}'
    journal({'event': 'after_restore', **result})
    return result
