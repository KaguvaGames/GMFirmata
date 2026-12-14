// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum AsioError
{
    Ok = 0,
    InvalidHandle = -1,
    InvalidArgument = -2,
    NotFound = -3,
    AccessDenied = -4,
    OpenFailed = -5,
    NotConnected = -6,
    WrongType = -7,
    BufferTooSmall = -8,
    Unsupported = -9,
    IoFailed = -10,
    Busy = -11
}

enum AsioHandleType
{
    None = 0,
    Serial = 1,
    VirtualSerial = 2,
    TcpClient = 3,
    TcpListener = 4,
    Udp = 5,
    WsClient = 6,
    WsServer = 7
}

enum AsioEventType
{
    Connected = 0,
    Data = 1,
    Accepted = 2,
    Closed = 3,
    Error = 4,
    PortAdded = 5,
    PortRemoved = 6
}

enum AsioParity
{
    None = 0,
    Odd = 1,
    Even = 2
}

enum AsioStopBits
{
    One = 0,
    OnePointFive = 1,
    Two = 2
}

enum AsioFlowControl
{
    None = 0,
    Software = 1,
    Hardware = 2
}

enum AsioPortType
{
    Unknown = 0,
    Native = 1,
    Usb = 2,
    Bluetooth = 3,
    Virtual = 4
}

enum AsioPurge
{
    Input = 1,
    Output = 2,
    Both = 3
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.AsioEvent}
 */
function AsioEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3411708659;

    self.type = undefined;
    self.handle = undefined;
    self.peer = undefined;
    self.size = undefined;
    self.error = undefined;
    self.message = undefined;
    self.address = undefined;
    self.port = undefined;
    self.name = undefined;

}

/**
 * @returns {Struct.AsioSerialPortInfo}
 */
function AsioSerialPortInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 4251866846;

    self.name = undefined;
    self.description = undefined;
    self.type = undefined;
    self.vid = undefined;
    self.pid = undefined;
    self.serial_number = undefined;
    self.manufacturer = undefined;
    self.product = undefined;
    self.hardware_id = undefined;

}

/**
 * @returns {Struct.AsioSerialSettings}
 */
function AsioSerialSettings() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3277560560;

    self.baud_rate = undefined;
    self.data_bits = undefined;
    self.parity = undefined;
    self.stop_bits = undefined;
    self.flow_control = undefined;
    self.dtr = undefined;
    self.rts = undefined;

}

/**
 * @returns {Struct.AsioSerialSignals}
 */
function AsioSerialSignals() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1826327318;

    self.cts = undefined;
    self.dsr = undefined;
    self.ri = undefined;
    self.cd = undefined;

}

/**
 * @returns {Struct.AsioInfo}
 */
function AsioInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3478333217;

    self.type = undefined;
    self.name = undefined;
    self.open = undefined;
    self.remote_address = undefined;
    self.remote_port = undefined;
    self.local_port = undefined;
    self.available = undefined;
    self.bytes_received = undefined;
    self.bytes_sent = undefined;
    self.send_queue = undefined;
    self.connections = undefined;

}

/**
 * @returns {Struct.AsioSocketOptions}
 */
function AsioSocketOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 802710438;

    self.address = undefined;
    self.reuse_address = undefined;
    self.broadcast = undefined;
    self.no_delay = undefined;
    self.max_message_size = undefined;

}

/**
 * @returns {Struct.AsioEndpoint}
 */
function AsioEndpoint() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 913972304;

    self.address = undefined;
    self.port = undefined;

}

/**
 * @returns {Struct.AsioResolveResult}
 */
function AsioResolveResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3149264270;

    self.success = undefined;
    self.error = undefined;
    self.message = undefined;
    self.host = undefined;
    self.addresses = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __AsioEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.AsioEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __AsioEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: type, type: enum AsioEventType

        if (!is_numeric(self.type)) show_error($"{_where} :: self.type expected number", true);
        buffer_write(_buffer, buffer_s32, self.type);

        // field: handle, type: Int32
        if (!is_numeric(self.handle)) show_error($"{_where} :: self.handle expected number", true);
        buffer_write(_buffer, buffer_s32, self.handle);

        // field: peer, type: Int32
        if (!is_numeric(self.peer)) show_error($"{_where} :: self.peer expected number", true);
        buffer_write(_buffer, buffer_s32, self.peer);

        // field: size, type: Int32
        if (!is_numeric(self.size)) show_error($"{_where} :: self.size expected number", true);
        buffer_write(_buffer, buffer_s32, self.size);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: address, type: String
        if (!is_string(self.address)) show_error($"{_where} :: self.address expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.address));
        buffer_write(_buffer, buffer_string, self.address);

        // field: port, type: Int32
        if (!is_numeric(self.port)) show_error($"{_where} :: self.port expected number", true);
        buffer_write(_buffer, buffer_s32, self.port);

        // field: name, type: String
        if (!is_string(self.name)) show_error($"{_where} :: self.name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.name));
        buffer_write(_buffer, buffer_string, self.name);

    }
}

/**
 * @func __AsioEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.AsioEvent}
 * @ignore
 */
function __AsioEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new AsioEvent();
    with (_inst)
    {
        // field: type, type: enum AsioEventType
        self.type = buffer_read(_buffer, buffer_s32);

        // field: handle, type: Int32
        self.handle = buffer_read(_buffer, buffer_s32);

        // field: peer, type: Int32
        self.peer = buffer_read(_buffer, buffer_s32);

        // field: size, type: Int32
        self.size = buffer_read(_buffer, buffer_s32);

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: address, type: String
        buffer_read(_buffer, buffer_u32);
        self.address = buffer_read(_buffer, buffer_string);

        // field: port, type: Int32
        self.port = buffer_read(_buffer, buffer_s32);

        // field: name, type: String
        buffer_read(_buffer, buffer_u32);
        self.name = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __AsioSerialPortInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.AsioSerialPortInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __AsioSerialPortInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: name, type: String
        if (!is_string(self.name)) show_error($"{_where} :: self.name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.name));
        buffer_write(_buffer, buffer_string, self.name);

        // field: description, type: String
        if (!is_string(self.description)) show_error($"{_where} :: self.description expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.description));
        buffer_write(_buffer, buffer_string, self.description);

        // field: type, type: enum AsioPortType

        if (!is_numeric(self.type)) show_error($"{_where} :: self.type expected number", true);
        buffer_write(_buffer, buffer_s32, self.type);

        // field: vid, type: Int32
        if (!is_numeric(self.vid)) show_error($"{_where} :: self.vid expected number", true);
        buffer_write(_buffer, buffer_s32, self.vid);

        // field: pid, type: Int32
        if (!is_numeric(self.pid)) show_error($"{_where} :: self.pid expected number", true);
        buffer_write(_buffer, buffer_s32, self.pid);

        // field: serial_number, type: String
        if (!is_string(self.serial_number)) show_error($"{_where} :: self.serial_number expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.serial_number));
        buffer_write(_buffer, buffer_string, self.serial_number);

        // field: manufacturer, type: String
        if (!is_string(self.manufacturer)) show_error($"{_where} :: self.manufacturer expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.manufacturer));
        buffer_write(_buffer, buffer_string, self.manufacturer);

        // field: product, type: String
        if (!is_string(self.product)) show_error($"{_where} :: self.product expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.product));
        buffer_write(_buffer, buffer_string, self.product);

        // field: hardware_id, type: String
        if (!is_string(self.hardware_id)) show_error($"{_where} :: self.hardware_id expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.hardware_id));
        buffer_write(_buffer, buffer_string, self.hardware_id);

    }
}

/**
 * @func __AsioSerialPortInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.AsioSerialPortInfo}
 * @ignore
 */
function __AsioSerialPortInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new AsioSerialPortInfo();
    with (_inst)
    {
        // field: name, type: String
        buffer_read(_buffer, buffer_u32);
        self.name = buffer_read(_buffer, buffer_string);

        // field: description, type: String
        buffer_read(_buffer, buffer_u32);
        self.description = buffer_read(_buffer, buffer_string);

        // field: type, type: enum AsioPortType
        self.type = buffer_read(_buffer, buffer_s32);

        // field: vid, type: Int32
        self.vid = buffer_read(_buffer, buffer_s32);

        // field: pid, type: Int32
        self.pid = buffer_read(_buffer, buffer_s32);

        // field: serial_number, type: String
        buffer_read(_buffer, buffer_u32);
        self.serial_number = buffer_read(_buffer, buffer_string);

        // field: manufacturer, type: String
        buffer_read(_buffer, buffer_u32);
        self.manufacturer = buffer_read(_buffer, buffer_string);

        // field: product, type: String
        buffer_read(_buffer, buffer_u32);
        self.product = buffer_read(_buffer, buffer_string);

        // field: hardware_id, type: String
        buffer_read(_buffer, buffer_u32);
        self.hardware_id = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __AsioSerialSettings_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.AsioSerialSettings} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __AsioSerialSettings_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: baud_rate, type: optional<Int32>
        if (is_undefined(self.baud_rate))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.baud_rate)) show_error($"{_where} :: self.baud_rate expected number", true);
            buffer_write(_buffer, buffer_s32, self.baud_rate);
        }

        // field: data_bits, type: optional<Int32>
        if (is_undefined(self.data_bits))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.data_bits)) show_error($"{_where} :: self.data_bits expected number", true);
            buffer_write(_buffer, buffer_s32, self.data_bits);
        }

        // field: parity, type: optional<enum AsioParity>
        if (is_undefined(self.parity))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);

            if (!is_numeric(self.parity)) show_error($"{_where} :: self.parity expected number", true);
            buffer_write(_buffer, buffer_s32, self.parity);
        }

        // field: stop_bits, type: optional<enum AsioStopBits>
        if (is_undefined(self.stop_bits))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);

            if (!is_numeric(self.stop_bits)) show_error($"{_where} :: self.stop_bits expected number", true);
            buffer_write(_buffer, buffer_s32, self.stop_bits);
        }

        // field: flow_control, type: optional<enum AsioFlowControl>
        if (is_undefined(self.flow_control))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);

            if (!is_numeric(self.flow_control)) show_error($"{_where} :: self.flow_control expected number", true);
            buffer_write(_buffer, buffer_s32, self.flow_control);
        }

        // field: dtr, type: optional<Bool>
        if (is_undefined(self.dtr))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.dtr)) show_error($"{_where} :: self.dtr expected bool", true);
            buffer_write(_buffer, buffer_bool, self.dtr);
        }

        // field: rts, type: optional<Bool>
        if (is_undefined(self.rts))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.rts)) show_error($"{_where} :: self.rts expected bool", true);
            buffer_write(_buffer, buffer_bool, self.rts);
        }

    }
}

/**
 * @func __AsioSerialSettings_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.AsioSerialSettings}
 * @ignore
 */
function __AsioSerialSettings_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new AsioSerialSettings();
    with (_inst)
    {
        // field: baud_rate, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.baud_rate = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.baud_rate = undefined;
        }

        // field: data_bits, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.data_bits = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.data_bits = undefined;
        }

        // field: parity, type: optional<enum AsioParity>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.parity = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.parity = undefined;
        }

        // field: stop_bits, type: optional<enum AsioStopBits>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.stop_bits = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.stop_bits = undefined;
        }

        // field: flow_control, type: optional<enum AsioFlowControl>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.flow_control = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.flow_control = undefined;
        }

        // field: dtr, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.dtr = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.dtr = undefined;
        }

        // field: rts, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.rts = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.rts = undefined;
        }

    }

    return _inst;
}

/**
 * @func __AsioSerialSignals_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.AsioSerialSignals} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __AsioSerialSignals_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: cts, type: Bool
        if (!is_bool(self.cts)) show_error($"{_where} :: self.cts expected bool", true);
        buffer_write(_buffer, buffer_bool, self.cts);

        // field: dsr, type: Bool
        if (!is_bool(self.dsr)) show_error($"{_where} :: self.dsr expected bool", true);
        buffer_write(_buffer, buffer_bool, self.dsr);

        // field: ri, type: Bool
        if (!is_bool(self.ri)) show_error($"{_where} :: self.ri expected bool", true);
        buffer_write(_buffer, buffer_bool, self.ri);

        // field: cd, type: Bool
        if (!is_bool(self.cd)) show_error($"{_where} :: self.cd expected bool", true);
        buffer_write(_buffer, buffer_bool, self.cd);

    }
}

/**
 * @func __AsioSerialSignals_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.AsioSerialSignals}
 * @ignore
 */
function __AsioSerialSignals_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new AsioSerialSignals();
    with (_inst)
    {
        // field: cts, type: Bool
        self.cts = bool(buffer_read(_buffer, buffer_bool));

        // field: dsr, type: Bool
        self.dsr = bool(buffer_read(_buffer, buffer_bool));

        // field: ri, type: Bool
        self.ri = bool(buffer_read(_buffer, buffer_bool));

        // field: cd, type: Bool
        self.cd = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

/**
 * @func __AsioInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.AsioInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __AsioInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: type, type: enum AsioHandleType

        if (!is_numeric(self.type)) show_error($"{_where} :: self.type expected number", true);
        buffer_write(_buffer, buffer_s32, self.type);

        // field: name, type: String
        if (!is_string(self.name)) show_error($"{_where} :: self.name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.name));
        buffer_write(_buffer, buffer_string, self.name);

        // field: open, type: Bool
        if (!is_bool(self.open)) show_error($"{_where} :: self.open expected bool", true);
        buffer_write(_buffer, buffer_bool, self.open);

        // field: remote_address, type: String
        if (!is_string(self.remote_address)) show_error($"{_where} :: self.remote_address expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.remote_address));
        buffer_write(_buffer, buffer_string, self.remote_address);

        // field: remote_port, type: Int32
        if (!is_numeric(self.remote_port)) show_error($"{_where} :: self.remote_port expected number", true);
        buffer_write(_buffer, buffer_s32, self.remote_port);

        // field: local_port, type: Int32
        if (!is_numeric(self.local_port)) show_error($"{_where} :: self.local_port expected number", true);
        buffer_write(_buffer, buffer_s32, self.local_port);

        // field: available, type: Int32
        if (!is_numeric(self.available)) show_error($"{_where} :: self.available expected number", true);
        buffer_write(_buffer, buffer_s32, self.available);

        // field: bytes_received, type: Float64
        if (!is_numeric(self.bytes_received)) show_error($"{_where} :: self.bytes_received expected number", true);
        buffer_write(_buffer, buffer_f64, self.bytes_received);

        // field: bytes_sent, type: Float64
        if (!is_numeric(self.bytes_sent)) show_error($"{_where} :: self.bytes_sent expected number", true);
        buffer_write(_buffer, buffer_f64, self.bytes_sent);

        // field: send_queue, type: Float64
        if (!is_numeric(self.send_queue)) show_error($"{_where} :: self.send_queue expected number", true);
        buffer_write(_buffer, buffer_f64, self.send_queue);

        // field: connections, type: Int32
        if (!is_numeric(self.connections)) show_error($"{_where} :: self.connections expected number", true);
        buffer_write(_buffer, buffer_s32, self.connections);

    }
}

/**
 * @func __AsioInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.AsioInfo}
 * @ignore
 */
function __AsioInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new AsioInfo();
    with (_inst)
    {
        // field: type, type: enum AsioHandleType
        self.type = buffer_read(_buffer, buffer_s32);

        // field: name, type: String
        buffer_read(_buffer, buffer_u32);
        self.name = buffer_read(_buffer, buffer_string);

        // field: open, type: Bool
        self.open = bool(buffer_read(_buffer, buffer_bool));

        // field: remote_address, type: String
        buffer_read(_buffer, buffer_u32);
        self.remote_address = buffer_read(_buffer, buffer_string);

        // field: remote_port, type: Int32
        self.remote_port = buffer_read(_buffer, buffer_s32);

        // field: local_port, type: Int32
        self.local_port = buffer_read(_buffer, buffer_s32);

        // field: available, type: Int32
        self.available = buffer_read(_buffer, buffer_s32);

        // field: bytes_received, type: Float64
        self.bytes_received = buffer_read(_buffer, buffer_f64);

        // field: bytes_sent, type: Float64
        self.bytes_sent = buffer_read(_buffer, buffer_f64);

        // field: send_queue, type: Float64
        self.send_queue = buffer_read(_buffer, buffer_f64);

        // field: connections, type: Int32
        self.connections = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __AsioSocketOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.AsioSocketOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __AsioSocketOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: address, type: optional<String>
        if (is_undefined(self.address))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.address)) show_error($"{_where} :: self.address expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.address));
            buffer_write(_buffer, buffer_string, self.address);
        }

        // field: reuse_address, type: optional<Bool>
        if (is_undefined(self.reuse_address))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.reuse_address)) show_error($"{_where} :: self.reuse_address expected bool", true);
            buffer_write(_buffer, buffer_bool, self.reuse_address);
        }

        // field: broadcast, type: optional<Bool>
        if (is_undefined(self.broadcast))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.broadcast)) show_error($"{_where} :: self.broadcast expected bool", true);
            buffer_write(_buffer, buffer_bool, self.broadcast);
        }

        // field: no_delay, type: optional<Bool>
        if (is_undefined(self.no_delay))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.no_delay)) show_error($"{_where} :: self.no_delay expected bool", true);
            buffer_write(_buffer, buffer_bool, self.no_delay);
        }

        // field: max_message_size, type: optional<Int32>
        if (is_undefined(self.max_message_size))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_message_size)) show_error($"{_where} :: self.max_message_size expected number", true);
            buffer_write(_buffer, buffer_s32, self.max_message_size);
        }

    }
}

/**
 * @func __AsioSocketOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.AsioSocketOptions}
 * @ignore
 */
function __AsioSocketOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new AsioSocketOptions();
    with (_inst)
    {
        // field: address, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.address = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.address = undefined;
        }

        // field: reuse_address, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.reuse_address = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.reuse_address = undefined;
        }

        // field: broadcast, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.broadcast = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.broadcast = undefined;
        }

        // field: no_delay, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.no_delay = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.no_delay = undefined;
        }

        // field: max_message_size, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_message_size = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.max_message_size = undefined;
        }

    }

    return _inst;
}

/**
 * @func __AsioEndpoint_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.AsioEndpoint} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __AsioEndpoint_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: address, type: String
        if (!is_string(self.address)) show_error($"{_where} :: self.address expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.address));
        buffer_write(_buffer, buffer_string, self.address);

        // field: port, type: Int32
        if (!is_numeric(self.port)) show_error($"{_where} :: self.port expected number", true);
        buffer_write(_buffer, buffer_s32, self.port);

    }
}

/**
 * @func __AsioEndpoint_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.AsioEndpoint}
 * @ignore
 */
function __AsioEndpoint_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new AsioEndpoint();
    with (_inst)
    {
        // field: address, type: String
        buffer_read(_buffer, buffer_u32);
        self.address = buffer_read(_buffer, buffer_string);

        // field: port, type: Int32
        self.port = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __AsioResolveResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.AsioResolveResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __AsioResolveResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: success, type: Bool
        if (!is_bool(self.success)) show_error($"{_where} :: self.success expected bool", true);
        buffer_write(_buffer, buffer_bool, self.success);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: host, type: String
        if (!is_string(self.host)) show_error($"{_where} :: self.host expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.host));
        buffer_write(_buffer, buffer_string, self.host);

        // field: addresses, type: String[]
        if (!is_array(self.addresses)) show_error($"{_where} :: self.addresses expected array", true);
        var __length__ = array_length(self.addresses);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_string(self.addresses[_i])) show_error($"{_where} :: self.addresses[_i] expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.addresses[_i]));
            buffer_write(_buffer, buffer_string, self.addresses[_i]);
        }

    }
}

/**
 * @func __AsioResolveResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.AsioResolveResult}
 * @ignore
 */
function __AsioResolveResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new AsioResolveResult();
    with (_inst)
    {
        // field: success, type: Bool
        self.success = bool(buffer_read(_buffer, buffer_bool));

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: host, type: String
        buffer_read(_buffer, buffer_u32);
        self.host = buffer_read(_buffer, buffer_string);

        // field: addresses, type: String[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.addresses = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            buffer_read(_buffer, buffer_u32);
            self.addresses[_i] = buffer_read(_buffer, buffer_string);
        }

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function asio_get_version (no wrapper is required)


// Skipping function asio_last_error (no wrapper is required)


// Skipping function asio_shutdown (no wrapper is required)


// Skipping function asio_is_valid (no wrapper is required)


// Skipping function asio_get_type (no wrapper is required)


/**
 * @param {Real} _handle
 * @returns {Struct.AsioInfo}
 */
function asio_get_info(_handle)
{
    var __available__ = __GMAsio_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __asio_get_info(_handle, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __AsioInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function asio_close (no wrapper is required)


// Skipping function asio_available (no wrapper is required)


/**
 * @param {Real} _handle
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function asio_read(_handle, _buffer, _offset, _size)
{
    var __available__ = __GMAsio_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _handle, type: Int32
    if (!is_numeric(_handle)) show_error($"{_GMFUNCTION_} :: _handle expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _handle);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMAsio_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __asio_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function asio_read_string (no wrapper is required)


// Skipping function asio_has_line (no wrapper is required)


// Skipping function asio_read_line (no wrapper is required)


// Skipping function asio_next_message_size (no wrapper is required)


/**
 * @param {Real} _handle
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function asio_write(_handle, _buffer, _offset, _size)
{
    var __available__ = __GMAsio_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _handle, type: Int32
    if (!is_numeric(_handle)) show_error($"{_GMFUNCTION_} :: _handle expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _handle);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMAsio_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __asio_write(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function asio_write_string (no wrapper is required)


// Skipping function asio_broadcast_string (no wrapper is required)


/**
 * @param {Real} _listener
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function asio_broadcast(_listener, _buffer, _offset, _size)
{
    var __available__ = __GMAsio_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _listener, type: Int32
    if (!is_numeric(_listener)) show_error($"{_GMFUNCTION_} :: _listener expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _listener);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMAsio_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __asio_broadcast(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @returns {Array[Struct.AsioSerialPortInfo]}
 */
function asio_serial_list()
{
    var __available__ = __GMAsio_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __asio_serial_list(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    var __length__ = buffer_read(__ret_buffer__, buffer_u32);
    __result__ = array_create(__length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        __result__[_i] = __AsioSerialPortInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    return __result__;
}

/**
 * @param {Real} _usb_vid
 * @param {Real} _usb_pid
 * @param {Function} _callback
 * @returns {Real}
 */
function asio_serial_request(_usb_vid, _usb_pid, _callback)
{
    var __available__ = __GMAsio_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAsio_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _usb_vid, type: Int32
    if (!is_numeric(_usb_vid)) show_error($"{_GMFUNCTION_} :: _usb_vid expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _usb_vid);

    // param: _usb_pid, type: Int32
    if (!is_numeric(_usb_pid)) show_error($"{_GMFUNCTION_} :: _usb_pid expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _usb_pid);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __asio_serial_request(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Function} _callback
 * @returns {Real}
 */
function asio_serial_watch(_callback)
{
    var __available__ = __GMAsio_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAsio_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __asio_serial_watch(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function asio_serial_unwatch (no wrapper is required)


/**
 * @param {String} _port
 * @param {Struct.AsioSerialSettings} _settings
 * @param {Function} _callback
 * @returns {Real}
 */
function asio_serial_open(_port, _settings, _callback)
{
    var __available__ = __GMAsio_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAsio_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _port, type: String
    if (!is_string(_port)) show_error($"{_GMFUNCTION_} :: _port expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_port));
    buffer_write(__args_buffer__, buffer_string, _port);

    // param: _settings, type: optional<struct AsioSerialSettings>
    if (is_undefined(_settings))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_settings.__uid != 3277560560) show_error($"{_GMFUNCTION_} :: _settings expected AsioSerialSettings", true);
        __AsioSerialSettings_encode(_settings, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __asio_serial_open(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _handle
 * @param {Struct.AsioSerialSettings} _settings
 * @returns {Real}
 */
function asio_serial_configure(_handle, _settings)
{
    var __available__ = __GMAsio_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _handle, type: Int32
    if (!is_numeric(_handle)) show_error($"{_GMFUNCTION_} :: _handle expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _handle);

    // param: _settings, type: struct AsioSerialSettings
    if (_settings.__uid != 3277560560) show_error($"{_GMFUNCTION_} :: _settings expected AsioSerialSettings", true);
    __AsioSerialSettings_encode(_settings, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    var __return_value__ = __asio_serial_configure(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function asio_serial_set_dtr (no wrapper is required)


// Skipping function asio_serial_set_rts (no wrapper is required)


// Skipping function asio_serial_send_break (no wrapper is required)


/**
 * @param {Real} _handle
 * @returns {Struct.AsioSerialSignals}
 */
function asio_serial_get_signals(_handle)
{
    var __available__ = __GMAsio_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __asio_serial_get_signals(_handle, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __AsioSerialSignals_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Real} _handle
 * @param {Enum.AsioPurge} _which
 * @returns {Real}
 */
function asio_serial_purge(_handle, _which)
{
    var __available__ = __GMAsio_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _handle, type: Int32
    if (!is_numeric(_handle)) show_error($"{_GMFUNCTION_} :: _handle expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _handle);

    // param: _which, type: enum AsioPurge

    if (!is_numeric(_which)) show_error($"{_GMFUNCTION_} :: _which expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _which);

    var __return_value__ = __asio_serial_purge(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Function} _callback
 * @returns {Real}
 */
function asio_serial_create_virtual(_callback)
{
    var __available__ = __GMAsio_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAsio_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __asio_serial_create_virtual(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _host
 * @param {Real} _port
 * @param {Function} _callback
 * @returns {Real}
 */
function asio_tcp_connect(_host, _port, _callback)
{
    var __available__ = __GMAsio_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAsio_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _host, type: String
    if (!is_string(_host)) show_error($"{_GMFUNCTION_} :: _host expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_host));
    buffer_write(__args_buffer__, buffer_string, _host);

    // param: _port, type: Int32
    if (!is_numeric(_port)) show_error($"{_GMFUNCTION_} :: _port expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _port);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __asio_tcp_connect(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _port
 * @param {Struct.AsioSocketOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function asio_tcp_listen(_port, _options, _callback)
{
    var __available__ = __GMAsio_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAsio_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _port, type: Int32
    if (!is_numeric(_port)) show_error($"{_GMFUNCTION_} :: _port expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _port);

    // param: _options, type: optional<struct AsioSocketOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 802710438) show_error($"{_GMFUNCTION_} :: _options expected AsioSocketOptions", true);
        __AsioSocketOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __asio_tcp_listen(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function asio_tcp_set_no_delay (no wrapper is required)


/**
 * @param {Real} _port
 * @param {Struct.AsioSocketOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function asio_udp_open(_port, _options, _callback)
{
    var __available__ = __GMAsio_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAsio_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _port, type: Int32
    if (!is_numeric(_port)) show_error($"{_GMFUNCTION_} :: _port expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _port);

    // param: _options, type: optional<struct AsioSocketOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 802710438) show_error($"{_GMFUNCTION_} :: _options expected AsioSocketOptions", true);
        __AsioSocketOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __asio_udp_open(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _handle
 * @param {String} _host
 * @param {Real} _port
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function asio_udp_send(_handle, _host, _port, _buffer, _offset, _size)
{
    var __available__ = __GMAsio_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _handle, type: Int32
    if (!is_numeric(_handle)) show_error($"{_GMFUNCTION_} :: _handle expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _handle);

    // param: _host, type: String
    if (!is_string(_host)) show_error($"{_GMFUNCTION_} :: _host expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_host));
    buffer_write(__args_buffer__, buffer_string, _host);

    // param: _port, type: Int32
    if (!is_numeric(_port)) show_error($"{_GMFUNCTION_} :: _port expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _port);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMAsio_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __asio_udp_send(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function asio_udp_send_string (no wrapper is required)


/**
 * @param {Real} _handle
 * @returns {Struct.AsioEndpoint}
 */
function asio_udp_last_sender(_handle)
{
    var __available__ = __GMAsio_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __asio_udp_last_sender(_handle, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __AsioEndpoint_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function asio_udp_join_group (no wrapper is required)


// Skipping function asio_udp_leave_group (no wrapper is required)


// Skipping function asio_udp_set_multicast_loopback (no wrapper is required)


// Skipping function asio_udp_set_multicast_ttl (no wrapper is required)


/**
 * @param {String} _host
 * @param {Function} _callback
 * @returns {Real}
 */
function asio_resolve(_host, _callback)
{
    var __available__ = __GMAsio_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAsio_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _host, type: String
    if (!is_string(_host)) show_error($"{_GMFUNCTION_} :: _host expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_host));
    buffer_write(__args_buffer__, buffer_string, _host);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __asio_resolve(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _url
 * @param {Function} _callback
 * @returns {Real}
 */
function asio_ws_connect(_url, _callback)
{
    var __available__ = __GMAsio_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAsio_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _url, type: String
    if (!is_string(_url)) show_error($"{_GMFUNCTION_} :: _url expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_url));
    buffer_write(__args_buffer__, buffer_string, _url);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __asio_ws_connect(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _port
 * @param {Struct.AsioSocketOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function asio_ws_listen(_port, _options, _callback)
{
    var __available__ = __GMAsio_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAsio_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _port, type: Int32
    if (!is_numeric(_port)) show_error($"{_GMFUNCTION_} :: _port expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _port);

    // param: _options, type: optional<struct AsioSocketOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 802710438) show_error($"{_GMFUNCTION_} :: _options expected AsioSocketOptions", true);
        __AsioSocketOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __asio_ws_listen(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function asio_ws_last_was_text (no wrapper is required)


/// @ignore
function __GMAsio_get_decoders()
{
    static __decoders__ = [
        __AsioEvent_decode,
        __AsioSerialPortInfo_decode,
        __AsioSerialSettings_decode,
        __AsioSerialSignals_decode,
        __AsioInfo_decode,
        __AsioSocketOptions_decode,
        __AsioEndpoint_decode,
        __AsioResolveResult_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMAsio_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(__GMAsio_invocation_handler, __GMAsio_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMAsio_is_available()
{
    static __available__ = extension_exists("GMAsio");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export AsioError, AsioHandleType, AsioEventType, AsioParity, AsioStopBits, AsioFlowControl, AsioPortType, AsioPurge, AsioEvent, AsioSerialPortInfo, AsioSerialSettings, AsioSerialSignals, AsioInfo, AsioSocketOptions, AsioEndpoint, AsioResolveResult, asio_get_info, asio_read, asio_write, asio_broadcast, asio_serial_list, asio_serial_request, asio_serial_watch, asio_serial_open, asio_serial_configure, asio_serial_get_signals, asio_serial_purge, asio_serial_create_virtual, asio_tcp_connect, asio_tcp_listen, asio_udp_open, asio_udp_send, asio_udp_last_sender, asio_resolve, asio_ws_connect, asio_ws_listen
