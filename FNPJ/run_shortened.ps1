param(
    [switch]$Synth,
    [switch]$Vcd,
    [switch]$NoFw
)

Push-Location $PSScriptRoot
try {
    $outDir = "output/soc_top"
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null

    if (-not $NoFw) {
        Write-Host ">>> [1/5] Compiling main_shortened.c ..." -ForegroundColor Cyan
        & riscv-none-elf-gcc -march=rv32i -mabi=ilp32 -Os -nostdlib -ffreestanding -fno-builtin -mno-relax `
            -T input_data/fw/link.ld input_data/fw/start.S input_data/fw/main_shortened.c `
            -o input_data/fw/firmware_shortened.elf
        if ($LASTEXITCODE -ne 0) { throw "GCC compile failed!" }

        Write-Host ">>> [2/5] Exporting binary ..." -ForegroundColor Cyan
        & riscv-none-elf-objcopy -O binary input_data/fw/firmware_shortened.elf input_data/fw/firmware_shortened.bin
        if ($LASTEXITCODE -ne 0) { throw "objcopy failed!" }

        Write-Host ">>> [3/5] Generating rom_shortened.hex & rom_case_shortened.txt ..." -ForegroundColor Cyan
        & python input_data/fw/bin2hex.py input_data/fw/firmware_shortened.bin input_data/rtl/rom_shortened.hex input_data/fw/rom_case_shortened.txt
        if ($LASTEXITCODE -ne 0) { throw "bin2hex.py failed!" }
    }

    $tag    = if ($Synth) { "soc_synth_shortened" } else { "soc_sim_shortened" }
    $vvpOut = "$outDir/$tag.vvp"
    $logOut = "$outDir/$tag.log"
    $vcdOut = "$outDir/$tag.vcd"

    $ivArgs = @("-g2005", "-s", "soc_top_shortened_tb", "-o", $vvpOut)
    if ($Synth) { $ivArgs += "-DSYNTHESIS" }
    if ($Vcd)   { $ivArgs += "-DDUMP_VCD" }
    $ivArgs += @("-f", "input_data/rtl/rtl.f", "input_data/models/sram_2k_macro.v", "input_data/tb/soc_top_shortened_tb.v")

    Write-Host ">>> [4/5] Compiling RTL + TB -> $vvpOut ..." -ForegroundColor Cyan
    & iverilog @ivArgs
    if ($LASTEXITCODE -ne 0) { throw "iverilog compile failed!" }

    Write-Host ">>> [5/5] Running simulation -> $logOut ..." -ForegroundColor Cyan
    if ($Synth) {
        & vvp $vvpOut | Tee-Object -FilePath $logOut
    } else {
        & vvp $vvpOut "+romhex=input_data/rtl/rom_shortened.hex" | Tee-Object -FilePath $logOut
    }
    if ($LASTEXITCODE -ne 0) { throw "vvp simulation failed!" }

    if ($Vcd -and (Test-Path "soc_sim_shortened.vcd")) {
        Move-Item -Force "soc_sim_shortened.vcd" $vcdOut
        Write-Host ">>> VCD saved to: $vcdOut" -ForegroundColor Green
    }
    Write-Host ">>> Outputs saved in: $outDir/" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] $_" -ForegroundColor Red
} finally {
    Pop-Location
}