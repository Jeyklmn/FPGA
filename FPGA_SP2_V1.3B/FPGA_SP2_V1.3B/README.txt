Практики FPGA 3.1 и 3.2
Плата HelloFPGA Smart ZYNQ SP2 V1.3B

КАК ПЕРЕНЕСТИ НА ФЛЕШКЕ

1. Скопируй архив на флешку целиком.
2. В аудитории распакуй его. Для пересборки удобна короткая папка с именем
   латиницей, например C:\FPGA\SP2. Внутреннюю структуру папок сохрани.
3. Для показа на плате используй файлы из bitstreams. Достаточно Vivado Lab
   или полного Vivado с рабочим подключением JTAG. Для открытия RTL-проекта
   и пересборки использовали Vivado ML Standard 2025.2 с Zynq-7000.

ДЕМОНСТРАЦИЯ НА ПЛАТЕ

1. Подключи плату кабелем с передачей данных к её USB-C JTAG UART.
   Этот разъём также питает плату. Должен загореться POWER.
2. В Vivado: Open Hardware Manager → Open Target → Auto Connect.
   В списке Hardware ожидается xc7z020_1.
3. Правой кнопкой по xc7z020_1 → Program Device. В Bitstream file выбери
   один из файлов ниже. Debug probes file оставь пустым. Нажми Program.
   Это временная загрузка по JTAG. QSPI и переключатели S1/S2 для этой
   демонстрации оставь в исходном состоянии.
4. Для UART открой Device Manager → Ports (COM & LPT). Нужен канал C
   встроенного FT4232HL. В свойствах порта → Details → Device instance path
   у него идентификатор FTDIBUS с серийным суффиксом C. На домашнем ПК
   это был COM5. В аудитории номер может отличаться.
5. В UART_TERMINAL.txt есть команды PowerShell, которые уже работали
   на этой плате. Скорость 115200, 8 бит, без чётности, один стоп-бит,
   управление потоком None. При использовании другого терминала
   выключи локальное эхо.

Файл .bit           Что показать
test1.bit           LED1 горит 0,5 с и гаснет на 0,5 с.
button_leds.bit     При отпущенной KEY1 горит LED1. При нажатии горит LED2.
test2.bit           LED1 мигает, в терминале идут примерно два @ в секунду.
uart_send_one.bit   В терминале появляется 1 примерно раз в секунду.
uart_echo.bit       Нажми 1, дождись RX 0x31, затем A, ожидается RX 0x41.

ПРОЕКТЫ ДЛЯ ПОКАЗА И ПЕРЕСБОРКИ

В Vivado ML Standard выбери File → Project → Open и открой нужный .xpr.
Пути в этом списке отсчитываются от распакованной папки.

FPGA 3.1
  fpga-3.1/blink_sp2/blink_sp2.xpr
    Синтез: test1.sv, led_blink.v. Ограничения: led_blink_sp2_v13b.xdc.
    Тест: led_blink_tb.sv. При необходимости добавь его через
    Add Sources → Add or Create Simulation Sources и выбери led_blink_tb
    через Set as Top в разделе Simulation Sources.
  fpga-3.1/button_sp2/button_sp2.xpr
    Синтез: button_leds.v. Ограничения: button_leds_sp2_v13b.xdc.
    Тест: button_leds_tb.sv.

FPGA 3.2
  fpga-3.2/test2_sp2/test2_sp2.xpr
    Синтез: test2.sv, led_blink.v и UART-ядро. Ограничения: test2_sp2_v13b.xdc.
    Тест: test2_tb.sv. Учебный вариант отправляет ASCII @ (0x40).
  fpga-3.2/uart_send_one_sp2/uart_send_one_sp2.xpr
    Синтез: uart_send_one.v и UART-ядро. Ограничения: uart_send_one_sp2_v13b.xdc.
    Тест: uart_send_one_tb.sv.
  fpga-3.2/uart_echo_sp2/uart_echo_sp2.xpr
    Синтез: uart_echo.v и UART-ядро. Ограничения: uart_echo_sp2_v13b.xdc.
    Тест: uart_echo_tb.sv. Буфер обвязки хранит один ожидающий байт.
    Для демонстрации отправляй следующий символ после появления ответа.

UART-ядро: baud_rate_gen.v, transmitter.v, receiver.v и uart.v в
fpga-3.2/archive-original. Там же исходный testbench.v. В нём есть
include "uart.v". Для отдельного прогона исходного теста используй
testbench.v и три модуля ядра без отдельной компиляции uart.v.

Все ограничения подготовлены для V1.3B. Согласованный расчётный Part
xc7z020clg484-1. Маркировка скоростного класса физического чипа закрыта.
Такт PL 50 МГц (M19, 20 нс). LED1 P20, LED2 P21, KEY1 K21.
UART: RX M17, TX L17. Стандарт LVCMOS33.

В проектах с подключёнными тестами: Run Simulation → Run Behavioral
Simulation. Для пересборки: Generate Bitstream запускает синтез и
реализацию. В случае ошибки UCIO-1 или NSTD-1 проверь, что выбраны
нужный Top и его XDC. Менять серьёзность этих ошибок не нужно.

Результаты и снимки экрана находятся в evidence.
