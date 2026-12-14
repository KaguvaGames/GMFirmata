# Testing with a real Arduino

## Automatic part (2 minutes, nothing wired)

1. Arduino IDE > File > Examples > Firmata > **StandardFirmata** > Upload. Close the Serial Monitor.
2. `powershell -ExecutionPolicy Bypass -File tools\windows\run_windows.ps1 -Port auto`
   (macOS: `GMFIRMATA_PORT=auto bash tools/mac/run_mac.sh`). Name the port instead of `auto` when there are several.
3. The LED of pin 13 lights for a second, and the log ends in `done pass=N fail=0`.

It checks the handshake after the board's restart, the pins' capabilities, digital out confirmed by the board, pull-up input,
analog readings, PWM and servo pins, and an I2C read with nobody there.

## By hand, with the demo

- [ ] **Blink**: the LED follows the blink slider; an LED on pin 9 follows the brightness slider.
- [ ] **Potentiometer**: the knob on A0 flies the ship from side to side, without jumps.
- [ ] **Servo**: it follows the slider from 0 to 180.
- [ ] Press the board's reset button: the demo goes on by itself (`Restarted`).
- [ ] Pull the cable out: the demo says so and does not freeze. Plug it in and connect again.
- [ ] Open the demo with the Serial Monitor open: a clear error, no freeze.

## Other boards and ways to connect

- [ ] A board with its own USB (Leonardo, Micro, Pico): these only talk with DTR up, and do not restart on opening.
- [ ] A clone with a CH340 chip: `firmata_serial_find()` finds it.
- [ ] Chrome or Edge: the port chooser, then Blink.
- [ ] Android with an OTG cable: `firmata_usb_open`, and the "allow access" dialog.
- [ ] ConfigurableFirmata: a DS18B20, a stepper with its driver, an encoder.
