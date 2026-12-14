# GMFirmata API

Written by `tools/make_api_docs.py` from the comments in the scripts; edit those, not this file.

## GMFirmata

The library. Needs nothing else.

### enum FirmataError

| Member | Value | |
|---|---|---|
| Ok | 0 |  |
| InvalidBoard | -1 | not a board (or undefined) |
| InvalidArgument | -2 | a value out of range: a pin the board does not have, a stepper number, data over 7 bits... |
| NotReady | -3 | the board has not answered yet: wait for the Ready event |
| NotConnected | -4 | the board was closed or unplugged |
| Unsupported | -5 | this pin or firmware cannot do it |
| Timeout | -6 | the board did not answer in time |
| TooLong | -7 | the message does not fit the board's buffer (FirmataOptions.max_sysex) |
| TransportFailed | -8 | the port could not be opened or written |
| Cancelled | -9 | firmata_close, firmata_reset, a board restart or a newer request ended it |
| Incomplete | -10 | the device answered with fewer bytes than asked (I2C: nothing at that address) |

### enum FirmataState

| Member | Value | |
|---|---|---|
| Closed | 0 |  |
| Opening | 1 | the transport is opening |
| Handshake | 2 | asking the board what it is |
| Ready | 3 |  |

### enum FirmataEventType

| Member | Value | |
|---|---|---|
| Ready | 0 | the board answered: its pins are known and every call works |
| Closed | 1 | unplugged / connection lost after Ready. The struct stays readable; open a new board to go on |
| Error | 2 | it could not be opened or did not answer (error, message). Exactly one of Ready / Error comes |
| Restarted | 3 | the board reset itself (reset button, power dip): every pin is back to its default, set them again |
| Digital | 4 | a watched digital pin changed: pin, value (0 / 1) |
| Analog | 5 | a watched analog pin changed: pin, channel, value |
| Text | 6 | the board sent a string: text (StandardFirmata reports its errors this way) |
| Sysex | 7 | a sysex message GMFirmata does not know: command, data (7-bit bytes) |

### enum FirmataPinMode

| Member | Value | |
|---|---|---|
| Unknown | -1 | not set since the board started |
| Input | 0 |  |
| Output | 1 |  |
| Analog | 2 |  |
| Pwm | 3 |  |
| Servo | 4 |  |
| Shift | 5 |  |
| I2c | 6 |  |
| OneWire | 7 |  |
| Stepper | 8 |  |
| Encoder | 9 |  |
| Serial | 10 |  |
| InputPullup | 11 |  |
| Spi | 12 |  |
| Sonar | 13 |  |
| Tone | 14 |  |
| Dht | 15 |  |
| Count | 16 |  |

### enum FirmataStepperWires

| Member | Value | |
|---|---|---|
| Driver | 1 | a step + direction driver (A4988, DRV8825, TMC2209, EasyDriver...) |
| Two | 2 |  |
| Three | 3 |  |
| Four | 4 |  |

### enum FirmataStepperStep

| Member | Value | |
|---|---|---|
| Whole | 0 |  |
| Half | 1 |  |
| Quarter | 2 |  |
| Eighth | 3 |  |
| Sixteenth | 4 |  |

### struct FirmataOptions

`new FirmataOptions()`

Options of firmata_open and the functions built on it. Change the fields you need.

| Field | Starts as | |
|---|---|---|
| handshake_timeout_ms | `10000` | Error (Timeout) when the board has not told what it is after this long |
| retry_ms | `1000` | an unanswered handshake question is sent again after this long |
| reply_timeout_ms | `1000` | I2C / OneWire / pin state... answers; a late one is dropped |
| max_sysex | `64` | the firmware's message buffer (MAX_DATA_BYTES). 64 in the stock sketches |
| skip_unchanged | `true` | writing the value a pin already has sends nothing |

### struct FirmataEvent

`new FirmataEvent(type, board)`

What the board's callback and the pin callbacks get

| Field | Starts as | |
|---|---|---|
| type | `type` | FirmataEventType |
| board | `board` |  |
| pin | `-1` |  |
| channel | `-1` | Analog: the analog channel (0 = A0) |
| value | `0` |  |
| text | `""` |  |
| command | `0` | Sysex: its id |
| data | `[]` | Sysex: its bytes, 7 bits each |
| error | `FirmataError.Ok` |  |
| message | `""` |  |

### struct FirmataResult

`new FirmataResult(board, kind)`

What the callback of one request gets

| Field | Starts as | |
|---|---|---|
| board | `board` |  |
| kind | `kind` | "i2c", "onewire", "onewire_search", "pin_state", "stepper", "stepper_position", "stepper_group", "encoder" |
| success | `false` |  |
| error | `FirmataError.Ok` |  |
| message | `""` |  |
| pin | `-1` |  |
| device | `-1` | I2C address, stepper / encoder / group number |
| reg | `-1` | I2C: the register asked for |
| value | `0` | pin_state: the state; stepper / encoder: the position |
| mode | `FirmataPinMode.Unknown` | pin_state |
| data | `[]` | I2C / OneWire: the bytes read |
| addresses | `[]` | onewire_search: one array of 8 bytes per device |

### struct FirmataStepperConfig

`new FirmataStepperConfig(wires, pins)`

firmata_stepper_config: which pins a stepper motor is on

- `wires` (enum.FirmataStepperWires)
- `pins` (array<real>) Driver: [step, direction]. Two / three / four wires: the motor pins in order

| Field | Starts as | |
|---|---|---|
| wires | `wires` |  |
| pins | `pins` |  |
| step_size | `FirmataStepperStep.Whole` |  |
| enable_pin | `-1` | the driver's enable pin, or -1 |
| invert | `0` | bits: 1 = first pin, 2 = second, 4 = third, 8 = fourth, 16 = enable pin |

### struct FirmataOneWireRequest

`new FirmataOneWireRequest()`

firmata_onewire_transfer: one exchange on a OneWire pin, done in this order: reset, select, write, read, delay

| Field | Starts as | |
|---|---|---|
| reset | `true` |  |
| address | `undefined` | the device's 8 bytes (from firmata_onewire_search), or undefined = every device (skip ROM) |
| select | `true` | false: neither select nor skip (go on with the device already selected) |
| write | `[]` | bytes to write |
| read | `0` | how many bytes to read after writing |
| delay_ms | `0` | the board waits this long at the end (a sensor's conversion time) |

### firmata_get_version

`firmata_get_version()`

The library's version

Returns `string`

### firmata_last_error

`firmata_last_error()`

Why the last call that failed did

Returns `string`

### firmata_shutdown

`firmata_shutdown()`

Closes every board and drops every callback. Optional at game end.

### struct FirmataBoard

`new FirmataBoard(transport, callback, options)`

A board, made by firmata_open. Read state / protocol_* / firmware_* / pins freely; change nothing.

| Field | Starts as | |
|---|---|---|
| state | `FirmataState.Opening` |  |
| transport | `transport` |  |
| options | `options` |  |
| callback | `callback` |  |
| protocol_major | `0` |  |
| protocol_minor | `0` |  |
| firmware_name | `""` |  |
| firmware_major | `0` |  |
| firmware_minor | `0` |  |
| pins | `[]` | per pin: modes[mode] = resolution in bits or -1, channel, mode, value... |
| channels | `[]` | analog channel -> pin |
| sampling_ms | `19` |  |
| bytes_received | `0` |  |
| bytes_sent | `0` |  |

### firmata_open

`firmata_open(transport, callback = undefined, options = undefined)`

Opens a board through a transport (firmata_serial_open and friends call this). Returns the board at once; the callback gets exactly one Ready or Error, then the board's other events.

- `transport` (struct) firmata_transport_serial(...), firmata_transport_sim(...) or your own
- `[callback]` (function) function(FirmataEvent)
- `[options]` (struct.FirmataOptions)

Returns `struct.FirmataBoard`

### firmata_close

`firmata_close(board)`

Closes the board. Requests still waiting answer Cancelled; the board's callback gets nothing more. Outputs keep their last value: call firmata_reset first to let go of them.

### firmata_is_ready

`firmata_is_ready(board)`

Returns `bool` true from the Ready event until the board is closed or unplugged

### firmata_get_state

`firmata_get_state(board)`

Returns `enum.FirmataState` Closed for anything that is not a board

### firmata_get_info

`firmata_get_info(board)`

What the board is, or undefined when board is not one

Returns `struct`

### firmata_reset

`firmata_reset(board)`

Resets the firmware's state: outputs off, servos released, watches and continuous reads stopped

### firmata_set_sampling_interval

`firmata_set_sampling_interval(board, ms)`

How often the board sends watched analog pins and continuous I2C reads (every 19 ms unless you change it)

- `board` (struct.FirmataBoard)
- `ms` (real) 1 to 16383. Short intervals with many pins can fill a 57600 baud line

### firmata_pin_count

`firmata_pin_count(board)`

Returns `real` how many pins the board has (0 before Ready)

### firmata_analog_pin

`firmata_analog_pin(board, channel)`

The pin number of an analog input: firmata_analog_pin(board, 0) is A0

Returns `real` the pin, or -1 when the board does not have that channel

### firmata_pin_supports

`firmata_pin_supports(board, pin, mode)`

Returns `bool` whether the pin can be used in a FirmataPinMode

### firmata_pin_resolution

`firmata_pin_resolution(board, pin, mode)`

Returns `real` the mode's resolution in bits on that pin (10 = 0 to 1023), or -1 when the pin cannot do it

### firmata_pin_get_mode

`firmata_pin_get_mode(board, pin)`

Returns `enum.FirmataPinMode` the mode it was last set to (Unknown before that)

### firmata_pin_set_mode

`firmata_pin_set_mode(board, pin, mode)`

Sets what a pin does and ends its watch. Rarely needed: the write and watch functions set the mode themselves.

- `board` (struct.FirmataBoard)
- `pin` (real)
- `mode` (enum.FirmataPinMode)

### firmata_pin_mode_name

`firmata_pin_mode_name(mode)`

A FirmataPinMode in words

### firmata_pin_query

`firmata_pin_query(board, pin, callback)`

Asks the board what mode a pin is in and its state: the value written to an output, 1 = pull-up on for an input

- `board` (struct.FirmataBoard)
- `pin` (real)
- `callback` (function) function(FirmataResult): mode, value

### firmata_digital_write

`firmata_digital_write(board, pin, on)`

Turns an output pin on or off

- `board` (struct.FirmataBoard)
- `pin` (real)
- `on` (bool)

### firmata_digital_watch

`firmata_digital_watch(board, pin, callback = undefined, mode = FirmataPinMode.Input)`

Starts reading a digital pin: the board sends its value now and whenever it changes. Read it with firmata_digital_read, or from the callback / the board's Digital events.

- `board` (struct.FirmataBoard)
- `pin` (real)
- `[callback]` (function) function(FirmataEvent): pin, value (0 / 1)
- `[mode]` (enum.FirmataPinMode) InputPullup for a button between the pin and GND (pressed = 0), else Input

### firmata_digital_unwatch

`firmata_digital_unwatch(board, pin)`

Stops reading a digital pin

### firmata_digital_read

`firmata_digital_read(board, pin)`

The last value of a watched digital pin: 0 or 1 (0 until the first one arrives)

### firmata_analog_write

`firmata_analog_write(board, pin, value)`

PWM: how strong an output pin is (LED brightness, motor speed)

- `board` (struct.FirmataBoard)
- `pin` (real)
- `value` (real) 0 to 255 on most boards (2^firmata_pin_resolution(board, pin, FirmataPinMode.Pwm) - 1); clamped and rounded

### firmata_analog_watch

`firmata_analog_watch(board, pin, callback = undefined, threshold = 1)`

Starts reading an analog pin: the board sends it every sampling interval. Read it with firmata_analog_read, or from the callback / the board's Analog events.

- `board` (struct.FirmataBoard)
- `pin` (real) the pin number: firmata_analog_pin(board, 0) for A0
- `[callback]` (function) function(FirmataEvent): pin, channel, value
- `[threshold]` (real) events come only when the value moved at least this much (analog inputs flicker by 1 or 2)

### firmata_analog_unwatch

`firmata_analog_unwatch(board, pin)`

Stops reading an analog pin

### firmata_analog_read

`firmata_analog_read(board, pin)`

The last value of a watched analog pin, as the board sends it: 0 to 1023 on most (0 until the first one arrives)

### firmata_analog_read_unit

`firmata_analog_read_unit(board, pin)`

The last value of a watched analog pin from 0 to 1, whatever the board's resolution

### firmata_servo_write

`firmata_servo_write(board, pin, angle)`

Moves a servo

- `board` (struct.FirmataBoard)
- `pin` (real)
- `angle` (real) 0 to 180 degrees; clamped and rounded. (A continuous servo: 90 = stop)

### firmata_servo_write_us

`firmata_servo_write_us(board, pin, microseconds)`

Moves a servo by pulse width, finer than degrees

- `board` (struct.FirmataBoard)
- `pin` (real)
- `microseconds` (real) 544 to 2400 (smaller values would be read as degrees); clamped and rounded

### firmata_servo_config

`firmata_servo_config(board, pin, min_us, max_us)`

Sets the pulse widths of 0 and 180 degrees, for a servo that does not turn all the way (Arduino's: 544 and 2400)

### firmata_i2c_config

`firmata_i2c_config(board, delay_us = 0)`

Turns I2C on. The other firmata_i2c_* calls do it by themselves; call it to set a delay.

- `board` (struct.FirmataBoard)
- `[delay_us]` (real) how long the board waits between naming a register and reading it (slow sensors)

### firmata_i2c_write

`firmata_i2c_write(board, address, bytes)`

Writes bytes to an I2C device (up to 30 with the stock firmware)

- `board` (struct.FirmataBoard)
- `address` (real) 7-bit (0x3C, 0x68...)
- `bytes` (array<real>|string|id.buffer) usually the register first: [0x6B, 0]

### firmata_i2c_read

`firmata_i2c_read(board, address, register, count, callback, restart = false)`

Reads from an I2C device once

- `board` (struct.FirmataBoard)
- `address` (real)
- `register` (real) where to start reading, or -1 for a device without registers
- `count` (real) bytes to read, 1 to 62
- `callback` (function) function(FirmataResult): data; Incomplete when the device sent less (not there: 0 bytes)
- `[restart]` (bool) keep the bus between naming the register and reading (some sensors need it)

### firmata_i2c_read_continuous

`firmata_i2c_read_continuous(board, address, register, count, callback, restart = false)`

Reads from an I2C device again and again, every sampling interval, until firmata_i2c_stop (the firmware keeps up to 8 of these). The callback gets every reading.

- `board` (struct.FirmataBoard)
- `address` (real)
- `register` (real)
- `count` (real)
- `callback` (function) function(FirmataResult), many times
- `[restart]` (bool)

### firmata_i2c_stop

`firmata_i2c_stop(board, address)`

Stops every continuous read of an I2C device

### firmata_onewire_config

`firmata_onewire_config(board, pin, power = true)`

Sets a pin up for OneWire. The other firmata_onewire_* calls do it by themselves, with power left on.

- `board` (struct.FirmataBoard)
- `pin` (real)
- `[power]` (bool) keep the line powered after a write, for devices without their own supply ("parasitic" DS18B20)

### firmata_onewire_search

`firmata_onewire_search(board, pin, callback, alarms = false)`

Finds the devices on a OneWire pin

- `board` (struct.FirmataBoard)
- `pin` (real)
- `callback` (function) function(FirmataResult): addresses = an array of 8 bytes per device (the first is its family, 0x28 = DS18B20; the last a checksum, see firmata_onewire_crc8)
- `[alarms]` (bool) only the devices in alarm

### firmata_onewire_transfer

`firmata_onewire_transfer(board, pin, request, callback = undefined)`

One exchange with a OneWire device: reset, select, write, read, delay (each part optional)

- `board` (struct.FirmataBoard)
- `pin` (real)
- `request` (struct.FirmataOneWireRequest)
- `[callback]` (function) function(FirmataResult): data = the bytes read. Without a read it is called once sent

### firmata_onewire_crc8

`firmata_onewire_crc8(bytes, count)`

The Dallas / Maxim checksum of bytes 0 .. count-1. A good address or DS18B20 reading has it as its last byte

### firmata_stepper_config

`firmata_stepper_config(board, stepper, config)`

Sets a stepper motor up. Call it before anything else on that stepper, then set its speed.

- `board` (struct.FirmataBoard)
- `stepper` (real) a number you choose, 0 to 9
- `config` (struct.FirmataStepperConfig)

### firmata_stepper_set_speed

`firmata_stepper_set_speed(board, stepper, speed)`

The stepper's speed (its top speed when it accelerates), in steps per second

### firmata_stepper_set_acceleration

`firmata_stepper_set_acceleration(board, stepper, acceleration)`

The stepper's acceleration and deceleration, in steps per second per second; 0 = none (full speed at once)

### firmata_stepper_move

`firmata_stepper_move(board, stepper, steps, callback = undefined)`

Turns the stepper by a number of steps (negative = the other way)

- `board` (struct.FirmataBoard)
- `stepper` (real)
- `steps` (real)
- `[callback]` (function) function(FirmataResult) when it gets there: value = the position. Cancelled when another move of this stepper replaces it

### firmata_stepper_move_to

`firmata_stepper_move_to(board, stepper, position, callback = undefined)`

Turns the stepper to a position, in steps from where it started (or from firmata_stepper_zero)

### firmata_stepper_stop

`firmata_stepper_stop(board, stepper)`

Stops the stepper (it slows down when it has an acceleration). The move's callback is called when it stands still

### firmata_stepper_zero

`firmata_stepper_zero(board, stepper)`

Makes where the stepper stands position 0

### firmata_stepper_enable

`firmata_stepper_enable(board, stepper, on)`

Powers the motor (it holds its position) or lets it turn freely. Needs FirmataStepperConfig.enable_pin

### firmata_stepper_get_position

`firmata_stepper_get_position(board, stepper, callback)`

Asks where the stepper is

- `board` (struct.FirmataBoard)
- `stepper` (real)
- `callback` (function) function(FirmataResult): value = the position

### firmata_stepper_group_config

`firmata_stepper_group_config(board, group, steppers)`

Makes a group of steppers that move together and arrive at the same time (no acceleration)

- `board` (struct.FirmataBoard)
- `group` (real) a number you choose, 0 to 4
- `steppers` (array<real>) 2 to 10 stepper numbers, already configured

### firmata_stepper_group_move_to

`firmata_stepper_group_move_to(board, group, positions, callback = undefined)`

Moves a group to positions, one per stepper in the group's order

- `board` (struct.FirmataBoard)
- `group` (real)
- `positions` (array<real>)
- `[callback]` (function) function(FirmataResult) when all of them are there

### firmata_stepper_group_stop

`firmata_stepper_group_stop(board, group)`

Stops a group at once. The move's callback gets Cancelled

### firmata_encoder_attach

`firmata_encoder_attach(board, encoder, pin_a, pin_b, callback = undefined)`

Attaches a rotary encoder

- `board` (struct.FirmataBoard)
- `encoder` (real) a number you choose, 0 to 4
- `pin_a` (real) interrupt pins work best (2 and 3 on an Uno)
- `pin_b` (real)
- `[callback]` (function) function(FirmataResult): value = the position, every time it changes

### firmata_encoder_get_position

`firmata_encoder_get_position(board, encoder, callback)`

Asks for an encoder's position once

- `board` (struct.FirmataBoard)
- `encoder` (real)
- `callback` (function) function(FirmataResult): value = the position

### firmata_encoder_zero

`firmata_encoder_zero(board, encoder)`

Makes the encoder's position 0

### firmata_encoder_detach

`firmata_encoder_detach(board, encoder)`

Detaches an encoder

### firmata_send_string

`firmata_send_string(board, text)`

Sends a string to the sketch (up to 31 bytes with the stock buffer). StandardFirmata ignores it; your own sketch gets it in the callback attached to STRING_DATA. Strings from the board arrive as Text events.

### firmata_send_sysex

`firmata_send_sysex(board, command, data = [])`

Sends a sysex message: for your own sketch's commands, or Firmata features GMFirmata has no function for

- `board` (struct.FirmataBoard)
- `command` (real) its id. 0x01 to 0x0F are free for your own
- `[data]` (array<real>) 7-bit bytes (0 to 127): pack bigger ones with firmata_encode_pairs / firmata_encode_packed

### firmata_on_sysex

`firmata_on_sysex(board, command, callback)`

Gets every sysex message with one id; they no longer reach the board's callback or GMFirmata's own code (the handshake's answers 0x79, 0x6C and 0x6A cannot be taken)

- `board` (struct.FirmataBoard)
- `command` (real)
- `callback` (function) function(FirmataEvent): command, data. undefined removes it

### firmata_encode_pairs

`firmata_encode_pairs(bytes)`

Bytes (0 to 255) -> Firmata's usual form: two 7-bit bytes each, the low 7 bits first

- `bytes` (array<real>)

Returns `array<real>`

### firmata_decode_pairs

`firmata_decode_pairs(data, offset = 0)`

The reverse of firmata_encode_pairs, from offset to the end. Each value can be up to 14 bits

### firmata_encode_packed

`firmata_encode_packed(bytes)`

Bytes -> Firmata's dense form (OneWire): the bits in a row, cut into 7-bit bytes (7 bytes become 8)

### firmata_decode_packed

`firmata_decode_packed(data, offset = 0)`

The reverse of firmata_encode_packed, from offset to the end

## GMFirmata_serial

Serial and TCP boards. Needs the GMAsio extension.

### firmata_serial_open

`firmata_serial_open(port, callback = undefined, baud = FIRMATA_DEFAULT_BAUD, options = undefined)`

Opens the board on a serial port. Most Arduinos restart when their port opens, so Ready takes about 2 seconds.

- `port` (string) a name from asio_serial_list: "COM3", "/dev/cu.usbmodem14101", "web:1"
- `[callback]` (function) function(FirmataEvent)
- `[baud]` (real) the sketch's Firmata.begin(...) speed
- `[options]` (struct.FirmataOptions)

Returns `struct.FirmataBoard`

### firmata_tcp_open

`firmata_tcp_open(host, tcp_port, callback = undefined, options = undefined)`

Opens a board on the network

- `host` (string) a name or an address
- `tcp_port` (real) the sketch's port (3030 in StandardFirmataWiFi)
- `[callback]` (function) function(FirmataEvent)
- `[options]` (struct.FirmataOptions)

Returns `struct.FirmataBoard`

### firmata_serial_find

`firmata_serial_find()`

The serial ports that look like an Arduino or a compatible board (by USB vendor), the official ones first. In a browser: the ports the player allowed; ask for one with asio_serial_request from a click.

Returns `array<string>` port names

### firmata_transport_serial

`firmata_transport_serial(port, baud = FIRMATA_DEFAULT_BAUD)`

The transport behind firmata_serial_open

### firmata_transport_tcp

`firmata_transport_tcp(host, tcp_port)`

The transport behind firmata_tcp_open

## GMFirmata_sim

An Arduino Uno that runs inside the game. Needs GMFirmata.

### struct FirmataSim

`new FirmataSim()`

A simulated board. Change name, boot_ms or silent before opening it.

### firmata_sim_create

`firmata_sim_create()`

Makes a simulated Uno: 20 pins, PWM on 3 5 6 9 10 11, A0 to A5 on pins 14 to 19, I2C on 18 and 19

Returns `struct.FirmataSim`

### firmata_transport_sim

`firmata_transport_sim(sim)`

A transport straight to a simulated board, inside the game: works on every platform

- `sim` (struct.FirmataSim)

### firmata_sim_set_digital

`firmata_sim_set_digital(sim, pin, level)`

Connects something to a digital pin: 0 (GND), 1 (5 V), or -1 = nothing (0, or 1 with the pull-up on)

### firmata_sim_set_analog

`firmata_sim_set_analog(sim, channel, value)`

Sets the voltage on an analog input

- `sim` (struct.FirmataSim)
- `channel` (real) 0 = A0
- `value` (real) 0 to 1023

### firmata_sim_get_output

`firmata_sim_get_output(sim, pin)`

What the board puts on a pin: 0 / 1 for an output, the PWM value, or a servo's angle (or microseconds)

### firmata_sim_get_mode

`firmata_sim_get_mode(sim, pin)`

The mode the board has the pin in

Returns `enum.FirmataPinMode`

### firmata_sim_add_i2c

`firmata_sim_add_i2c(sim, address)`

Puts an I2C device with 256 registers on the board and returns them: change the array to change what it answers

Returns `array<real>`

### firmata_sim_add_ds18b20

`firmata_sim_add_ds18b20(sim, pin, celsius)`

Puts a DS18B20 thermometer on a OneWire pin. Returns a struct: celsius (change it), rom (its address), alarm

### firmata_sim_get_stepper

`firmata_sim_get_stepper(sim, stepper)`

Where a simulated stepper is, or undefined when it was not configured

### firmata_sim_turn_encoder

`firmata_sim_turn_encoder(sim, encoder, steps)`

Turns a simulated encoder by some steps

### firmata_sim_send_string

`firmata_sim_send_string(sim, text)`

The board sends a string

### firmata_sim_restart

`firmata_sim_restart(sim)`

Presses the board's reset button

### firmata_sim_unplug

`firmata_sim_unplug(sim)`

Pulls the cable out (only for firmata_transport_sim)

## GMFirmata_sim_serial

Puts the simulated board at the far end of a serial port. Needs GMFirmata_sim and GMAsio.

### firmata_sim_serve_port

`firmata_sim_serve_port(sim, port, baud = FIRMATA_DEFAULT_BAUD)`

Puts a simulated board on a serial port: one end of a null-modem pair (com0com, two adapters wired together)

- `sim` (struct.FirmataSim)
- `port` (string)
- `[baud]` (real)

Returns `real` the port's GMAsio handle (> 0) or a negative AsioError

### firmata_sim_serve_virtual

`firmata_sim_serve_virtual(sim)`

Puts a simulated board on a new virtual serial port (macOS, Linux, browsers). Open the board on the port asio_get_info(handle).name

Returns `real` the port's GMAsio handle (> 0) or a negative AsioError

### firmata_sim_serve_stop

`firmata_sim_serve_stop(sim, handle)`

Takes the board off its port (a virtual port disappears, like a board that is unplugged)

## adapters/GMFirmata_usb_android

Android USB serial. Needs the UsbSerialForAndroid extension.

### firmata_usb_open

`firmata_usb_open(port, callback = undefined, baud = 57600, options = undefined)`

Opens the board on an Android USB serial port. Asks for Android's "allow access" first when it is needed.

- `port` (string) a name from usb_serial_list
- `[callback]` (function) function(FirmataEvent)
- `[baud]` (real) the sketch's Firmata.begin(...) speed; StandardFirmata's is 57600
- `[options]` (struct.FirmataOptions) the handshake's time limit also counts while the player reads the dialog

Returns `struct.FirmataBoard`

### firmata_transport_usb

`firmata_transport_usb(port, baud = 57600)`

The transport behind firmata_usb_open
