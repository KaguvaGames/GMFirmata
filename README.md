# GMFirmata

Control an Arduino from GameMaker. The board runs the stock **StandardFirmata** sketch (or ConfigurableFirmata), so there
is no C++ to write: the game turns pins on, reads buttons and knobs, moves servos and talks to I2C sensors from GML.

```gml
// Create
board = firmata_serial_open("COM3", function(_ev)
{
    if (_ev.type == FirmataEventType.Ready)
    {
        firmata_digital_write(_ev.board, 13, true);                          // LED on
        firmata_analog_watch(_ev.board, firmata_analog_pin(_ev.board, 0));   // a potentiometer on A0
    }
    if (_ev.type == FirmataEventType.Error) show_debug_message(_ev.message);
});

// Step: the knob moves the ship
x = firmata_analog_read_unit(board, firmata_analog_pin(board, 0)) * room_width;

// Clean Up
firmata_close(board);
```

## When to use it

**A good choice for:**

- Buttons, knobs, lights and servos on an Arduino as part of your game, with only GML to write.
- Trying your idea before you buy parts: a pretend Arduino runs inside the game on every platform.

**Better with something else:**

- A board with its own program that sends its own messages: GMAsio reads and writes the serial port directly.
- Boards that only act as a keyboard or a controller: GameMaker reads them itself, with no extension.
- An event or exhibit with no time for trials: only the pretend board was tested so far, never a real Arduino.

## Quick start

1. Put the sketch on the board, once: Arduino IDE > File > Examples > **Firmata > StandardFirmata** > Upload. Then close
   the IDE's Serial Monitor, which keeps the port to itself.
2. Add the **GMAsio** extension and the scripts `GMFirmata` and `GMFirmata_serial` to your project (and `GMFirmata_sim` to
   play without a board).
3. Open the board. `firmata_serial_find()` lists the ports that look like an Arduino, the official ones first. In a browser
   the player picks the port: call `asio_serial_request` from a click.

Most boards restart when their port is opened, so `Ready` takes about 2 seconds. Every function before that answers
`FirmataError.NotReady`.

No board at hand? `board = firmata_open(firmata_transport_sim(firmata_sim_create()), callback)` gives the game a simulated
Arduino Uno, on any platform.

## What it does

| | Functions | Sketch |
|---|---|---|
| Digital out, PWM | `firmata_digital_write`, `firmata_analog_write` | StandardFirmata |
| Digital in, with pull-up and change callbacks | `firmata_digital_watch`, `_read`, `_unwatch` | StandardFirmata |
| Analog in, threshold and sampling interval | `firmata_analog_watch`, `_read`, `_read_unit`, `firmata_set_sampling_interval` | StandardFirmata |
| Servos, in degrees or microseconds | `firmata_servo_write`, `_write_us`, `_config` | StandardFirmata |
| I2C: write, read, continuous read | `firmata_i2c_*` | StandardFirmata |
| What each pin can do, its mode and state | `firmata_pin_supports`, `_resolution`, `_query`... | StandardFirmata |
| Strings and your own sysex messages | `firmata_send_string`, `firmata_send_sysex`, `firmata_on_sysex` | StandardFirmata / your own |
| OneWire (DS18B20...) | `firmata_onewire_*` | ConfigurableFirmata |
| Stepper motors, acceleration, groups | `firmata_stepper_*` | ConfigurableFirmata (AccelStepper) |
| Rotary encoders | `firmata_encoder_*` | ConfigurableFirmata (Encoder) |

Every function, struct and enum: [docs/API.md](docs/API.md). How to wire the parts, with code for each:
[docs/GUIDE.md](docs/GUIDE.md).

**Not covered:** Firmata's serial relay, SPI, DHT, tone, scheduler and the old stepper protocol (0x72). Their messages can still
be sent and received with `firmata_send_sysex` and `firmata_on_sysex`.

## Platforms and transports

GMFirmata itself is GML and runs everywhere. What differs is how the bytes reach the board:

| Transport | Opens with | Platforms | Needs |
|---|---|---|---|
| USB serial | `firmata_serial_open` | Windows, macOS, Linux | GMAsio |
| Web Serial | `firmata_serial_open` | HTML5 in Chrome, Edge, Opera (desktop) | GMAsio |
| Network | `firmata_tcp_open` | Windows, macOS, Linux | GMAsio |
| USB cable on a phone | `firmata_usb_open` | Android | UsbSerialForAndroid + `adapters/GMFirmata_usb_android` |
| Simulated Uno | `firmata_transport_sim` | all | nothing |

A transport is a small struct (`start`, `write`, `stop`), so another way to reach a board needs no change in GMFirmata. For a
board with StandardFirmataBLE, for example, one could be written on YoYo Games' GMEXT-Bluetooth (there is none here yet).
The comment above `FirmataBoard` describes it; [docs/GUIDE.md](docs/GUIDE.md#your-own-transport) has an example.

### Why it is GML and not a native extension

Firmata is a small protocol at 57600 baud, under 6 KB per second, which is little work for GML, so C++ would gain next to
nothing. It would cost a library to build, sign and ship for each platform, a second version in
JavaScript for browsers, and a transport the game could not replace. The part that does need native code, the serial port,
is already in GMAsio.

Because of that it is a set of scripts, not an extension resource: copy them, or make a local package from them.

## Errors and callbacks

- Calls return `FirmataError.Ok` (0) or a negative `FirmataError`; `firmata_last_error()` says why, in words.
- A callback that waits for one answer is called exactly once, never from inside the call itself, and with
  `success = false` and a reason when something went wrong (a timeout, an unplugged board).
- The board's callback gets one `Ready` or one `Error`, then its events. `Closed` means the cable came out; `Restarted` that
  the board's reset button was pressed and its pins need to be set again.
- A callback keeps the `self` of the instance that made it. Close the board in Clean Up, or keep it in a persistent object.

## Demo

`source/GMFirmata_gml/GMFirmata.yyp`, made for GameMaker LTS 2026 / 2024.14:

- **Connect**: pick a port (or the simulated board) and see what the board is and what each pin does.
- **Blink**: the LED of pin 13 and a dimmed one on pin 9, with sliders for both.
- **Potentiometer**: A0 flies a ship.
- **Servo**: a slider turns a servo on pin 9.

With the simulated board the demo draws the parts on screen, so every room works without an Arduino.

## Tests

The demo runs its own tests with `GMFIRMATA_AUTOTEST=1` (in a browser, `?firmata_autotest=1`) and writes
`gmfirmata_autotest_log.txt` in the save folder.

| Command | Where |
|---|---|
| `tools/windows/run_windows.ps1` | Windows, logged in. `run_task.ps1` runs it from SSH |
| `bash tools/mac/run_mac.sh` | macOS |
| `tools/web/run_web.ps1` | HTML5, in a headless Edge on Windows |

The serial tests put the simulated board on the other end of a real port pair (com0com's COM40 / COM41 on Windows), a
virtual serial port (macOS) or a loopback Web Serial mock (browser), and behind a TCP server on the same computer.

**With a real board**: wire nothing, or follow [docs/HARDWARE_TEST.md](docs/HARDWARE_TEST.md), then

```powershell
powershell -ExecutionPolicy Bypass -File tools\windows\run_windows.ps1 -Port auto
```

### Results, 2026-12-11

| Platform | Result | Board behind |
|---|---|---|
| Windows 10 | 466 pass, 0 fail | in the game, COM40 / COM41 (com0com), TCP |
| macOS | 466 pass, 0 fail | in the game, a virtual serial port, TCP |
| HTML5, headless Edge | 467 pass, 0 fail | in the game, mock Web Serial ports |

The numbers include the Android adapter, over a stand-in for UsbSerialForAndroid.

**Every board so far was the simulated one.** It was written from Firmata's protocol documents and the firmware's source, and the
bytes of the messages are checked against those documents. Not tried yet: a real Arduino, Web Serial's port chooser, the
Android adapter on a phone, and Linux.

## Building

Nothing to build. After changing the library's comments run `python tools/make_api_docs.py`. `python tools/make_demo_project.py`
writes the demo's project files again and takes GMAsio from its repository next to this one; add `--adapters <folder>` for a copy
with the Android adapter and the stand-in that tests it.

## Support

GMFirmata is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

GMFirmata: free to use, also in games you sell. Your game's credits must say "Uses GMFirmata by Kaguva Games". See [LICENSE](LICENSE).
