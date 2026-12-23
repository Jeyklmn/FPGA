$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    foreach ($game in 'maze','flight') {
        avr-gcc -mmcu=atmega328p -DF_CPU=16000000UL -std=gnu11 -Os -Wall -Wextra -Werror "$game.c" -o "$game.elf"
        if ($LASTEXITCODE) { throw "Compilation failed for $game" }
        avr-objcopy -O ihex -R .eeprom "$game.elf" "firmware/$game.hex"
        if ($LASTEXITCODE) { throw "HEX generation failed for $game" }
    }
} finally { Pop-Location }
