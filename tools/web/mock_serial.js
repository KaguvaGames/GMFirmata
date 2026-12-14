// Test page helper for GMFirmata's HTML5 autotest (tools/web/run_web.ps1 adds it to index.html before the game).
// Not part of the extension.
//
// 1. A loopback Web Serial: navigator.serial with two granted USB ports (VID 1209, PID A51D / A51E) wired to each
//    other like a null-modem cable: bytes cross over, DTR -> DSR + DCD and RTS -> CTS on the other side.
//    It replaces the browser's own navigator.serial only when the URL has asio_mock_serial=1.
// 2. Sends every "[GMFirmata autotest]" console line to the test server (POST /log), so a headless run can be read.
(function ()
{
    "use strict";
    var query = location.search;

    var origLog = console.log.bind(console);
    console.log = function ()
    {
        var line = Array.prototype.join.call(arguments, " ");
        if (line.indexOf("[GMFirmata autotest]") >= 0)
        {
            try { fetch("/log", { method: "POST", body: line, keepalive: true }); } catch (e) {}
        }
        return origLog.apply(null, arguments);
    };
    window.addEventListener("error", function (e)
    {
        try { fetch("/log", { method: "POST", body: "[GMFirmata autotest] PAGE ERROR " + e.message + " at " + e.filename + ":" + e.lineno, keepalive: true }); } catch (x) {}
    });

    if (query.indexOf("asio_mock_serial") < 0) return;

    function MockPort(pid)
    {
        this.pid = pid;
        this.peer = null;
        this.isOpen = false;
        this.readable = null;
        this.writable = null;
        this.ctrl = null;
        this.out = { dataTerminalReady: false, requestToSend: false, break: false };
    }
    MockPort.prototype.getInfo = function () { return { usbVendorId: 0x1209, usbProductId: this.pid }; };
    MockPort.prototype.open = function (o)
    {
        var self = this;
        if (self.isOpen) return Promise.reject(new DOMException("The port is already open.", "InvalidStateError"));
        if (!o || !(o.baudRate > 0)) return Promise.reject(new TypeError("baudRate is required"));
        if (o.dataBits !== undefined && o.dataBits !== 7 && o.dataBits !== 8) return Promise.reject(new TypeError("dataBits must be 7 or 8"));
        self.isOpen = true;
        self.readable = new ReadableStream({
            start: function (c) { self.ctrl = c; },
            cancel: function () { self.ctrl = null; }
        });
        self.writable = new WritableStream({
            write: function (chunk)
            {
                var p = self.peer;
                if (p && p.isOpen && p.ctrl) p.ctrl.enqueue(new Uint8Array(chunk));
            }
        });
        return Promise.resolve();
    };
    MockPort.prototype.close = function ()
    {
        this.isOpen = false;
        if (this.ctrl) { try { this.ctrl.close(); } catch (e) {} }
        this.ctrl = null;
        this.readable = null;
        this.writable = null;
        return Promise.resolve();
    };
    MockPort.prototype.setSignals = function (s)
    {
        if (!this.isOpen) return Promise.reject(new DOMException("The port is closed.", "InvalidStateError"));
        for (var k in s) this.out[k] = !!s[k];
        return Promise.resolve();
    };
    MockPort.prototype.getSignals = function ()
    {
        if (!this.isOpen) return Promise.reject(new DOMException("The port is closed.", "InvalidStateError"));
        var o = this.peer ? this.peer.out : {};
        return Promise.resolve({ dataSetReady: !!o.dataTerminalReady, dataCarrierDetect: !!o.dataTerminalReady,
                                 clearToSend: !!o.requestToSend, ringIndicator: false });
    };

    var a = new MockPort(0xA51D), b = new MockPort(0xA51E);
    a.peer = b; b.peer = a;
    var target = new EventTarget();
    var mock = {
        getPorts: function () { return Promise.resolve([a, b]); },
        requestPort: function ()
        {
            var active = navigator.userActivation ? navigator.userActivation.isActive : false;
            return Promise.reject(active ? new DOMException("No port selected by the user.", "NotFoundError")
                                         : new DOMException("Must be handling a user gesture to show a permission request.", "SecurityError"));
        },
        addEventListener: function (t, f) { target.addEventListener(t, f); },
        removeEventListener: function (t, f) { target.removeEventListener(t, f); }
    };
    Object.defineProperty(navigator, "serial", { value: mock, configurable: true });
})();
