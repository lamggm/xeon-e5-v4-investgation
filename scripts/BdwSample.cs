using System;
using System.Diagnostics;
using System.Linq;
using System.Numerics;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using System.Threading;
using System.Threading.Tasks;

// A throughput cross-check, not an MSR reader or a stability test.
public static class BdwSample {
    [DllImport("kernel32.dll", SetLastError=true)]
    static extern bool GetLogicalProcessorInformation(IntPtr buffer, ref uint length);
    [DllImport("kernel32.dll")]
    static extern IntPtr GetCurrentThread();
    [DllImport("kernel32.dll", SetLastError=true)]
    static extern ulong SetThreadAffinityMask(IntPtr thread, ulong mask);

    public static ulong[] Masks() {
        // SYSTEM_LOGICAL_PROCESSOR_INFORMATION is 32 bytes on x64, one group here.
        uint n = 0;
        GetLogicalProcessorInformation(IntPtr.Zero, ref n);
        if (IntPtr.Size != 8 || n == 0 || n > 65536 || n % 32 != 0)
            throw new Exception("Unexpected topology buffer");
        IntPtr p = Marshal.AllocHGlobal((int)n);
        try {
            if (!GetLogicalProcessorInformation(p, ref n)) throw new Exception("Topology unavailable");
            var masks = Enumerable.Range(0, (int)n / 32)
                .Where(i => Marshal.ReadInt32(p, 32*i + 8) == 0) // RelationProcessorCore
                .Select(i => (ulong)Marshal.ReadInt64(p, 32*i)).OrderBy(m => m).ToArray();
            if (masks.Length != 14 || masks.Any(m => BitOperations.PopCount(m) != 2) ||
                    masks.Aggregate(0UL, (a,b) => a|b) != (1UL<<28)-1)
                throw new Exception("Expected 14 non-overlapping SMT pairs");
            return masks;
        } finally { Marshal.FreeHGlobal(p); }
    }

    public class Row {
        public int Cpu;
        public long StartTicks, EndTicks;
        public long TicksPerSecond = Stopwatch.Frequency;
        public int Operations = 96000000;
        public string Result;
    }

    [MethodImpl(MethodImplOptions.NoInlining | MethodImplOptions.AggressiveOptimization)]
    static ulong Chain(ulong x, ulong factor, int count) {
        unchecked {
            for (int i=0; i<count; i+=8) {
                x *= factor; x *= factor; x *= factor; x *= factor;
                x *= factor; x *= factor; x *= factor; x *= factor;
            }
            return x;
        }
    }

    public static Task<Row[]> CounterWindow() => Task.Run(() => Run(1, 1920000000));
    public static Row[] Measure(int count) => Run(count, 96000000);

    static Row[] Run(int count, int operations) {
        if (count != 1 && count != 14) throw new ArgumentOutOfRangeException();
        var cpus = Masks().Select(m => BitOperations.TrailingZeroCount(m)).ToArray();
        if (count == 1) cpus = new int[] { 2 };
        var rows = cpus.Select(id => new Row { Cpu=id, Operations=operations }).ToArray();
        var errors = new Exception[count];
        using var barrier = new Barrier(count);
        var threads = rows.Select((row,i) => new Thread(() => {
            try {
                // Affinity applies only to this new thread, which terminates after one sample.
                if (SetThreadAffinityMask(GetCurrentThread(), 1UL<<row.Cpu) == 0)
                    throw new Exception("Affinity failed");
                ulong seed = 1UL + (ulong)row.Cpu*2;
                const ulong factor = 6364136223846793005UL;
                Chain(seed, factor, 1000000);
                if (!barrier.SignalAndWait(2000)) throw new TimeoutException();
                row.StartTicks = Stopwatch.GetTimestamp();
                ulong value = Chain(seed, factor, row.Operations);
                row.EndTicks = Stopwatch.GetTimestamp();
                row.Result = value.ToString("x16");
                BigInteger mod = BigInteger.One << 64;
                if ((seed * BigInteger.ModPow(factor, row.Operations, mod)) % mod != value)
                    throw new Exception("Calculation mismatch");
            } catch (Exception e) { errors[i] = e; }
        }) { IsBackground=true }).ToArray();
        foreach (var t in threads) t.Start();
        foreach (var t in threads) t.Join();
        if (errors.Any(e => e != null)) throw new AggregateException(errors.Where(e => e != null));
        long origin = operations == 96000000 ? rows.Min(r => r.StartTicks) : 0;
        foreach (var row in rows) { row.StartTicks -= origin; row.EndTicks -= origin; }
        return rows;
    }
}
