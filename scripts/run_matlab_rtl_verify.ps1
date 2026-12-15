<#
.SYNOPSIS
    Automated end-to-end MATLAB-vs-RTL verification runner for PacketGuard-RTL2GDSII.

.DESCRIPTION
    1. Runs matlab/run_packetguard_sim.m in MATLAB to verify the golden reference
       model and regenerate fresh hex vectors in matlab/vectors/.
    2. Compiles all Verilog-2001 RTL modules (vlog -lint) and SystemVerilog
       testbenches (vlog -sv -lint) in QuestaSim.
    3. Executes tx_tb, tb_rx, and top_tb against the MATLAB golden vectors and
       verifies zero errors across all runs.

.PARAMETER SkipMatlab
    Skip invoking MATLAB and reuse existing vectors in matlab/vectors/.

.PARAMETER WorkDir
    Optional build/log directory (defaults to <repo>/sim_work or repo root).
#>

param(
    [switch]$SkipMatlab,
    [string]$WorkDir = ""
)

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($WorkDir)) {
    $WorkDir = $RepoRoot
}

New-Item -ItemType Directory -Force -Path $WorkDir | Out-Null
$MatlabScript = Join-Path $RepoRoot "matlab\run_packetguard_sim.m"
$MatlabLog    = Join-Path $WorkDir  "matlab_verify.log"
$VecDir       = Join-Path $RepoRoot "matlab\vectors"

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host " PacketGuard-RTL2GDSII : Automated MATLAB-vs-RTL Verification" -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan

if (-not $SkipMatlab) {
    Write-Host "[1/4] Running MATLAB golden model to regenerate vectors..."
    $matlabCmd = "try, run('$($MatlabScript -replace '\\','/')'); catch e, disp(getReport(e)); exit(1); end; exit(0);"
    & matlab -nosplash -nodesktop -wait -logfile $MatlabLog -r $matlabCmd
    if ($LASTEXITCODE -ne 0) {
        Write-Error "MATLAB simulation failed (exit $LASTEXITCODE). See $MatlabLog"
    }
    $matlabSummary = Join-Path $RepoRoot "matlab\results\matlab_sim_summary.txt"
    if (-not (Select-String -Path $matlabSummary -Pattern "ALL MATLAB GOLDEN REFERENCE CHECKS PASSED" -Quiet)) {
        Write-Error "MATLAB summary did not report PASS. See $matlabSummary"
    }
    Write-Host "  MATLAB golden reference PASSED." -ForegroundColor Green
} else {
    Write-Host "[1/4] Skipping MATLAB execution (reusing existing matlab/vectors/*.hex)..."
}

Push-Location $WorkDir
try {
    if (Test-Path (Join-Path $WorkDir "work")) {
        Remove-Item -Recurse -Force (Join-Path $WorkDir "work")
    }

    Write-Host "[2/4] Creating QuestaSim library and compiling Verilog-2001 RTL..."
    & vlib work
    if ($LASTEXITCODE -ne 0) { throw "vlib failed" }

    $rtlFiles = @(
        (Join-Path $RepoRoot "rtl\tx\tx_parity_gen.v"),
        (Join-Path $RepoRoot "rtl\tx\tx_ctrl.v"),
        (Join-Path $RepoRoot "rtl\tx\tx.v"),
        (Join-Path $RepoRoot "rtl\RX\parity_calc.v"),
        (Join-Path $RepoRoot "rtl\RX\RX_controller.v"),
        (Join-Path $RepoRoot "rtl\RX\RX.v"),
        (Join-Path $RepoRoot "rtl\top\transceiver_top.v")
    )
    & vlog -lint @rtlFiles
    if ($LASTEXITCODE -ne 0) { throw "RTL vlog -lint failed" }

    Write-Host "[3/4] Compiling SystemVerilog testbenches..."
    $tbFiles = @(
        (Join-Path $RepoRoot "verification\tx\tx_tb.sv"),
        (Join-Path $RepoRoot "verification\rx\tb.sv"),
        (Join-Path $RepoRoot "verification\top\top_tb.sv")
    )
    & vlog -sv -lint @tbFiles
    if ($LASTEXITCODE -ne 0) { throw "TB vlog -sv -lint failed" }

    Write-Host "[4/4] Running TX, RX, and Top-Level simulations against MATLAB vectors..."
    $runs = @(
        @{ Name = "tx_tb";  Log = "sim_tx.log";  Vec = ((Join-Path $VecDir "tx_vectors.hex")     -replace "\\", "/") },
        @{ Name = "tb_rx";  Log = "sim_rx.log";  Vec = ((Join-Path $VecDir "rx_vectors.hex")     -replace "\\", "/") },
        @{ Name = "top_tb"; Log = "sim_top.log"; Vec = ((Join-Path $VecDir "system_vectors.hex") -replace "\\", "/") }
    )

    foreach ($r in $runs) {
        $logPath = Join-Path $WorkDir $r.Log
        & vsim -c -voptargs="+acc" -l $logPath "+VEC_FILE=$($r.Vec)" -do "run -all; quit -f" "work.$($r.Name)"
        if ($LASTEXITCODE -ne 0) {
            throw "Simulation failed for $($r.Name) (exit $LASTEXITCODE). See $logPath"
        }
        if (-not (Select-String -Path $logPath -Pattern "STATUS\s*:\s*TEST PASSED" -Quiet)) {
            throw "$($r.Name) did not report 'STATUS : TEST PASSED'. See $logPath"
        }
        Write-Host "  $($r.Name) PASSED against MATLAB vectors." -ForegroundColor Green
    }

    Write-Host "=================================================================" -ForegroundColor Cyan
    Write-Host " ALL AUTOMATED MATLAB-VS-RTL CHECKS PASSED (TX, RX, TOP)" -ForegroundColor Green
    Write-Host "=================================================================" -ForegroundColor Cyan
}
finally {
    Pop-Location
}
