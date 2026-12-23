#requires -Version 7.2
# Inventory by default. -Sample adds short integer workloads, with no driver.
[CmdletBinding()]
param([switch]$Sample, [switch]$Counters)
$ErrorActionPreference = 'Stop'
if (-not $IsWindows -or [IntPtr]::Size -ne 8) { throw 'Requires 64-bit Windows.' }
$cpu = @(Get-CimInstance Win32_Processor)
$board = Get-CimInstance Win32_BaseBoard
$bios = Get-CimInstance Win32_BIOS
$system = Get-CimInstance Win32_ComputerSystem
$path = 'HKLM:\HARDWARE\DESCRIPTION\System\CentralProcessor'
$revisions = foreach ($key in Get-ChildItem $path) {
    $bytes = $key.GetValue('Update Revision')
    if ($bytes -is [byte[]] -and $bytes.Length -in 4,8) {
        '0x{0:X8}' -f [BitConverter]::ToUInt32($bytes, $bytes.Length - 4)
    } else { 'unknown' }
}
$pci = Get-CimInstance Win32_PnPEntity -Filter "DeviceID LIKE 'PCI%VEN_8086%'" |
    Where-Object { $_.Present -and ($_.CompatibleID -match 'CC_0601|CC_0C05') } |
    ForEach-Object { if ($_.DeviceID -match 'DEV_([0-9A-F]{4})') { "8086:$($Matches[1])" } }
$report = [ordered]@{
    date = Get-Date -Format yyyy-MM-dd
    build = (Get-CimInstance Win32_OperatingSystem).BuildNumber
    hypervisor = $system.HypervisorPresent
    packages = $cpu.Count
    processor = $cpu[0].Name.Trim()
    signature = $cpu[0].ProcessorId.Substring(8)
    cores = $cpu[0].NumberOfCores
    threads = $cpu[0].NumberOfLogicalProcessors
    microcode_windows = @($revisions | Group-Object | Select-Object Name,Count)
    board = "$($board.Manufacturer) $($board.Product) $($board.Version)"
    bios = "$($bios.Manufacturer) $($bios.SMBIOSBIOSVersion) $($bios.ReleaseDate.ToString('yyyy-MM-dd'))"
    lpc_smbus = @($pci | Sort-Object)
    wmi_max_mhz = $cpu[0].MaxClockSpeed
    registry_mhz = Get-ItemPropertyValue "$path\0" -Name '~MHz'
}
if ($Sample -or $Counters) {
    if ($report.packages -ne 1 -or $report.signature -ne '000406F1' -or
        $report.processor -notmatch 'E5-26(80|90) v4' -or
        $report.cores -ne 14 -or $report.threads -ne 28) {
        throw 'Sampling only supports one 14C/28T E5-2680/2690 v4.'
    }
    if (-not ('BdwSample' -as [type])) {
        Add-Type -Path (Join-Path $PSScriptRoot 'BdwSample.cs') -CompilerOptions '/optimize'
    }
    $report.core_masks = [BdwSample]::Masks()
}
if ($Counters) {
    $busy = (Get-CimInstance Win32_PerfFormattedData_Counters_ProcessorInformation -Filter "Name='_Total'").PercentProcessorTime
    if ($null -eq $busy -or $busy -gt 35) { throw "Host busy or missing counter ($busy)." }
    $task = [BdwSample]::CounterWindow()
    $points = @(
        foreach ($index in 1..4) {
            Start-Sleep -Milliseconds 360
            $start = [Diagnostics.Stopwatch]::GetTimestamp()
            $raw = Get-CimInstance Win32_PerfRawData_Counters_ProcessorInformation -Filter "Name='0,2'"
            $end = [Diagnostics.Stopwatch]::GetTimestamp()
            if ($null -eq $raw) { throw 'Missing CPU 2 counters.' }
            [ordered]@{
                start = $start
                end = $end
                performance = $raw.PercentProcessorPerformance
                performance_base = $raw.PercentProcessorPerformance_Base
                actual = $raw.ActualFrequency
                actual_base = $raw.ActualFrequency_Base
                reported_mhz = $raw.ProcessorFrequency
            }
        }
    )
    $row = $task.GetAwaiter().GetResult()[0]
    foreach ($point in $points) {
        $point.start -= $row.StartTicks
        $point.end -= $row.StartTicks
    }
    $row.EndTicks -= $row.StartTicks
    $row.StartTicks = 0
    $report.counter_window = [ordered]@{ busy_before_pct=$busy; row=$row; points=$points }
}
if ($Sample) {
    $report.rounds = @(
        foreach ($count in 1,14) {
            foreach ($trial in 1..3) {
                $busy = (Get-CimInstance Win32_PerfFormattedData_Counters_ProcessorInformation -Filter "Name='_Total'").PercentProcessorTime
                if ($null -eq $busy -or $busy -gt 35) { throw "Host busy or missing counter ($busy)." }
                $rows = [BdwSample]::Measure($count)
                [ordered]@{ workers=$count; trial=$trial; busy_before_pct=$busy; rows=$rows }
                Start-Sleep -Milliseconds 600
            }
        }
    )
}
$report | ConvertTo-Json -Depth 7
