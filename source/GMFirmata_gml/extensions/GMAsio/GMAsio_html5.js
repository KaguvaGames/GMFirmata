// GMAsio for HTML5.
//
// The generated GML wrappers (GMAsio_API) call the same functions on every target: on desktop the C++ library (the
// GMAsio.ext file), in a browser this file (GMAsio_html5.js, the extension's HTML5-only file with the same function
// list). It reads extgen's wire format (little-endian; a string is u32 length + UTF-8 bytes + NUL; an optional is a
// presence byte; a struct is its fields in order) from the ArrayBuffer that buffer_get_address returns on HTML5.
//
// Three HTML5 runner details are handled here (the same way GMFileManager's HTML5 file does):
//   - Callbacks: ExtensionCore keys each callable by int64(ptr(callable)), and the HTML5 runner gives every method
//     the same value. So this file notes the callable when ExtensionCore calls ptr() on it (right before the wrapped
//     call) and later calls it itself, with the struct decoded by the generated GML decoder, inside the game's frame.
//   - ExtensionCore keeps __GMAsio_invocation_handler as a value, which the HTML5 compiler turns into a variable read
//     on an instance; the runner hook below makes that read find the handler.
//   - The runner reads a buffer_string only up to a buffer's used size, which bytes written from here do not move:
//     the return buffer is marked used after every struct return.
//
// What works here:
//   Serial: Web Serial (Chrome / Edge / Opera, desktop): asio_serial_request (browser chooser, needs a recent click),
//           list of granted ports, open / configure / read / write / DTR / RTS / CTS-DSR-CD-RI / break / purge,
//           connect / disconnect (hot-plug) events. Virtual ports: an in-page loopback pair ("virtual:N").
//   WebSocket client: the browser's WebSocket (ws:// and wss://).
//   Not available in a browser: TCP, UDP, DNS, WebSocket server: Unsupported (sync error + one Error callback).
//
// To read text from your own buffer after asio_read on HTML5, call buffer_set_used_size on it first (as on desktop).

var GMAsioWeb = (function ()
{
    "use strict";

    var VERSION = "GMAsio 1.1.0 (HTML5, Web Serial)";

    var Err = { Ok: 0, InvalidHandle: -1, InvalidArgument: -2, NotFound: -3, AccessDenied: -4, OpenFailed: -5,
                NotConnected: -6, WrongType: -7, BufferTooSmall: -8, Unsupported: -9, IoFailed: -10, Busy: -11 };
    var Kind = { None: 0, Serial: 1, VirtualSerial: 2, TcpClient: 3, TcpListener: 4, Udp: 5, WsClient: 6, WsServer: 7 };
    var Ev = { Connected: 0, Data: 1, Accepted: 2, Closed: 3, Error: 4, PortAdded: 5, PortRemoved: 6 };
    var PortType = { Unknown: 0, Native: 1, Usb: 2, Bluetooth: 3, Virtual: 4 };
    // Struct decoder ids (the order of __GMAsio_get_decoders)
    var DEC_EVENT = 0, DEC_RESOLVE = 7;
    var T_ARRAY = 254, T_TYPED_STRUCT = 249;

    var enc = new TextEncoder();
    var dec = new TextDecoder("utf-8");

    var lastError = "";
    function fail(code, what) { lastError = what; return code; }

    // -----------------------------------------------------------------------------------------------------------------
    // Wire
    // -----------------------------------------------------------------------------------------------------------------

    function asArrayBuffer(addr)
    {
        if (addr instanceof ArrayBuffer) return addr;
        if (addr && ArrayBuffer.isView(addr)) return addr.buffer;
        if (addr && addr.buffer instanceof ArrayBuffer) return addr.buffer;
        throw new Error("GMAsio: buffer_get_address gave " + Object.prototype.toString.call(addr));
    }

    function Reader(addr, len)
    {
        var ab = asArrayBuffer(addr);
        this.v = new DataView(ab, 0, Math.min(len, ab.byteLength));
        this.u8 = new Uint8Array(ab);
        this.p = 0;
    }
    Reader.prototype.byte = function () { return this.v.getUint8(this.p++); };
    Reader.prototype.bool = function () { return this.v.getUint8(this.p++) !== 0; };
    Reader.prototype.s32 = function () { var x = this.v.getInt32(this.p, true); this.p += 4; return x; };
    Reader.prototype.u32 = function () { var x = this.v.getUint32(this.p, true); this.p += 4; return x; };
    // A u64 callback handle is kept as its two halves and written back unchanged
    Reader.prototype.u64 = function () { var lo = this.u32(), hi = this.u32(); return { lo: lo, hi: hi }; };
    Reader.prototype.str = function ()
    {
        var n = this.u32();
        var s = dec.decode(this.u8.subarray(this.p, this.p + n));
        this.p += n + 1; // + NUL
        return s;
    };

    function Writer() { this.b = new Uint8Array(64); this.n = 0; }
    Writer.prototype.room = function (k)
    {
        if (this.n + k <= this.b.length) return;
        var nb = new Uint8Array(Math.max(this.b.length * 2, this.n + k));
        nb.set(this.b.subarray(0, this.n));
        this.b = nb;
    };
    Writer.prototype.byte = function (x) { this.room(1); this.b[this.n++] = x & 255; };
    Writer.prototype.bool = function (x) { this.byte(x ? 1 : 0); };
    Writer.prototype.u16 = function (x) { this.room(2); new DataView(this.b.buffer).setUint16(this.n, x, true); this.n += 2; };
    Writer.prototype.s32 = function (x) { this.room(4); new DataView(this.b.buffer).setInt32(this.n, x | 0, true); this.n += 4; };
    Writer.prototype.u32 = function (x) { this.room(4); new DataView(this.b.buffer).setUint32(this.n, x >>> 0, true); this.n += 4; };
    Writer.prototype.f64 = function (x) { this.room(8); new DataView(this.b.buffer).setFloat64(this.n, +x, true); this.n += 8; };
    Writer.prototype.u64 = function (h) { this.u32(h.lo); this.u32(h.hi); };
    Writer.prototype.str = function (s)
    {
        var u = enc.encode(s == null ? "" : String(s));
        this.u32(u.length);
        this.room(u.length + 1);
        this.b.set(u, this.n);
        this.n += u.length;
        this.b[this.n++] = 0;
    };
    Writer.prototype.bytes = function () { return this.b.subarray(0, this.n); };
    // Copies into a GML buffer's ArrayBuffer; false when it does not fit
    Writer.prototype.copyTo = function (addr, size)
    {
        var ab = asArrayBuffer(addr);
        if (this.n > Math.min(size, ab.byteLength)) return false;
        new Uint8Array(ab).set(this.bytes(), 0);
        runner.markUsed(ab, this.n);
        return true;
    };

    function readSettings(r)
    {
        var s = {};
        if (r.bool()) s.baud_rate = r.s32();
        if (r.bool()) s.data_bits = r.s32();
        if (r.bool()) s.parity = r.s32();
        if (r.bool()) s.stop_bits = r.s32();
        if (r.bool()) s.flow_control = r.s32();
        if (r.bool()) s.dtr = r.bool();
        if (r.bool()) s.rts = r.bool();
        return s;
    }

    function readOptions(r)
    {
        var o = {};
        if (r.bool()) o.address = r.str();
        if (r.bool()) o.reuse_address = r.bool();
        if (r.bool()) o.broadcast = r.bool();
        if (r.bool()) o.no_delay = r.bool();
        if (r.bool()) o.max_message_size = r.s32();
        return o;
    }

    // -----------------------------------------------------------------------------------------------------------------
    // The HTML5 runner (found through GameMaker's name table, or plain names in a debug build). The table lists only
    // the built-ins the game's GML uses: ExtensionCore uses buffer_get_address, ptr, method_call, buffer_create and
    // buffer_resize; the GMAsio_web script uses buffer_set_used_size.
    // -----------------------------------------------------------------------------------------------------------------

    var runner = (function ()
    {
        var table = null;
        try
        {
            for (var k in window)
            {
                var v;
                try { v = window[k]; } catch (ex) { continue; }
                if (v && typeof v === "object" && typeof v.buffer_get_address === "string" && typeof v.method_call === "string") { table = v; break; }
            }
        }
        catch (ex) { /* no table: a debug build keeps the plain names */ }
        function fn(name) { var f = window[table ? table[name] : name]; return typeof f === "function" ? f : null; }
        // The compiled ExtensionCore reads __GMAsio_invocation_handler as a variable of an instance (self.<short name>):
        // every object gets that name, not enumerable, calling the handler the way GML calls functions (self, other, ...)
        if (table && typeof table.__GMAsio_invocation_handler === "string" && !(table.__GMAsio_invocation_handler in Object.prototype))
        {
            Object.defineProperty(Object.prototype, table.__GMAsio_invocation_handler, {
                value: function (self, other, ret, retSize) { return __GMAsio_invocation_handler(ret, retSize); },
                writable: true, configurable: true, enumerable: false
            });
        }
        function hook(name, wrap)
        {
            var key = table ? table[name] : name, orig = window[key];
            if (typeof orig !== "function") { console.warn("GMAsio: the runner has no " + name); return null; }
            window[key] = wrap(orig);
            return orig;
        }
        // Which GML buffer owns each ArrayBuffer (to set its used size)
        var owners = new WeakMap();
        var getAddress = hook("buffer_get_address", function (orig)
        {
            return function (id) { var r = orig.apply(this, arguments); if (r instanceof ArrayBuffer) owners.set(r, id); return r; };
        });
        // The callable ExtensionCore registers right before each wrapped call that takes a callback
        var noted = null;
        hook("ptr", function (orig)
        {
            return function (v)
            {
                if (typeof v === "function" || (typeof v === "number" && v >= 100000)) noted = v;
                return orig.apply(this, arguments);
            };
        });
        var scripts = null, decodeBuffer = -1, self = {};
        function scriptIndex(name)
        {
            if (!scripts)
            {
                for (var k in window)
                {
                    var o;
                    try { o = window[k]; } catch (ex) { continue; }
                    if (!o || typeof o !== "object") continue;
                    for (var f in o)
                    {
                        var a = o[f];
                        if (Array.isArray(a) && a.length > 10 && typeof a[0] === "string" && a.indexOf("gml_Script___AsioEvent_decode") >= 0) { scripts = a; break; }
                    }
                    if (scripts) break;
                }
                if (!scripts) throw new Error("GMAsio: cannot find the GML script list");
            }
            var i = scripts.indexOf("gml_Script_" + name);
            if (i < 0) throw new Error("GMAsio: no GML script " + name);
            return 100000 + i;
        }
        return {
            markUsed: function (ab, n) { var id = owners.get(ab), set = fn("buffer_set_used_size"); if (id !== undefined && set) set(id, n); },
            takeCallable: function () { var c = noted; noted = null; return c; },
            // Decodes a struct payload with the generated GML decoder, then calls the GML callable with it
            deliver: function (callable, decoder, bytes)
            {
                var call = fn("method_call");
                if (decodeBuffer < 0) decodeBuffer = fn("buffer_create")(Math.max(1024, bytes.length), 1 /* buffer_grow */, 1);
                var ab = getAddress(decodeBuffer);
                if (ab.byteLength < bytes.length) { fn("buffer_resize")(decodeBuffer, bytes.length); ab = getAddress(decodeBuffer); }
                new Uint8Array(ab, 0, bytes.length).set(bytes);
                fn("buffer_set_used_size")(decodeBuffer, bytes.length);
                var value = call(self, self, scriptIndex(decoder), [decodeBuffer, 0]);
                call(self, self, callable, [value]);
            }
        };
    })();

    // -----------------------------------------------------------------------------------------------------------------
    // Callbacks: delivered by __GMAsio_invocation_handler, which ExtensionCore's dispatcher calls every frame
    // -----------------------------------------------------------------------------------------------------------------

    var DECODERS = {};
    DECODERS[DEC_EVENT] = "__AsioEvent_decode";
    DECODERS[DEC_RESOLVE] = "__AsioResolveResult_decode";
    var pending = [];

    function Callback(callable) { this.callable = callable; }
    Callback.prototype.call = function (decoderId, writeStruct)
    {
        if (this.callable == null) return;
        var w = new Writer();
        writeStruct(w);
        pending.push({ callable: this.callable, decoder: DECODERS[decoderId], bytes: w.bytes().slice() });
    };
    // Nothing to let go: callables are held here, not in ExtensionCore's map (so its ticker keeps running)
    Callback.prototype.release = function () {};

    function eventStruct(ev)
    {
        return function (w)
        {
            w.s32(ev.type); w.s32(ev.handle || 0); w.s32(ev.peer || 0); w.s32(ev.size || 0); w.s32(ev.error || 0);
            w.str(String(ev.message || "").slice(0, 2000)); w.str(ev.address || ""); w.s32(ev.port || 0); w.str(ev.name || "");
        };
    }

    function sendEvent(cb, ev) { if (cb) cb.call(DEC_EVENT, eventStruct(ev)); }

    // A creating call that fails: the sync error, plus one Error event (handle 0), then the callback is let go
    function failCreate(cb, code, what)
    {
        lastError = what;
        sendEvent(cb, { type: Ev.Error, error: code, message: what });
        if (cb) cb.release();
        return code;
    }

    function invocationHandler()
    {
        if (!pending.length) return 0;
        var now = pending;
        pending = [];
        for (var i = 0; i < now.length; i++)
        {
            try { runner.deliver(now[i].callable, now[i].decoder, now[i].bytes); }
            catch (ex) { console.error("GMAsio: a callback failed", ex); if (ex && ex.message === undefined) throw ex; }
        }
        return 0;
    }

    var queuedBuffers = [];
    function queueBuffer(addr, size) { queuedBuffers.push({ addr: addr, size: Number(size) }); return 1; }
    function takeBuffer()
    {
        var b = queuedBuffers.shift();
        if (!b) return null;
        try { return { ab: asArrayBuffer(b.addr), size: b.size }; } catch (ex) { return null; }
    }

    // -----------------------------------------------------------------------------------------------------------------
    // Handles
    // -----------------------------------------------------------------------------------------------------------------

    var handles = new Map();
    var nextId = 1;

    // Received bytes, as one growing array
    function ByteQueue() { this.b = new Uint8Array(256); this.s = 0; this.e = 0; }
    ByteQueue.prototype.size = function () { return this.e - this.s; };
    ByteQueue.prototype.push = function (u8)
    {
        if (this.e + u8.length > this.b.length)
        {
            var live = this.size();
            if (live + u8.length > this.b.length)
            {
                var nb = new Uint8Array(Math.max(this.b.length * 2, live + u8.length));
                nb.set(this.b.subarray(this.s, this.e), 0);
                this.b = nb;
            }
            else this.b.copyWithin(0, this.s, this.e); // room enough once the read part is dropped
            this.s = 0; this.e = live;
        }
        this.b.set(u8, this.e);
        this.e += u8.length;
    };
    ByteQueue.prototype.take = function (n)
    {
        n = Math.min(n, this.size());
        var out = this.b.slice(this.s, this.s + n);
        this.s += n;
        if (this.s === this.e) { this.s = 0; this.e = 0; }
        return out;
    };
    ByteQueue.prototype.find = function (pat)
    {
        var n = pat.length;
        for (var i = this.s; i + n <= this.e; i++)
        {
            var k = 0;
            while (k < n && this.b[i + k] === pat[k]) k++;
            if (k === n) return i - this.s;
        }
        return -1;
    };
    ByteQueue.prototype.clear = function () { this.s = 0; this.e = 0; };

    function Handle(kind, cb, name)
    {
        this.id = nextId++;
        this.kind = kind;
        this.cb = cb;
        this.name = name || "";
        this.open = false;
        this.dead = false;
        this.rx = new ByteQueue();
        this.messages = null;          // message-based handles (WebSocket)
        this.lastWasText = false;
        this.dataNotified = false;
        this.bytesReceived = 0;
        this.bytesSent = 0;
        this.sendQueue = 0;
        this.remoteAddress = "";
        this.remotePort = 0;
        handles.set(this.id, this);
    }
    Handle.prototype.emit = function (ev) { if (this.dead) return; ev.handle = this.id; sendEvent(this.cb, ev); };
    Handle.prototype.available = function ()
    {
        if (this.messages) return this.messages.length ? this.messages[0].data.length : 0;
        return this.rx.size();
    };
    Handle.prototype.pushBytes = function (u8)
    {
        if (this.dead || u8.length === 0) return;
        this.bytesReceived += u8.length;
        this.rx.push(u8);
        if (!this.dataNotified) { this.dataNotified = true; this.emit({ type: Ev.Data, size: this.rx.size() }); }
    };
    Handle.prototype.pushMessage = function (u8, text)
    {
        if (this.dead) return;
        this.bytesReceived += u8.length;
        this.messages.push({ data: u8, text: text });
        if (!this.dataNotified) { this.dataNotified = true; this.emit({ type: Ev.Data, size: this.messages.length }); }
    };
    // The other side went away: one Closed event, the handle stays valid until asio_close
    Handle.prototype.remoteClosed = function (code, message)
    {
        if (!this.open) return;
        this.open = false;
        this.emit({ type: Ev.Closed, error: code || 0, message: message || "closed" });
    };

    function get(id, fn)
    {
        var h = id > 0 ? handles.get(id | 0) : undefined;
        if (!h) lastError = fn + ": invalid handle " + id;
        return h;
    }

    // -----------------------------------------------------------------------------------------------------------------
    // Serial: port registry (granted Web Serial ports + our virtual ports) and hot-plug
    // -----------------------------------------------------------------------------------------------------------------

    var hasWebSerial = (typeof navigator !== "undefined") && !!navigator.serial;
    var webPorts = new Map();      // name -> SerialPort
    var webNames = new Map();      // SerialPort -> name (a port keeps its name for the page's life)
    var nextWebPort = 1;
    var virtuals = new Map();      // name -> VirtualSerial handle
    var nextVirtual = 1;
    var watcher = null;
    var lastNames = new Set();

    function nameOf(port)
    {
        var n = webNames.get(port);
        if (!n) { n = "web:" + (nextWebPort++); webNames.set(port, n); }
        return n;
    }

    function hex4(x) { return ("0000" + (x >>> 0).toString(16).toUpperCase()).slice(-4); }

    function infoOf(name)
    {
        var v = virtuals.get(name);
        if (v) return { name: name, description: "Asio virtual serial port (" + name + ")", type: PortType.Virtual, vid: 0, pid: 0,
                        serial_number: "", manufacturer: "", product: "", hardware_id: "asio:virtual" };
        var port = webPorts.get(name);
        var gi = (port && port.getInfo) ? port.getInfo() : {};
        var usb = gi.usbVendorId !== undefined;
        var bt = !usb && gi.bluetoothServiceClassId !== undefined;
        var desc = usb ? "Web Serial port (USB " + hex4(gi.usbVendorId) + ":" + hex4(gi.usbProductId || 0) + ")"
                       : bt ? "Web Serial port (Bluetooth)" : "Web Serial port";
        return { name: name, description: desc, type: usb ? PortType.Usb : bt ? PortType.Bluetooth : PortType.Unknown,
                 vid: usb ? gi.usbVendorId : 0, pid: usb ? (gi.usbProductId || 0) : 0,
                 serial_number: "", manufacturer: "", product: "",
                 hardware_id: usb ? "webserial:usb:" + hex4(gi.usbVendorId) + ":" + hex4(gi.usbProductId || 0)
                              : bt ? "webserial:bluetooth:" + gi.bluetoothServiceClassId : "webserial" };
    }

    function allNames() { return Array.from(webPorts.keys()).concat(Array.from(virtuals.keys())); }

    // Compares with the last list and tells the watcher what appeared / went
    function portsChanged()
    {
        var now = new Set(allNames());
        if (watcher)
        {
            now.forEach(function (n) { if (!lastNames.has(n)) sendEvent(watcher, { type: Ev.PortAdded, name: n }); });
            lastNames.forEach(function (n) { if (!now.has(n)) sendEvent(watcher, { type: Ev.PortRemoved, name: n }); });
        }
        lastNames = now;
    }

    function refreshPorts()
    {
        if (!hasWebSerial) return Promise.resolve();
        return navigator.serial.getPorts().then(function (ports)
        {
            var live = new Set();
            ports.forEach(function (p) { var n = nameOf(p); live.add(n); webPorts.set(n, p); });
            Array.from(webPorts.keys()).forEach(function (n) { if (!live.has(n)) webPorts.delete(n); });
            portsChanged();
        }).catch(function (e) { lastError = "Web Serial getPorts: " + e; });
    }

    if (hasWebSerial)
    {
        navigator.serial.addEventListener("connect", function (e)
        {
            var p = e.target || e.port;
            if (p) { webPorts.set(nameOf(p), p); portsChanged(); }
            refreshPorts();
        });
        navigator.serial.addEventListener("disconnect", function (e)
        {
            var p = e.target || e.port;
            if (p)
            {
                var n = nameOf(p);
                webPorts.delete(n);
                handles.forEach(function (h) { if (h.kind === Kind.Serial && h.port === p) h.lost("the device was unplugged"); });
                portsChanged();
            }
            refreshPorts();
        });
        refreshPorts();
    }

    // -----------------------------------------------------------------------------------------------------------------
    // Serial: settings
    // -----------------------------------------------------------------------------------------------------------------

    var DEFAULTS = { baud_rate: 9600, data_bits: 8, parity: 0, stop_bits: 0, flow_control: 0 };

    // Returns [AsioError, text] when the settings cannot be used, else null (web: Web Serial's own limits)
    function checkSettings(s, web)
    {
        if (s.baud_rate !== undefined && !(s.baud_rate > 0)) return [Err.InvalidArgument, "baud_rate must be > 0"];
        if (s.data_bits !== undefined && (s.data_bits < 5 || s.data_bits > 8)) return [Err.InvalidArgument, "data_bits must be 5..8"];
        if (s.parity !== undefined && (s.parity < 0 || s.parity > 2)) return [Err.InvalidArgument, "parity must be an AsioParity"];
        if (s.stop_bits !== undefined && (s.stop_bits < 0 || s.stop_bits > 2)) return [Err.InvalidArgument, "stop_bits must be an AsioStopBits"];
        if (s.flow_control !== undefined && (s.flow_control < 0 || s.flow_control > 2)) return [Err.InvalidArgument, "flow_control must be an AsioFlowControl"];
        if (!web) return null;
        if (s.data_bits !== undefined && s.data_bits !== 7 && s.data_bits !== 8) return [Err.Unsupported, "Web Serial supports 7 or 8 data bits only"];
        if (s.stop_bits === 1) return [Err.Unsupported, "Web Serial has no 1.5 stop bits"];
        if (s.flow_control === 1) return [Err.Unsupported, "Web Serial has no software (XON/XOFF) flow control"];
        return null;
    }

    function merge(base, s)
    {
        var out = {};
        for (var k in base) out[k] = base[k];
        for (var j in s) if (s[j] !== undefined) out[j] = s[j];
        return out;
    }

    function openOptions(s)
    {
        return { baudRate: s.baud_rate, dataBits: s.data_bits, stopBits: s.stop_bits === 2 ? 2 : 1,
                 parity: ["none", "odd", "even"][s.parity] || "none", flowControl: s.flow_control === 2 ? "hardware" : "none",
                 bufferSize: 65536 };
    }

    function errName(e) { return (e && e.name) ? e.name : ""; }
    function errCode(e)
    {
        switch (errName(e))
        {
            case "SecurityError": case "NotAllowedError": return Err.AccessDenied;
            case "InvalidStateError": return Err.Busy;
            case "NotFoundError": return Err.NotFound;
            case "NetworkError": return Err.OpenFailed;
        }
        return Err.IoFailed;
    }

    // -----------------------------------------------------------------------------------------------------------------
    // Serial: a Web Serial port
    // -----------------------------------------------------------------------------------------------------------------

    function webOpen(h)
    {
        var p = h.port;
        return p.open(openOptions(h.settings)).then(function ()
        {
            if (h.dead) { p.close().catch(function () {}); return; }
            var sig = {};
            if (h.settings.dtr !== undefined) sig.dataTerminalReady = !!h.settings.dtr;
            if (h.settings.rts !== undefined) sig.requestToSend = !!h.settings.rts;
            return (Object.keys(sig).length ? p.setSignals(sig) : Promise.resolve()).catch(function () {}).then(function ()
            {
                h.open = true;
                h.writer = p.writable ? p.writable.getWriter() : null;
                h.readLoop();
                return h.pollSignals();
            });
        });
    }

    function SerialPortHandle(cb, name, port, settings)
    {
        Handle.call(this, Kind.Serial, cb, name);
        this.port = port;
        this.settings = settings;
        this.reader = null;
        this.writer = null;
        this.signals = undefined;
        this.reopening = false;
        this.timer = 0;
        this.writes = Promise.resolve();
    }
    SerialPortHandle.prototype = Object.create(Handle.prototype);

    SerialPortHandle.prototype.readLoop = function ()
    {
        var h = this, p = this.port;
        (function next()
        {
            if (h.dead || h.reopening || !p.readable) { if (!h.dead && !h.reopening && h.open) h.lost("the port stopped reading"); return; }
            var rd;
            try { rd = p.readable.getReader(); } catch (e) { h.lost(String(e)); return; }
            h.reader = rd;
            (function pump()
            {
                rd.read().then(function (r)
                {
                    if (r.done) { try { rd.releaseLock(); } catch (e) {} h.reader = null; if (!h.dead && !h.reopening) next(); return; }
                    if (r.value && r.value.length) h.pushBytes(r.value);
                    pump();
                }, function (e)
                {
                    try { rd.releaseLock(); } catch (x) {}
                    h.reader = null;
                    if (h.dead || h.reopening) return;
                    // Framing / parity / overrun / break errors: the port keeps going with a new readable
                    var n = errName(e);
                    if (n === "NetworkError" || !p.readable) { h.lost("read failed: " + e); return; }
                    h.emit({ type: Ev.Error, error: Err.IoFailed, message: "read: " + (n || e) });
                    next();
                });
            })();
        })();
    };

    SerialPortHandle.prototype.pollSignals = function ()
    {
        var h = this;
        if (h.dead || !h.open || !h.port.getSignals) return Promise.resolve();
        return h.port.getSignals().then(function (s)
        {
            h.signals = { cts: !!s.clearToSend, dsr: !!s.dataSetReady, ri: !!s.ringIndicator, cd: !!s.dataCarrierDetect };
        }, function () {}).then(function ()
        {
            if (!h.dead && h.open && !h.timer) h.timer = setInterval(function ()
            {
                if (h.dead || !h.open) { clearInterval(h.timer); h.timer = 0; return; }
                h.port.getSignals().then(function (s)
                {
                    h.signals = { cts: !!s.clearToSend, dsr: !!s.dataSetReady, ri: !!s.ringIndicator, cd: !!s.dataCarrierDetect };
                }, function () {});
            }, 100);
        });
    };

    // The device is gone (unplugged, or the port failed)
    SerialPortHandle.prototype.lost = function (why)
    {
        if (this.timer) { clearInterval(this.timer); this.timer = 0; }
        this.remoteClosed(Err.IoFailed, why);
    };

    SerialPortHandle.prototype.write = function (u8)
    {
        var h = this;
        if (!h.writer) return fail(Err.NotConnected, "asio_write: the port is not open");
        h.sendQueue += u8.length;
        var w = h.writer;
        h.writes = h.writes.then(function ()
        {
            return w.write(u8).then(function () { h.bytesSent += u8.length; }, function (e)
            {
                h.emit({ type: Ev.Error, error: Err.IoFailed, message: "write: " + e });
            }).then(function () { h.sendQueue -= u8.length; });
        });
        return u8.length;
    };

    SerialPortHandle.prototype.teardown = function ()
    {
        var h = this, p = this.port;
        if (h.timer) { clearInterval(h.timer); h.timer = 0; }
        var r = h.reader, w = h.writer;
        h.reader = null; h.writer = null;
        var steps = [];
        if (r) steps.push(r.cancel().catch(function () {}).then(function () { try { r.releaseLock(); } catch (e) {} }));
        if (w) steps.push(h.writes.then(function () { try { w.releaseLock(); } catch (e) {} }));
        return Promise.all(steps).then(function () { return p.close(); }).catch(function () {});
    };

    // Web Serial cannot change an open port's line settings: close it and open it again
    SerialPortHandle.prototype.configure = function (s)
    {
        var h = this;
        var lineChanged = ["baud_rate", "data_bits", "parity", "stop_bits", "flow_control"].some(function (k)
        {
            return s[k] !== undefined && s[k] !== h.settings[k];
        });
        h.settings = merge(h.settings, s);
        if (!lineChanged)
        {
            var sig = {};
            if (s.dtr !== undefined) sig.dataTerminalReady = !!s.dtr;
            if (s.rts !== undefined) sig.requestToSend = !!s.rts;
            if (Object.keys(sig).length && h.open) h.port.setSignals(sig).catch(function (e) { h.emit({ type: Ev.Error, error: Err.IoFailed, message: "set signals: " + e }); });
            return Err.Ok;
        }
        if (!h.open) return Err.Ok; // used by the next open
        h.reopening = true;
        h.teardown().then(function ()
        {
            h.reopening = false;
            if (h.dead) return;
            h.open = false;
            return webOpen(h);
        }).catch(function (e)
        {
            h.reopening = false;
            h.emit({ type: Ev.Error, error: errCode(e), message: "asio_serial_configure: cannot reopen " + h.name + ": " + e });
            h.remoteClosed(Err.IoFailed, "the port could not be reopened");
        });
        return Err.Ok;
    };

    SerialPortHandle.prototype.setSignal = function (key, on, fn)
    {
        var h = this;
        if (!h.open) return fail(Err.NotConnected, fn + ": the port is not open");
        var sig = {}; sig[key] = !!on;
        h.port.setSignals(sig).catch(function (e) { h.emit({ type: Ev.Error, error: Err.IoFailed, message: fn + ": " + e }); });
        return Err.Ok;
    };

    SerialPortHandle.prototype.sendBreak = function (ms)
    {
        var h = this;
        if (!h.open) return fail(Err.NotConnected, "asio_serial_send_break: the port is not open");
        h.port.setSignals({ break: true }).then(function ()
        {
            return new Promise(function (res) { setTimeout(res, Math.max(1, ms | 0)); });
        }).then(function () { return h.port.setSignals({ break: false }); })
          .catch(function (e) { h.emit({ type: Ev.Error, error: Err.IoFailed, message: "asio_serial_send_break: " + e }); });
        return Err.Ok;
    };

    // -----------------------------------------------------------------------------------------------------------------
    // Serial: an in-page virtual pair. The device end (asio_serial_create_virtual) and the program's end
    // (asio_serial_open("virtual:N")) are wired back to back, like a pseudo terminal.
    // -----------------------------------------------------------------------------------------------------------------

    function VirtualDevice(cb)
    {
        Handle.call(this, Kind.VirtualSerial, cb, "virtual:" + (nextVirtual++));
        this.peer = null;
        this.pending = new ByteQueue(); // written before the program opened its end
    }
    VirtualDevice.prototype = Object.create(Handle.prototype);
    VirtualDevice.prototype.write = function (u8)
    {
        var self = this, copy = u8.slice();
        this.bytesSent += copy.length;
        queueMicrotask(function ()
        {
            if (self.peer && !self.peer.dead && self.peer.open) self.peer.pushBytes(copy); else self.pending.push(copy);
        });
        return copy.length;
    };

    function VirtualPortHandle(cb, dev, settings)
    {
        Handle.call(this, Kind.Serial, cb, dev.name);
        this.device = dev;
        this.settings = settings;
        this.signals = undefined; // a pseudo terminal has no modem lines
    }
    VirtualPortHandle.prototype = Object.create(Handle.prototype);
    VirtualPortHandle.prototype.write = function (u8)
    {
        var self = this, copy = u8.slice();
        this.bytesSent += copy.length;
        queueMicrotask(function () { if (!self.device.dead) self.device.pushBytes(copy); });
        return copy.length;
    };
    VirtualPortHandle.prototype.configure = function (s) { this.settings = merge(this.settings, s); return Err.Ok; };
    VirtualPortHandle.prototype.setSignal = function () { return Err.Ok; };
    VirtualPortHandle.prototype.sendBreak = function () { return Err.Ok; };
    VirtualPortHandle.prototype.teardown = function ()
    {
        if (this.device.peer === this) this.device.peer = null;
        return Promise.resolve();
    };

    // -----------------------------------------------------------------------------------------------------------------
    // WebSocket client (the browser's WebSocket)
    // -----------------------------------------------------------------------------------------------------------------

    function WsHandle(cb, url)
    {
        Handle.call(this, Kind.WsClient, cb, url);
        this.messages = [];
        this.ws = null;
        this.everOpen = false;
    }
    WsHandle.prototype = Object.create(Handle.prototype);
    WsHandle.prototype.start = function ()
    {
        var h = this, ws = this.ws;
        ws.binaryType = "arraybuffer";
        ws.onopen = function ()
        {
            h.open = true; h.everOpen = true;
            try { var u = new URL(h.name); h.remoteAddress = u.hostname; h.remotePort = +u.port || (u.protocol === "wss:" ? 443 : 80); } catch (e) {}
            h.emit({ type: Ev.Connected, address: h.remoteAddress, port: h.remotePort, name: h.name });
        };
        ws.onmessage = function (e)
        {
            if (typeof e.data === "string") h.pushMessage(enc.encode(e.data), true);
            else h.pushMessage(new Uint8Array(e.data), false);
        };
        ws.onerror = function ()
        {
            if (!h.everOpen) h.emit({ type: Ev.Error, error: Err.OpenFailed, message: "cannot connect to " + h.name });
        };
        ws.onclose = function (e)
        {
            if (!h.everOpen) return; // a failed connect ends with its Error
            h.remoteClosed(e.wasClean || e.code === 1000 ? Err.Ok : Err.IoFailed, "closed (" + e.code + (e.reason ? " " + e.reason : "") + ")");
        };
    };
    WsHandle.prototype.write = function (u8, text)
    {
        if (!this.open || this.ws.readyState !== 1) return fail(Err.NotConnected, "asio_write: not connected");
        if (text) this.ws.send(dec.decode(u8)); else this.ws.send(u8.slice());
        this.bytesSent += u8.length;
        return u8.length;
    };
    WsHandle.prototype.teardown = function ()
    {
        try { this.ws.close(1000); } catch (e) {}
        return Promise.resolve();
    };

    // -----------------------------------------------------------------------------------------------------------------
    // The API (the generated wrappers' calls)
    // -----------------------------------------------------------------------------------------------------------------

    // The callback argument: its u64 handle is meaningless here; the callable was noted when ExtensionCore took ptr() of it
    function cbFrom(r) { r.u64(); return new Callback(runner.takeCallable()); }

    function writeBytes(h, u8, text, fn)
    {
        if (h.kind === Kind.TcpListener || h.kind === Kind.WsServer) return fail(Err.WrongType, fn + ": a listener has no stream");
        if (!h.open) return fail(Err.NotConnected, fn + ": not connected / open");
        if (u8.length === 0) return 0;
        return h.write(u8, text);
    }

    var api = {
        get_version: function () { return VERSION; },
        last_error: function () { return lastError; },
        shutdown: function ()
        {
            Array.from(handles.keys()).forEach(function (id) { api.close(id); });
            if (watcher) { watcher.release(); watcher = null; }
            return 0;
        },
        is_valid: function (id) { return (id > 0 && handles.has(id | 0)) ? 1 : 0; },
        get_type: function (id) { var h = id > 0 ? handles.get(id | 0) : undefined; return h ? h.kind : 0; },
        get_info: function (id, ab, size)
        {
            var h = get(id, "asio_get_info");
            var w = new Writer();
            w.s32(h ? h.kind : 0); w.str(h ? h.name : ""); w.bool(h ? h.open : false);
            w.str(h ? h.remoteAddress : ""); w.s32(h ? h.remotePort : 0); w.s32(0); w.s32(h ? h.available() : 0);
            w.f64(h ? h.bytesReceived : 0); w.f64(h ? h.bytesSent : 0);
            w.f64(h ? Math.max(0, h.ws ? h.ws.bufferedAmount : h.sendQueue) : 0); w.s32(0);
            w.copyTo(ab, size);
            return 0;
        },
        close: function (id)
        {
            var h = id > 0 ? handles.get(id | 0) : undefined;
            if (!h) return fail(Err.InvalidHandle, "asio_close: invalid handle " + id);
            handles.delete(h.id);
            h.dead = true;
            h.open = false;
            if (h.kind === Kind.VirtualSerial)
            {
                virtuals.delete(h.name);
                if (h.peer && !h.peer.dead) h.peer.remoteClosed(Err.Ok, "the virtual device closed");
                portsChanged();
            }
            var cb = h.cb;
            (h.teardown ? h.teardown() : Promise.resolve()).then(function () { if (cb) cb.release(); });
            return Err.Ok;
        },
        available: function (id) { var h = get(id, "asio_available"); return h ? h.available() : Err.InvalidHandle; },
        read: function (ab, len)
        {
            var r = new Reader(ab, len);
            var id = r.s32(); var buf = takeBuffer(); var offset = r.s32(), size = r.s32();
            var h = get(id, "asio_read");
            if (!h) return Err.InvalidHandle;
            if (!buf || offset < 0 || size < 0 || offset + size > Math.min(buf.size, buf.ab.byteLength))
                return fail(Err.InvalidArgument, "asio_read: offset / size outside the buffer");
            var dst = new Uint8Array(buf.ab, offset, size);
            if (h.messages)
            {
                if (!h.messages.length) return 0;
                var m = h.messages[0];
                if (m.data.length > size) return fail(Err.BufferTooSmall, "asio_read: the next message is " + m.data.length + " bytes");
                h.messages.shift();
                dst.set(m.data, 0);
                h.lastWasText = m.text;
                h.dataNotified = false;
                return m.data.length;
            }
            var got = h.rx.take(size);
            dst.set(got, 0);
            h.dataNotified = false;
            return got.length;
        },
        read_string: function (id)
        {
            var h = get(id, "asio_read_string");
            if (!h) return "";
            var out;
            if (h.messages)
            {
                if (!h.messages.length) return "";
                var m = h.messages.shift();
                h.lastWasText = m.text;
                out = dec.decode(m.data);
            }
            else out = dec.decode(h.rx.take(h.rx.size()));
            h.dataNotified = false;
            return out;
        },
        has_line: function (id, delim)
        {
            var h = id > 0 ? handles.get(id | 0) : undefined;
            if (!h || !delim || h.messages) return 0;
            return h.rx.find(enc.encode(delim)) >= 0 ? 1 : 0;
        },
        read_line: function (id, delim)
        {
            var h = get(id, "asio_read_line");
            if (!h) return "";
            if (!delim) { lastError = "asio_read_line: empty delimiter"; return ""; }
            if (h.messages) { lastError = "asio_read_line: not a stream (use asio_read_string)"; return ""; }
            var d = enc.encode(delim);
            var p = h.rx.find(d);
            if (p < 0) return "";
            var line = dec.decode(h.rx.take(p));
            h.rx.take(d.length);
            h.dataNotified = false;
            return line;
        },
        next_message_size: function (id)
        {
            var h = get(id, "asio_next_message_size");
            if (!h) return Err.InvalidHandle;
            return h.available();
        },
        write: function (ab, len)
        {
            var r = new Reader(ab, len);
            var id = r.s32(); var buf = takeBuffer(); var offset = r.s32(), size = r.s32();
            var h = get(id, "asio_write");
            if (!h) return Err.InvalidHandle;
            if (!buf || offset < 0 || size < 0 || offset + size > Math.min(buf.size, buf.ab.byteLength))
                return fail(Err.InvalidArgument, "asio_write: offset / size outside the buffer");
            return writeBytes(h, new Uint8Array(buf.ab, offset, size).slice(), false, "asio_write");
        },
        write_string: function (id, text)
        {
            var h = get(id, "asio_write_string");
            if (!h) return Err.InvalidHandle;
            return writeBytes(h, enc.encode(String(text)), true, "asio_write_string");
        },
        broadcast_string: function (id) { return get(id, "asio_broadcast_string") ? fail(Err.WrongType, "asio_broadcast_string: not a listener / server") : Err.InvalidHandle; },
        broadcast: function (ab, len)
        {
            var r = new Reader(ab, len); var id = r.s32(); takeBuffer();
            return get(id, "asio_broadcast") ? fail(Err.WrongType, "asio_broadcast: not a listener / server") : Err.InvalidHandle;
        },

        // ---- serial
        serial_list: function (ab, size)
        {
            var names = allNames();
            var w = new Writer();
            w.u32(names.length);
            names.forEach(function (n)
            {
                var i = infoOf(n);
                w.str(i.name); w.str(i.description); w.s32(i.type); w.s32(i.vid); w.s32(i.pid);
                w.str(i.serial_number); w.str(i.manufacturer); w.str(i.product); w.str(i.hardware_id);
            });
            if (!w.copyTo(ab, size)) { var z = new Writer(); z.u32(0); z.copyTo(ab, size); lastError = "asio_serial_list: too many ports for the return buffer"; }
            return 0;
        },
        serial_request: function (ab, len)
        {
            var r = new Reader(ab, len);
            var vid = r.s32(), pid = r.s32(), cb = cbFrom(r);
            if (!hasWebSerial) return failCreate(cb, Err.Unsupported, "asio_serial_request: this browser has no Web Serial (use Chrome, Edge or Opera on desktop, over https or localhost)");
            var opts = {};
            if (vid > 0) { var f = { usbVendorId: vid }; if (pid > 0) f.usbProductId = pid; opts.filters = [f]; }
            var promise;
            try { promise = navigator.serial.requestPort(opts); }
            catch (e) { return failCreate(cb, errCode(e), "asio_serial_request: " + e); }
            promise.then(function (port)
            {
                var n = nameOf(port);
                webPorts.set(n, port);
                portsChanged();
                sendEvent(cb, { type: Ev.PortAdded, name: n });
                cb.release();
            }, function (e)
            {
                // NotFoundError = the user closed the chooser; SecurityError = no recent click / not allowed here
                var code = errName(e) === "NotFoundError" ? Err.AccessDenied : errCode(e);
                lastError = "asio_serial_request: " + (errName(e) === "NotFoundError" ? "no port chosen" : String(e));
                sendEvent(cb, { type: Ev.Error, error: code, message: lastError });
                cb.release();
            });
            return Err.Ok;
        },
        serial_watch: function (ab, len)
        {
            var cb = cbFrom(new Reader(ab, len));
            if (watcher) watcher.release();
            watcher = cb;
            lastNames = new Set(allNames());
            refreshPorts();
            return Err.Ok;
        },
        serial_unwatch: function () { if (watcher) { watcher.release(); watcher = null; } return Err.Ok; },
        serial_open: function (ab, len)
        {
            var r = new Reader(ab, len);
            var name = r.str();
            var s = r.bool() ? readSettings(r) : {};
            var cb = cbFrom(r);
            if (!name) return failCreate(cb, Err.InvalidArgument, "asio_serial_open: empty port name");
            var dev = virtuals.get(name);
            var bad = checkSettings(s, !dev);
            if (bad) return failCreate(cb, bad[0], "asio_serial_open " + name + ": " + bad[1]);
            var settings = merge(DEFAULTS, s);
            if (dev)
            {
                var vh = new VirtualPortHandle(cb, dev, settings);
                vh.open = true;
                dev.peer = vh;
                vh.emit({ type: Ev.Connected, name: name });
                if (dev.pending.size()) { var early = dev.pending.take(dev.pending.size()); queueMicrotask(function () { vh.pushBytes(early); }); }
                return vh.id;
            }
            if (!hasWebSerial) return failCreate(cb, Err.Unsupported, "asio_serial_open: this browser has no Web Serial");
            var port = webPorts.get(name);
            if (!port) return failCreate(cb, Err.NotFound, "cannot open " + name + ": no such port (ports must be granted with asio_serial_request first)");
            var busy = false;
            handles.forEach(function (o) { if (o.port === port) busy = true; });
            if (busy) return failCreate(cb, Err.Busy, "cannot open " + name + ": it is already open");
            var h = new SerialPortHandle(cb, name, port, settings);
            webOpen(h).then(function ()
            {
                if (!h.dead) h.emit({ type: Ev.Connected, name: name });
            }, function (e)
            {
                lastError = "cannot open " + name + ": " + e;
                h.emit({ type: Ev.Error, error: errCode(e) === Err.Busy ? Err.Busy : errCode(e) === Err.IoFailed ? Err.OpenFailed : errCode(e), message: lastError });
            });
            return h.id;
        },
        serial_configure: function (ab, len)
        {
            var r = new Reader(ab, len);
            var id = r.s32(); var s = readSettings(r);
            var h = get(id, "asio_serial_configure");
            if (!h) return Err.InvalidHandle;
            if (!h.configure) return fail(Err.WrongType, "asio_serial_configure: not a serial port");
            var bad = checkSettings(s, h instanceof SerialPortHandle);
            if (bad) return fail(bad[0], "asio_serial_configure: " + bad[1]);
            return h.configure(s);
        },
        serial_set_dtr: function (id, on)
        {
            var h = get(id, "asio_serial_set_dtr");
            if (!h) return Err.InvalidHandle;
            if (!h.setSignal) return fail(Err.WrongType, "asio_serial_set_dtr: not a serial port (a virtual device end has no modem lines)");
            return h.setSignal("dataTerminalReady", on, "asio_serial_set_dtr");
        },
        serial_set_rts: function (id, on)
        {
            var h = get(id, "asio_serial_set_rts");
            if (!h) return Err.InvalidHandle;
            if (!h.setSignal) return fail(Err.WrongType, "asio_serial_set_rts: not a serial port (a virtual device end has no modem lines)");
            return h.setSignal("requestToSend", on, "asio_serial_set_rts");
        },
        serial_send_break: function (id, ms)
        {
            var h = get(id, "asio_serial_send_break");
            if (!h) return Err.InvalidHandle;
            if (!h.sendBreak) return fail(Err.WrongType, "asio_serial_send_break: not a serial port");
            return h.sendBreak(ms);
        },
        serial_get_signals: function (id, ab, size)
        {
            var h = get(id, "asio_serial_get_signals");
            var s = h ? h.signals : undefined;
            var w = new Writer();
            w.bool(!!s);
            if (s) { w.bool(s.cts); w.bool(s.dsr); w.bool(s.ri); w.bool(s.cd); }
            w.copyTo(ab, size);
            return 0;
        },
        serial_purge: function (ab, len)
        {
            var r = new Reader(ab, len);
            var id = r.s32(), which = r.s32();
            var h = get(id, "asio_serial_purge");
            if (!h) return Err.InvalidHandle;
            if (h.kind !== Kind.Serial && h.kind !== Kind.VirtualSerial) return fail(Err.WrongType, "asio_serial_purge: not a serial port");
            if (which < 1 || which > 3) return fail(Err.InvalidArgument, "asio_serial_purge: which must be an AsioPurge");
            if (which & 1) { h.rx.clear(); h.dataNotified = false; }
            return Err.Ok; // output: what was handed to the browser is already on its way
        },
        serial_create_virtual: function (ab, len)
        {
            var cb = cbFrom(new Reader(ab, len));
            var dev = new VirtualDevice(cb);
            dev.open = true;
            virtuals.set(dev.name, dev);
            dev.emit({ type: Ev.Connected, name: dev.name });
            portsChanged();
            return dev.id;
        },

        // ---- not in a browser
        unsupported: function (what)
        {
            return function (ab, len)
            {
                var r = new Reader(ab, len);
                // every creating call ends with its callback; skip the arguments before it
                if (what === "asio_tcp_connect") { r.str(); r.s32(); }
                else if (what === "asio_tcp_listen" || what === "asio_udp_open" || what === "asio_ws_listen") { r.s32(); if (r.bool()) readOptions(r); }
                return failCreate(cbFrom(r), Err.Unsupported, what + ": not available in a browser (HTML5 has no raw sockets)");
            };
        },
        resolve: function (ab, len)
        {
            var r = new Reader(ab, len);
            var host = r.str(), cb = cbFrom(r);
            lastError = "asio_resolve: not available in a browser (HTML5 has no DNS lookups)";
            cb.call(DEC_RESOLVE, function (w) { w.bool(false); w.s32(Err.Unsupported); w.str(lastError); w.str(host); w.u32(0); });
            cb.release();
            return Err.Unsupported;
        },
        ws_connect: function (ab, len)
        {
            var r = new Reader(ab, len);
            var url = r.str(), cb = cbFrom(r);
            if (typeof WebSocket === "undefined") return failCreate(cb, Err.Unsupported, "asio_ws_connect: no WebSocket here");
            // Browsers also take http(s) URLs here; the desktop library does not, so neither does this
            if (!/^wss?:\/\//i.test(url)) return failCreate(cb, Err.InvalidArgument, "asio_ws_connect: the URL must start with ws:// or wss://");
            var ws;
            try { ws = new WebSocket(url); }
            catch (e) { return failCreate(cb, errName(e) === "SecurityError" ? Err.AccessDenied : Err.InvalidArgument, "asio_ws_connect " + url + ": " + e); }
            var h = new WsHandle(cb, url);
            h.ws = ws;
            h.start();
            return h.id;
        },
        udp_last_sender: function (id, ab, size) { var w = new Writer(); w.bool(false); w.copyTo(ab, size); return 0; },
        udp_send: function (ab, len)
        {
            var r = new Reader(ab, len);
            var id = r.s32(); takeBuffer(); // the wrapper queued the data buffer: drop it
            return get(id, "asio_udp_send") ? fail(Err.WrongType, "asio_udp_send: not a UDP socket") : Err.InvalidHandle;
        },
        ws_last_was_text: function (id) { var h = id > 0 ? handles.get(id | 0) : undefined; return (h && h.lastWasText) ? 1 : 0; },
        not_here: function (fn) { return function (id) { return get(id, fn) ? fail(Err.WrongType, fn + ": not available in a browser") : Err.InvalidHandle; }; }
    };

    return { api: api, handler: invocationHandler, queueBuffer: queueBuffer, handles: handles };
})();

// The functions GameMaker calls (names as in the extension's function list for GMAsio_html5.js)
function asio_get_version() { return GMAsioWeb.api.get_version(); }
function asio_last_error() { return GMAsioWeb.api.last_error(); }
function asio_shutdown() { return GMAsioWeb.api.shutdown(); }
function asio_is_valid(h) { return GMAsioWeb.api.is_valid(h); }
function asio_get_type(h) { return GMAsioWeb.api.get_type(h); }
function __asio_get_info(h, ab, n) { return GMAsioWeb.api.get_info(h, ab, n); }
function asio_close(h) { return GMAsioWeb.api.close(h); }
function asio_available(h) { return GMAsioWeb.api.available(h); }
function __asio_read(ab, n) { return GMAsioWeb.api.read(ab, n); }
function asio_read_string(h) { return GMAsioWeb.api.read_string(h); }
function asio_has_line(h, d) { return GMAsioWeb.api.has_line(h, d); }
function asio_read_line(h, d) { return GMAsioWeb.api.read_line(h, d); }
function asio_next_message_size(h) { return GMAsioWeb.api.next_message_size(h); }
function __asio_write(ab, n) { return GMAsioWeb.api.write(ab, n); }
function asio_write_string(h, t) { return GMAsioWeb.api.write_string(h, t); }
function asio_broadcast_string(h, t) { return GMAsioWeb.api.broadcast_string(h, t); }
function __asio_broadcast(ab, n) { return GMAsioWeb.api.broadcast(ab, n); }
function __asio_serial_list(ab, n) { return GMAsioWeb.api.serial_list(ab, n); }
function __asio_serial_request(ab, n) { return GMAsioWeb.api.serial_request(ab, n); }
function __asio_serial_watch(ab, n) { return GMAsioWeb.api.serial_watch(ab, n); }
function asio_serial_unwatch() { return GMAsioWeb.api.serial_unwatch(); }
function __asio_serial_open(ab, n) { return GMAsioWeb.api.serial_open(ab, n); }
function __asio_serial_configure(ab, n) { return GMAsioWeb.api.serial_configure(ab, n); }
function asio_serial_set_dtr(h, on) { return GMAsioWeb.api.serial_set_dtr(h, on); }
function asio_serial_set_rts(h, on) { return GMAsioWeb.api.serial_set_rts(h, on); }
function asio_serial_send_break(h, ms) { return GMAsioWeb.api.serial_send_break(h, ms); }
function __asio_serial_get_signals(h, ab, n) { return GMAsioWeb.api.serial_get_signals(h, ab, n); }
function __asio_serial_purge(ab, n) { return GMAsioWeb.api.serial_purge(ab, n); }
function __asio_serial_create_virtual(ab, n) { return GMAsioWeb.api.serial_create_virtual(ab, n); }
function __asio_tcp_connect(ab, n) { return GMAsioWeb.api.unsupported("asio_tcp_connect")(ab, n); }
function __asio_tcp_listen(ab, n) { return GMAsioWeb.api.unsupported("asio_tcp_listen")(ab, n); }
function asio_tcp_set_no_delay(h) { return GMAsioWeb.api.not_here("asio_tcp_set_no_delay")(h); }
function __asio_udp_open(ab, n) { return GMAsioWeb.api.unsupported("asio_udp_open")(ab, n); }
function __asio_udp_send(ab, n) { return GMAsioWeb.api.udp_send(ab, n); }
function asio_udp_send_string(h) { return GMAsioWeb.api.not_here("asio_udp_send_string")(h); }
function __asio_udp_last_sender(h, ab, n) { return GMAsioWeb.api.udp_last_sender(h, ab, n); }
function asio_udp_join_group(h) { return GMAsioWeb.api.not_here("asio_udp_join_group")(h); }
function asio_udp_leave_group(h) { return GMAsioWeb.api.not_here("asio_udp_leave_group")(h); }
function asio_udp_set_multicast_loopback(h) { return GMAsioWeb.api.not_here("asio_udp_set_multicast_loopback")(h); }
function asio_udp_set_multicast_ttl(h) { return GMAsioWeb.api.not_here("asio_udp_set_multicast_ttl")(h); }
function __asio_resolve(ab, n) { return GMAsioWeb.api.resolve(ab, n); }
function __asio_ws_connect(ab, n) { return GMAsioWeb.api.ws_connect(ab, n); }
function __asio_ws_listen(ab, n) { return GMAsioWeb.api.unsupported("asio_ws_listen")(ab, n); }
function asio_ws_last_was_text(h) { return GMAsioWeb.api.ws_last_was_text(h); }
function __GMAsio_invocation_handler(ab, n) { return GMAsioWeb.handler(ab, n); }
function __GMAsio_queue_buffer(ab, n) { return GMAsioWeb.queueBuffer(ab, n); }
