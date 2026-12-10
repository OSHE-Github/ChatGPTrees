param(
    [Parameter(Mandatory=$true)][string]$Port,
    [ValidateSet('TEST','24H')][string]$Mode = 'TEST'
)

$ErrorActionPreference = 'Stop'
$folder = Join-Path $PSScriptRoot ('Logs\' + (Get-Date -Format 'yyyyMMdd_HHmmss_fff') + '_' + $Mode)
New-Item -ItemType Directory -Force -Path $folder | Out-Null
$csvPath = Join-Path $folder 'Three_Tree_Samples.csv'
$eventsPath = Join-Path $folder 'Session_Events.txt'
$notesPath = Join-Path $folder 'Experiment_Notes.txt'
$header = 'record_type,run_id,sample_index,tree_id,plant_name,adc_pin,orientation,start_local,elapsed_ms,raw_adc,adc_input_mV,signed_trunk_soil_est_mV,quality_flag'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$csv = New-Object System.IO.StreamWriter($csvPath, $false, $utf8)
$events = New-Object System.IO.StreamWriter($eventsPath, $false, $utf8)
$csv.AutoFlush = $true  # Important: write every line to disk immediately.
$events.AutoFlush = $true
$csv.WriteLine($header)

$notes = @"
Chat GPTrees -- $Mode -- $Port
Computer start time (local): $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz')
TREE_01 (Yucca Cane): trunk -> A0, soil -> Arduino GND
TREE_02 (Spruce 1): soil -> A1, trunk -> Arduino GND
TREE_03 (Spruce 2): soil -> A2, trunk -> Arduino GND
Both GND pins are electrically common. All plants share a reference.
The 20 AWG electrode extension wires replaced wires that failed continuity.
ADC range: nominal 0 to 3.3 V, ADC 14-bit averaged counts.
Signed trunk-to-soil values are POLARITY-CORRECTED ESTIMATES, not calibrated.
ADC-floor values have blank signed estimates (voltage sign unknown).
Electrode electrochemistry and shared-ground coupling are uncontrolled.
Computer-received serial timestamps and Arduino elapsed_ms may differ.
Loss of Arduino power or MCU reset destroys its RAM backup.
Computer sleep, USB disconnections, or serial errors may lose some live rows.
After the run, the program attempts to recover any missing rows from MCU RAM.
"@
[System.IO.File]::WriteAllText($notesPath, $notes, $utf8)

$script:serial = $null
$script:seen = New-Object 'System.Collections.Generic.HashSet[string]'
$script:seenPairs = New-Object 'System.Collections.Generic.HashSet[string]'
$script:sets = New-Object 'System.Collections.Generic.HashSet[int]'
$script:countByTree = @(0,0,0)
$script:floorByTree = @(0,0,0)
$script:railsByTree = @(0,0,0)
$script:lastReport = [DateTime]::Now
$script:lastStatus = $null
$script:expected = -1
$script:stopSeen = $false
$script:runStarted = $false
$script:resetDetected = $false
$script:exportAck = -1
$script:testStopSent = $false
$script:sessionTime = [DateTime]::Now

function Event([string]$message) {
    $line = ('[' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss.fff') + '] ' + $message)
    $script:events.WriteLine($line)
    if ($message -match '(^| )(# (START|STOP|BOOT|ERROR)|ERROR:|CONNECTED|DISCONNECTED|RECOVER|STATUS)') {
        Write-Host $line
    }
}

function Process-Line([string]$line) {
    $line = $line.Trim()
    if ($line.Length -eq 0) { return }

    if ($line.StartsWith('SAMPLE,')) {
        $f = $line.Split(',')
        if ($f.Count -ne 13) { Event ('ERROR: incomplete CSV row: ' + $line); return }
        $idx = -1
        if (-not [int]::TryParse($f[2], [ref]$idx)) { Event ('ERROR: bad sample index: ' + $line); return }
        $tree = -1
        switch ($f[3]) {
            'TREE_01' { $tree = 0 }
            'TREE_02' { $tree = 1 }
            'TREE_03' { $tree = 2 }
        }
        if ($tree -lt 0) { Event ('ERROR: bad tree ID: ' + $line); return }
        $key = $f[1] + '/' + $idx + '/' + $f[3]
        if ($script:seen.Add($key)) {
            $script:csv.WriteLine($line)
            [void]$script:sets.Add($idx)
            [void]$script:seenPairs.Add($idx.ToString() + '/' + $f[3])
            $script:countByTree[$tree]++
            if ($f[12] -eq 'ADC_FLOOR_SIGN_UNDETERMINED') { $script:floorByTree[$tree]++ }
            if ($f[12] -eq 'ADC_NEAR_3V3_RAIL_CHECK_WIRING') { $script:railsByTree[$tree]++ }
            $script:runStarted = $true
        }
        return
    }

    if ($line.StartsWith('#')) {
        Event $line
        if ($line -match '^# STATUS running=(YES|NO) rows=(\d+)') {
            $script:lastStatus = @{ Running = $Matches[1]; Rows = [int]$Matches[2] }
        }
        if ($line -match '^# STOP reason=(\S+) rows=(\d+)') {
            $script:expected = [int]$Matches[2]
            $script:stopSeen = $true
        }
        if ($line -match '^# EXPORT next_index=(\d+)') {
            $script:exportAck = [int]$Matches[1]
        }
        if ($line -match '^# BOOT ' -and $script:runStarted) {
            $script:resetDetected = $true
            Event 'ERROR: Arduino rebooted; its RAM backup may have been erased.'
        }
        if ($line.StartsWith('# START 24H')) { $script:runStarted = $true }
    } else {
        Event ('OTHER: ' + $line)
    }
}

function Open-Serial {
    $script:serial = New-Object -TypeName System.IO.Ports.SerialPort -ArgumentList @($Port, 115200, [System.IO.Ports.Parity]::None, 8, [System.IO.Ports.StopBits]::One)
    $script:serial.NewLine = "`n"
    $script:serial.ReadTimeout = 500
    $script:serial.WriteTimeout = 3000
    $script:serial.Handshake = [System.IO.Ports.Handshake]::None
    # USB virtual COM links can require DTR/RTS asserted (Arduino IDE does this).
    # Do not toggle them after Open: a DTR transition can reset some Arduino boards.
    $script:serial.DtrEnable = $true
    $script:serial.RtsEnable = $true
    $script:serial.Open()
    Event ('CONNECTED ' + $Port + ' at 115200, DTR=ON RTS=ON')
    Start-Sleep -Milliseconds 4500  # Allow UNO Q/USB routing to settle after opening.
}

function Send([string]$command) {
    $script:serial.WriteLine($command)
    Event ('SEND: ' + $command)
}

function Read-One {
    try {
        $line = $script:serial.ReadLine()
        Process-Line $line
        return $true
    } catch {
        if ($_.Exception -is [System.TimeoutException] -or
            $_.Exception.InnerException -is [System.TimeoutException]) {
            return $false
        }
        throw
    }
}

function Query-Status {
    $script:lastStatus = $null
    for ($attempt = 1; $attempt -le 3 -and $null -eq $script:lastStatus -and -not $script:resetDetected; $attempt++) {
        Event ('STATUS: handshake attempt ' + $attempt + '/3')
        Send 'STATUS'
        $until = [DateTime]::Now.AddSeconds(6)
        while ([DateTime]::Now -lt $until -and $null -eq $script:lastStatus -and -not $script:resetDetected) {
            [void](Read-One)
        }
    }
    return $script:lastStatus
}

function Connect-And-Inspect([bool]$first) {
    Open-Serial
    $st = Query-Status
    if ($null -eq $st) { throw 'No STATUS from UNO Q after 3 attempts. In Arduino IDE Serial Monitor (115200/Newline), send STATUS on the same COM port to verify the uploaded sketch.' }
    if ($script:resetDetected) { throw 'The Arduino reset during the run. Review Session_Events.txt.' }
    if ($first) {
        if ($st.Running -eq 'YES') {
            Event 'STATUS: Existing run in progress. Attaching without restarting it.'
            $script:runStarted = $true
            Send 'CSV ON'
        } elseif ($st.Rows -eq 0) {
            $localTime = Get-Date -Format 'yyyy-MM-ddTHH:mm:ss'
            Send ('TIME ' + $localTime)
            Start-Sleep -Milliseconds 150
            Send 'WATCH OFF'
            Start-Sleep -Milliseconds 150
            Send 'CSV ON'
            Start-Sleep -Milliseconds 150
            Send 'START VOLTAGE'
            $script:sessionTime = [DateTime]::Now
            Event ('STATUS: Started ' + $Mode + ' logging from new empty Arduino buffer.')
        } else {
            $script:expected = $st.Rows
            $script:stopSeen = $true
            Event ('STATUS: Found stopped run with ' + $st.Rows + ' buffered sets; exporting instead of clearing.')
        }
    } else {
        if ($st.Running -eq 'YES') {
            Event 'STATUS: Reconnected to active run; re-enabling CSV stream.'
            Send 'CSV ON'
        } elseif ($st.Rows -gt 0) {
            $script:expected = $st.Rows
            $script:stopSeen = $true
            Event 'STATUS: Reconnected after run stopped. Will recover buffer.'
        } else {
            $script:resetDetected = $true
            throw 'Arduino buffer is empty after reconnect: probable reset / data loss.'
        }
    }
}

function Reconcile-Buffer {
    if ($script:expected -lt 0) { return }
    Event ('RECOVER: exporting all ' + $script:expected + ' sets; duplicates will be skipped.')
    for ($i = 0; $i -lt $script:expected; $i += 100) {
        $count = [Math]::Min(100, $script:expected - $i)
        $next = $i + $count
        $success = $false
        for ($attempt = 1; $attempt -le 3 -and -not $success; $attempt++) {
            $script:exportAck = -1
            Send ('EXPORT ' + $i + ' ' + $count)
            $until = [DateTime]::Now.AddSeconds(25)
            while ([DateTime]::Now -lt $until -and $script:exportAck -lt $next -and -not $script:resetDetected) {
                [void](Read-One)
            }
            $success = ($script:exportAck -ge $next)
            if (-not $success) { Event ('ERROR: export block ' + $i + ' not acknowledged, attempt ' + $attempt) }
        }
        if (-not $success) {
            Event ('ERROR: recovery incomplete at index ' + $i)
            break
        }
        if (($i % 500) -eq 0) { Write-Host ('Recovery progress: ' + $next + '/' + $script:expected) }
    }
}

try {
    Write-Host 'Chat GPTrees 24-hour CSV capture'
    Write-Host ('Mode: ' + $Mode + ' | Port: ' + $Port)
    Write-Host ('Output folder: ' + $folder)
    Write-Host 'The CSV file is flushed to disk after each SAMPLE row.'
    Write-Host 'DO NOT close this window during the official test.'
    Write-Host 'The PC must stay awake, and the Arduino must stay powered.'
    Write-Host ''
    Connect-And-Inspect $true
    $disconnected = 0

    while (-not $script:stopSeen -and -not $script:resetDetected) {
        try {
            [void](Read-One)
            if ($Mode -eq 'TEST' -and -not $script:testStopSent -and $script:runStarted -and
                ([DateTime]::Now - $script:sessionTime).TotalSeconds -ge 60) {
                Send 'STOP'
                $script:testStopSent = $true
            }
            if (([DateTime]::Now - $script:lastReport).TotalSeconds -ge 30) {
                Write-Host ('Saved sets=' + $script:sets.Count +
                            ' rows: T1=' + $script:countByTree[0] +
                            ' T2=' + $script:countByTree[1] +
                            ' T3=' + $script:countByTree[2] +
                            ' | ' + (Get-Date -Format 'HH:mm:ss'))
                $script:lastReport = [DateTime]::Now
            }
        } catch [System.TimeoutException] {
            # A time-out is normal between samples (especially after 30 minutes).
        } catch {
            Event ('DISCONNECTED: ' + $_.Exception.Message)
            if ($null -ne $script:serial) { $script:serial.Dispose(); $script:serial = $null }
            $reconnected = $false
            while (-not $reconnected -and -not $script:resetDetected) {
                Start-Sleep -Seconds 5
                try {
                    Connect-And-Inspect $false
                    $reconnected = $true
                } catch {
                    Event ('DISCONNECTED: Retry failed: ' + $_.Exception.Message)
                    if ($null -ne $script:serial) { $script:serial.Dispose(); $script:serial = $null }
                }
            }
        }
    }
    if ($script:stopSeen -and -not $script:resetDetected) { Reconcile-Buffer }
} catch {
    Event ('ERROR: Capture ended: ' + $_.Exception.Message)
    Write-Host ('ERROR: ' + $_.Exception.Message) -ForegroundColor Red
} finally {
    $csv.Flush()
    $events.Flush()
    Write-Host ''
    Write-Host '-------------------------------------'
    Write-Host ('Saved CSV: ' + $csvPath)
    Write-Host ('Sample sets captured: ' + $script:sets.Count)
    Write-Host ('TREE_01 rows: ' + $script:countByTree[0] + ' | floor: ' + $script:floorByTree[0] + ' | rail: ' + $script:railsByTree[0])
    Write-Host ('TREE_02 rows: ' + $script:countByTree[1] + ' | floor: ' + $script:floorByTree[1] + ' | rail: ' + $script:railsByTree[1])
    Write-Host ('TREE_03 rows: ' + $script:countByTree[2] + ' | floor: ' + $script:floorByTree[2] + ' | rail: ' + $script:railsByTree[2])
    if ($script:expected -ge 0) {
        $missing = @()
        for ($j = 0; $j -lt $script:expected; $j++) {
            for ($k = 0; $k -lt 3; $k++) {
                $treeName = ('TREE_0' + ($k+1))
                if (-not $script:seenPairs.Contains($j.ToString() + '/' + $treeName)) { $missing += ($j.ToString() + ':' + $treeName) }
            }
        }
        Write-Host ('Expected sets: ' + $script:expected + ' | Missing tree rows: ' + $missing.Count)
        if ($missing.Count -gt 0) {
            $missingPath = Join-Path $folder 'Missing_Rows.txt'
            [System.IO.File]::WriteAllLines($missingPath, $missing, $utf8)
            Write-Host ('See ' + $missingPath)
        }
    } else {
        Write-Host 'Run did not reach a confirmed STOP; data may be incomplete.'
    }
    if ($null -ne $script:serial) { $script:serial.Dispose() }
    $events.Dispose()
    $csv.Dispose()
}
