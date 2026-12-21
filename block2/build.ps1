param(
    [string] $AvrBin
)

$ErrorActionPreference = 'Stop'
if ($AvrBin) {
    $gcc = Join-Path $AvrBin 'avr-gcc.exe'
    $objcopy = Join-Path $AvrBin 'avr-objcopy.exe'
} else {
    $gcc = (Get-Command avr-gcc -CommandType Application).Source
    $objcopy = (Get-Command avr-objcopy -CommandType Application).Source
}

$programs = @(
    @{ Name = '2.1-buttons-alt'; Source = @('lab2.1/main3_alt.c') }
    @{ Name = '2.1-snake'; Source = @('lab2.1/main1-2.c') }
    @{ Name = '2.1-buttons'; Source = @('lab2.1/main3.c') }
    @{ Name = '2.2-calculator'; Source = @('lab2.2/main.c') }
    @{ Name = '2.2-calculator-alt'; Source = @('lab2.2/main_alt.c') }
    @{ Name = '2.3-ctc-4s'; Source = @('lab2.3/main.c') }
    @{ Name = '2.3-ctc-7.3s'; Source = @('lab2.3/main.c'); Define = '-DBLINK_PERIOD_MS=7300UL' }
    @{ Name = '2.3-overflow-4s'; Source = @('lab2.3/main_alt.c') }
    @{ Name = '2.3-overflow-7.3s'; Source = @('lab2.3/main_alt.c'); Define = '-DBLINK_PERIOD_MS=7300UL' }
    @{ Name = '2.4-lcd-text'; Source = @('lab2.4/main.c', 'lab2.4/lcd_lib.c') }
    @{ Name = '2.4-lcd-calculator'; Source = @('lab2.4/main2.c', 'lab2.4/lcd_lib.c') }
    @{ Name = '2.5-echo'; Source = @('lab2.5/main1.c') }
    @{ Name = '2.5-router'; Source = @('lab2.5/main2.c') }
)

$firmware = Join-Path $PSScriptRoot 'firmware'
New-Item -ItemType Directory -Force -Path $firmware | Out-Null
$elf = [System.IO.Path]::GetTempFileName()

try {
    foreach ($program in $programs) {
        $sources = @($program.Source | ForEach-Object { Join-Path $PSScriptRoot $_ })
        $flags = @('-mmcu=atmega328p', '-DF_CPU=16000000UL', '-std=gnu11',
                   '-Os', '-Wall', '-Wextra', '-Werror', '-ffunction-sections',
                   '-fdata-sections', '-Wl,--gc-sections')
        if ($program.Define) { $flags += $program.Define }

        & $gcc @flags -o $elf @sources
        if ($LASTEXITCODE -ne 0) { throw "Compilation failed: $($program.Name)" }

        $hex = Join-Path $firmware ($program.Name + '.hex')
        & $objcopy -O ihex -R .eeprom $elf $hex
        if ($LASTEXITCODE -ne 0) { throw "HEX export failed: $($program.Name)" }
        Write-Output $hex
    }
} finally {
    Remove-Item -LiteralPath $elf -ErrorAction SilentlyContinue
}
