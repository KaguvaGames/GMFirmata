# GMFirmata guide

Wiring and code for each kind of part. `board` is the struct `firmata_serial_open` returned, after its `Ready` event.
The exact arguments are in [API.md](API.md).

Pins are the board's own numbers. Analog inputs have a number of their own that changes between boards (A0 is pin 14 on an
Uno, 54 on a Mega), so ask for it: `firmata_analog_pin(board, 0)`.

## LED

Pin 9 -> 220 ohm resistor -> LED (long leg) -> GND. Pin 13 has an LED on the board itself.

```gml
firmata_digital_write(board, 13, true);
firmata_analog_write(board, 9, 128);   // PWM: half brightness, on the pins marked ~
```

Writing the same value again sends nothing, so both are fine in a Step event.

## Button

Between pin 2 and GND, with the board's own pull-up resistor: pressed reads 0.

```gml
firmata_digital_watch(board, 2, function(_ev)
{
    if (_ev.value == 0) jump();
}, FirmataPinMode.InputPullup);
```

Contacts bounce: one press can send two or three quick changes. Ignore those that come within 20 ms of the last one when
it matters.

## Potentiometer

Outer legs to 5V and GND, the middle one to A0.

```gml
knob = firmata_analog_pin(board, 0);
firmata_analog_watch(board, knob);
// Step
x = firmata_analog_read_unit(board, knob) * room_width;
```

Analog inputs flicker by 1 or 2 units, and one with nothing connected reads noise. Smooth it with
`x = lerp(x, target, 0.3)`, or give `firmata_analog_watch` a threshold when you use its callback.
`firmata_set_sampling_interval(board, 10)` reads faster than the usual 19 ms.

## Servo

Signal (orange or white) to pin 9, brown or black to GND, red to 5V. Anything bigger than a small hobby servo needs its own
5V supply, with its GND joined to the board's.

```gml
firmata_servo_write(board, 9, 90);              // degrees
firmata_servo_config(board, 9, 1000, 2000);     // when 0 and 180 are not where they should be
```

## I2C sensor

SDA and SCL are A4 and A5 on an Uno. This one is an MPU-6050 motion sensor at address 0x68:

```gml
firmata_i2c_write(board, 0x68, [0x6B, 0]);      // wake it up
firmata_i2c_read_continuous(board, 0x68, 0x3B, 6, function(_r)
{
    if (!_r.success) return;
    var _x = _r.data[0] * 256 + _r.data[1];
    if (_x > 32767) _x -= 65536;
    tilt = _x / 16384;                          // in g
});
```

Join bytes with arithmetic, as above, when the game also runs in a browser: there `<<` and `|` give a 64-bit integer, and
multiplying one of those by a fraction loses the fraction (`real()` turns it into a normal number).

`Incomplete` with no data means that nothing answered at that address. One read brings at most 62 bytes and one write takes
30: the stock firmware's message buffer has 64.

## OneWire thermometer (ConfigurableFirmata)

A DS18B20 on pin 4, with a 4.7k resistor between its data line and 5V.

```gml
firmata_onewire_search(board, 4, function(_r)
{
    if (!_r.success || array_length(_r.addresses) == 0) return;
    rom = _r.addresses[0];
    var _q = new FirmataOneWireRequest();
    _q.address = rom;
    _q.write = [0x44];                          // measure...
    _q.delay_ms = 750;                          // ...which takes this long
    firmata_onewire_transfer(board, 4, _q);
    _q = new FirmataOneWireRequest();
    _q.address = rom;
    _q.write = [0xBE];                          // read the result
    _q.read = 9;
    firmata_onewire_transfer(board, 4, _q, function(_r)
    {
        if (!_r.success || firmata_onewire_crc8(_r.data, 8) != _r.data[8]) return;
        var _t = _r.data[1] * 256 + _r.data[0];
        if (_t > 32767) _t -= 65536;
        celsius = _t / 16;
    });
});
```

The board does nothing else during `delay_ms`. To keep it responsive, leave the delay at 0 and read after a second, with an
alarm.

## Stepper motor (ConfigurableFirmata)

With a step and direction driver (A4988, DRV8825, TMC2209):

```gml
var _c = new FirmataStepperConfig(FirmataStepperWires.Driver, [3, 4]);   // step, direction
_c.enable_pin = 5;
firmata_stepper_config(board, 0, _c);
firmata_stepper_enable(board, 0, true);
firmata_stepper_set_speed(board, 0, 400);          // steps per second
firmata_stepper_set_acceleration(board, 0, 200);
firmata_stepper_move_to(board, 0, 1600, function(_r) { if (_r.success) show_debug_message("there"); });
```

A 28BYJ-48 with its ULN2003 board is `FirmataStepperWires.Four`.

## Rotary encoder (ConfigurableFirmata)

```gml
firmata_encoder_attach(board, 0, 2, 3, function(_r) { wheel = _r.value; });
```

## Your own sketch

Commands 0x01 to 0x0F are free. Data bytes go up to 127, so bigger ones are packed:

```gml
firmata_on_sysex(board, 0x02, function(_ev) { score = firmata_decode_pairs(_ev.data)[0]; });
firmata_send_sysex(board, 0x01, firmata_encode_pairs([200, 13]));
```

```cpp
// In the sketch's sysexCallback(byte command, byte argc, byte *argv)
case 0x01: {
  byte level = argv[0] | (argv[1] << 7);
  Firmata.sendSysex(0x02, 1, &level);   // sends it as a pair of 7-bit bytes
  break;
}
```

## Unplugging and restarting

```gml
function on_board(_ev)
{
    switch (_ev.type)
    {
        case FirmataEventType.Ready:
        case FirmataEventType.Restarted: set_pins_up(); break;   // after a reset every pin is back to its default
        case FirmataEventType.Closed:    alarm[0] = game_get_speed(gamespeed_fps); break;  // try to open it again
        case FirmataEventType.Error:     show_debug_message(_ev.message); break;
        case FirmataEventType.Text:      show_debug_message("board: " + _ev.text); break;  // the firmware's own errors
    }
}
```

`firmata_close` leaves the outputs as they are. Call `firmata_reset` first to turn them off.

## Your own transport

```gml
function MyTransport() constructor
{
    name = "mine";
    static start = function(_link)           // open it; later call _link.opened(), _link.received(buffer, size)...
    {
        link = _link;
        _link.opened();
    }
    static write = function(_buffer, _size)  // send bytes 0 to _size - 1; copy them, the buffer is used again
    {
        return 0;                            // a negative number = it failed
    }
    static stop = function() {}              // close it
}
board = firmata_open(new MyTransport(), on_board);
```

Call `link.closed(message)` when the connection is lost and `link.failed(message)` when it cannot be opened. Bytes can arrive
in pieces of any size.

## When it does not answer

| What happens | Usual reason |
|---|---|
| `Error`, the port could not be opened | Another program has it: the Arduino IDE's Serial Monitor, or a second copy of the game |
| `Error`, Timeout | No Firmata sketch on the board, or another baud rate. StandardFirmata uses 57600, ConfigurableFirmata often 115200 |
| Timeout only the first time | A slow bootloader: raise `FirmataOptions.handshake_timeout_ms` |
| Values stop coming, commands get lost | Too much traffic for 57600 baud: watch fewer analog pins or raise the sampling interval |
| `Unsupported` | That pin cannot do it, or the sketch leaves the feature out: look at `firmata_pin_supports` |
| A servo twitches and the board restarts | It draws more power than USB gives: use a separate supply |
