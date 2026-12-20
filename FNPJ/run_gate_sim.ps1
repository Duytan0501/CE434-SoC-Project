param(
    [string]$Netlist = "input_data/netlist/soc_netlist.v",
    [string]$LibCell = "input_data/lib/slow_vdd1v0_basiccells.v",
    [string]$Tag     = "soc_gate_postsyn",
    [switch]$Vcd
)

Push-Location $PSScriptRoot
try {
    $outDir = "output/soc_top"
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null

    $requiredFiles = @(
        $Netlist,
        $LibCell,
        "input_data/models/sram_2k_macro.v",
        "input_data/rtl/uart_rx.v",
        "input_data/tb/soc_top_shortened_tb.v"
    )

    Write-Host ">>> [1/4] Checking required files for Gate-Level Simulation ..." -ForegroundColor Cyan
    foreach ($f in $requiredFiles) {
        if (-not (Test-Path $f)) {
            throw "Missing required file: $f"
        }
        $sz = (Get-Item $f).Length
        Write-Host ("  [OK] {0} ({1:N0} bytes)" -f $f, $sz)
    }

    # Icarus Verilog does not support 'trireg' inside the unused 'HOLDX1' (dont_use) cell.
    # Keep the original PDK file untouched and create a sanitized copy in output/soc_top/.
    Write-Host ">>> [2/4] Preparing Icarus-compatible stdcell library copy ..." -ForegroundColor Cyan
    if (Select-String -Path $Netlist -Pattern "\bHOLDX1\b" -Quiet) {
        throw "Netlist instantiates HOLDX1 which uses trireg; please simulate with Cadence Xcelium (xrun)."
    }
    $cleanLib = "$outDir/stdcell_iverilog.v"
    $libText = Get-Content -Raw -Path $LibCell
    $libText = $libText -replace 'trireg\s*\([^)]*\)\s*(\w+)\s*;', 'wire $1; // sanitized from unused HOLDX1 for iverilog'
    Set-Content -Path $cleanLib -Value $libText -NoNewline

    $vvpOut = "$outDir/$Tag.vvp"
    $logOut = "$outDir/$Tag.log"
    $vcdOut = "$outDir/$Tag.vcd"

    $simFiles = @(
        $Netlist,
        $cleanLib,
        "input_data/models/sram_2k_macro.v",
        "input_data/rtl/uart_rx.v",
        "input_data/tb/soc_top_shortened_tb.v"
    )

    $ivArgs = @(
        "-g2005",
        "-DGATE_SIM",
        "-s", "soc_top_shortened_tb",
        "-o", $vvpOut
    )
    if ($Vcd) { $ivArgs += "-DDUMP_VCD" }
    $ivArgs += $simFiles

    Write-Host ">>> [3/4] Compiling Gate-Level Netlist + StdCells + SRAM + TB -> $vvpOut ..." -ForegroundColor Cyan
    & iverilog @ivArgs
    if ($LASTEXITCODE -ne 0) { throw "iverilog compile failed!" }

    Write-Host ">>> [4/4] Running Gate-Level Simulation -> $logOut ..." -ForegroundColor Cyan
    & vvp $vvpOut | Tee-Object -FilePath $logOut
    if ($LASTEXITCODE -ne 0) { throw "vvp simulation failed!" }

    if ($Vcd -and (Test-Path "soc_sim_shortened.vcd")) {
        Move-Item -Force "soc_sim_shortened.vcd" $vcdOut
        Write-Host ">>> VCD saved to: $vcdOut" -ForegroundColor Green
    }

    Write-Host ">>> Gate-Level Simulation completed! Log saved in: $logOut" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] $_" -ForegroundColor Red
    exit 1
} finally {
    Pop-Location
}
