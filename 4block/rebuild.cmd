@echo off
setlocal
cd /d "%~dp0"
if not exist rebuilt mkdir rebuilt
for %%n in (L1 L2 L3 L4 L6) do (
  call :one %%n %%n NORMAL || exit /b 1
)
call :one L1 L1_demo DEMO || exit /b 1
call :one L3 L3_demo DEMO || exit /b 1
call :one L2 L2_chase CHASE || exit /b 1
exit /b 0
:one
arm-none-eabi-gcc -mcpu=cortex-m4 -mthumb -mfloat-abi=soft -ffreestanding -fno-builtin -std=gnu11 -Os -nostdlib -T flash.ld -DIMAGE -D%3 src/%1.c start.c -lgcc -o rebuilt/%2.elf || exit /b 1
arm-none-eabi-objcopy -O ihex rebuilt/%2.elf rebuilt/%2.hex || exit /b 1
exit /b 0
