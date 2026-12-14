// GMFirmata demo: the connection the rooms share, and a small immediate-mode UI (Draw GUI only).

#macro FD_COL_PANEL   make_colour_rgb(36, 40, 50)
#macro FD_COL_BTN     make_colour_rgb(52, 58, 72)
#macro FD_COL_BTN_HOT make_colour_rgb(70, 80, 100)
#macro FD_COL_ACCENT  make_colour_rgb(0, 190, 180)
#macro FD_COL_TEXT    make_colour_rgb(230, 232, 238)
#macro FD_COL_DIM     make_colour_rgb(140, 146, 160)
#macro FD_COL_ERR     make_colour_rgb(255, 110, 100)

// ---------------------------------------------------------------------------------------------------------------------
// The board
// ---------------------------------------------------------------------------------------------------------------------

function fd_begin()
{
    global.fd = {
        board: undefined,
        sim: undefined,     // the simulated board, when that is what we are connected to
        session: 0,         // goes up when a board is ready or has restarted: each room then sets its pins up again
        status: "Not connected",
        status_col: FD_COL_DIM,
        baud: FIRMATA_DEFAULT_BAUD
    };
}

/// The board's events
function fd_on_event(_ev)
{
    var _f = global.fd;
    if (_ev.board != _f.board) return; // one we closed
    switch (_ev.type)
    {
        case FirmataEventType.Ready:
            var _i = firmata_get_info(_ev.board);
            fd_status("Connected: " + _i.firmware + " " + _i.firmware_version + " on " + _i.transport, FD_COL_ACCENT);
            _f.session++;
            break;
        case FirmataEventType.Restarted: fd_status("The board restarted", FD_COL_ACCENT); _f.session++; break;
        case FirmataEventType.Closed:    fd_status("Disconnected: " + _ev.message, FD_COL_ERR); break;
        case FirmataEventType.Error:     fd_status(_ev.message, FD_COL_ERR); break;
        case FirmataEventType.Text:      fd_status("The board says: " + _ev.text, FD_COL_TEXT); break;
    }
}

function fd_status(_text, _col)
{
    global.fd.status = _text;
    global.fd.status_col = _col;
    show_debug_message("[GMFirmata demo] " + _text);
}

function fd_connect_port(_port)
{
    fd_disconnect();
    fd_status("Opening " + _port + " ...", FD_COL_TEXT);
    global.fd.board = firmata_serial_open(_port, fd_on_event, global.fd.baud);
}

function fd_connect_sim()
{
    fd_disconnect();
    global.fd.sim = firmata_sim_create();
    global.fd.board = firmata_open(firmata_transport_sim(global.fd.sim), fd_on_event);
}

function fd_disconnect()
{
    if (firmata_is_ready(global.fd.board)) firmata_reset(global.fd.board); // LEDs off, servos released
    if (!is_undefined(global.fd.board)) firmata_close(global.fd.board);
    global.fd.board = undefined;
    global.fd.sim = undefined;
    fd_status("Not connected", FD_COL_DIM);
}

/// For the rooms: true once per connection, when it is time to set the pins up
function fd_needs_setup(_session)
{
    return firmata_is_ready(global.fd.board) && _session != global.fd.session;
}

/// Serial ports with a readable label, the Arduinos first
function fd_list_ports()
{
    var _likely = firmata_serial_find(), _all = asio_serial_list(), _out = [];
    if (!is_array(_all)) return _out;
    for (var _pass = 0; _pass < 2; _pass++)
        for (var _i = 0; _i < array_length(_all); _i++)
        {
            var _is = array_get_index(_likely, _all[_i].name) >= 0;
            if (_is != (_pass == 0)) continue;
            array_push(_out, { name: _all[_i].name, label: _all[_i].name + "   " + _all[_i].description, likely: _is });
        }
    return _out;
}

// ---------------------------------------------------------------------------------------------------------------------
// UI
// ---------------------------------------------------------------------------------------------------------------------

function fd_text(_x, _y, _text, _col = FD_COL_TEXT, _halign = fa_left, _scale = 1)
{
    draw_set_halign(_halign);
    draw_set_valign(fa_top);
    draw_set_colour(_col);
    draw_text_transformed(_x, _y, _text, _scale, _scale, 0);
    draw_set_halign(fa_left);
}

function fd_panel(_x, _y, _w, _h, _title = "")
{
    draw_set_colour(FD_COL_PANEL);
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 12, 12, false);
    if (_title != "") fd_text(_x + 16, _y + 12, _title, FD_COL_ACCENT);
}

/// A button; true on the frame it is clicked. `_on` draws it highlighted
function fd_button(_x, _y, _w, _h, _label, _on = false, _align = fa_center)
{
    var _hot = point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _x, _y, _x + _w, _y + _h);
    draw_set_colour(_on ? FD_COL_ACCENT : (_hot ? FD_COL_BTN_HOT : FD_COL_BTN));
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 8, 8, false);
    fd_text(_align == fa_center ? _x + _w / 2 : _x + 12, _y + (_h - string_height("A")) / 2, _label, _on ? c_black : FD_COL_TEXT, _align);
    return _hot && mouse_check_button_pressed(mb_left);
}

/// A slider from 0 to 1; returns the new value. `_key` tells the sliders of a room apart
function fd_slider(_key, _x, _y, _w, _value, _label)
{
    static _held = "";
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
    fd_text(_x, _y, _label);
    var _bar = _y + 42;
    if (mouse_check_button_pressed(mb_left) && point_in_rectangle(_mx, _my, _x - 16, _bar - 20, _x + _w + 16, _bar + 20)) _held = _key;
    if (!mouse_check_button(mb_left)) _held = "";
    if (_held == _key) _value = clamp((_mx - _x) / _w, 0, 1);
    draw_set_colour(FD_COL_BTN);
    draw_roundrect_ext(_x, _bar - 4, _x + _w, _bar + 4, 8, 8, false);
    draw_set_colour(FD_COL_ACCENT);
    draw_roundrect_ext(_x, _bar - 4, _x + _w * _value, _bar + 4, 8, 8, false);
    draw_circle(_x + _w * _value, _bar, 14, false);
    return _value;
}

/// The wiring and the code of a demo
function fd_notes(_x, _y, _wiring, _code)
{
    fd_panel(_x, _y, 560, 190, "Wiring");
    fd_text(_x + 16, _y + 44, _wiring);
    fd_panel(_x + 600, _y, 560, 190, "The code that matters");
    fd_text(_x + 616, _y + 44, _code, FD_COL_DIM);
}

function fd_hex2(_n)
{
    static _d = "0123456789abcdef";
    return string_char_at(_d, (_n div 16) + 1) + string_char_at(_d, (_n mod 16) + 1);
}
