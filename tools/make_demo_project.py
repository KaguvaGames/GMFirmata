"""Writes the demo project's GameMaker resource files (.yyp / .yy), its sprite, and the copy of GMAsio it uses.

    python tools/make_demo_project.py [--asio D:/Github/GMAsio/source/GMAsio_gml]

The GML in scripts/ and the object events below are ours; everything else is boilerplate, kept here so that the
project can be rebuilt after GMAsio changes. Only for the demo: games just need the scripts (see README).
"""
import argparse, json, os, re, shutil, struct, uuid, zlib

ap = argparse.ArgumentParser()
ap.add_argument("--asio", default="D:/Github/GMAsio/source/GMAsio_gml")
ap.add_argument("--adapters", metavar="FOLDER", help="instead: write to FOLDER a copy of the project plus the Android adapter on top of a fake extension (tools/test_fakes), for the autotest")
args = ap.parse_args()
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "source", "GMFirmata_gml")
ASIO = args.asio


def write(path, text):
    path = os.path.join(OUT, path)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)


if args.adapters:
    shutil.copytree(OUT, args.adapters, dirs_exist_ok=True)
    yyp = open(os.path.join(args.adapters, "GMFirmata.yyp"), encoding="utf-8").read()
    template = open(os.path.join(OUT, "scripts/GMFirmata/GMFirmata.yy"), encoding="utf-8").read()
    for src in ("adapters/GMFirmata_usb_android/GMFirmata_usb_android.gml",
                "tools/test_fakes/fake_usb_serial.gml", "tools/test_fakes/adapter_tests.gml"):
        name = os.path.basename(src)[:-4]
        folder = os.path.join(args.adapters, "scripts", name)
        os.makedirs(folder, exist_ok=True)
        shutil.copy(os.path.join(HERE, "..", src), folder)
        open(os.path.join(folder, name + ".yy"), "w", encoding="utf-8", newline="\n").write(
            template.replace('Name":"GMFirmata"', 'Name":"%s"' % name).replace('"name":"GMFirmata",\n  "parent"', '"name":"%s",\n  "parent"' % name))
        entry = '    {"id":{"name":"%s","path":"scripts/%s/%s.yy",},},\n' % (name, name, name)
        if entry not in yyp:
            yyp = yyp.replace('  "resources":[\n', '  "resources":[\n' + entry)
    open(os.path.join(args.adapters, "GMFirmata.yyp"), "w", encoding="utf-8", newline="\n").write(yyp)
    print("ok: " + args.adapters)
    raise SystemExit(0)

# --- GMAsio: the extension, its scripts and ExtensionCore, without the native sources ---
for folder in ("extensions/GMAsio", "extensions/ExtensionCore", "scripts/ExtensionCore_api", "scripts/ExtensionCore_exports",
               "scripts/GMAsio_API", "scripts/GMAsio_web"):
    dst = os.path.join(OUT, folder)
    keep = {}
    if os.path.isdir(dst):
        for f in os.listdir(dst):
            if f.endswith((".dll", ".dylib", ".so")):  # not in GMAsio's repository: built there, copied by hand
                keep[f] = open(os.path.join(dst, f), "rb").read()
        shutil.rmtree(dst)
    shutil.copytree(os.path.join(ASIO, folder), dst, ignore=shutil.ignore_patterns("source"))
    for f, data in keep.items():
        if not os.path.exists(os.path.join(dst, f)):
            open(os.path.join(dst, f), "wb").write(data)

# --- options: GMAsio's, with our name ---
for root, _, files in os.walk(os.path.join(ASIO, "options")):
    for f in files:
        src = os.path.join(root, f)
        t = open(src, encoding="utf-8").read().replace("GMAsio", "GMFirmata")
        t = re.sub(r'"option_gameguid":"[^"]*"', '"option_gameguid":"%s"' % uuid.uuid5(uuid.NAMESPACE_DNS, "GMFirmata"), t)
        t = t.replace('"option_html5_webgl":2', '"option_html5_webgl":1')
        write(os.path.relpath(src, ASIO), t)

SCRIPTS = {"GMFirmata": "GMFirmata", "GMFirmata_serial": "GMFirmata", "GMFirmata_sim": "GMFirmata", "GMFirmata_sim_serial": "GMFirmata",
           "scr_firmata_demo": "Demo/Scripts", "scr_firmata_autotest": "Demo/Scripts"}
for name, folder in SCRIPTS.items():
    write(f"scripts/{name}/{name}.yy", """{
  "$GMScript":"v1",
  "%%Name":"%s",
  "isCompatibility":false,
  "isDnD":false,
  "name":"%s",
  "parent":{
    "name":"%s",
    "path":"folders/%s.yy",
  },
  "resourceType":"GMScript",
  "resourceVersion":"2.0",
}""" % (name, name, folder.split("/")[-1], folder))

# --- objects ---
EVENTS = {"Create_0": (0, 0), "CleanUp_0": (12, 0), "Step_0": (3, 0), "Draw_0": (8, 0), "Draw_64": (8, 64), "Other_3": (7, 3)}
OBJECTS = {}
for name in sorted(os.listdir(os.path.join(OUT, "objects"))):
    OBJECTS[name] = [f[:-4] for f in sorted(os.listdir(os.path.join(OUT, "objects", name))) if f.endswith(".gml")]
TEMPLATE = open(os.path.join(ASIO, "objects/obj_asio_app/obj_asio_app.yy"), encoding="utf-8").read()
for name, events in OBJECTS.items():
    lines = "".join('    {"$GMEvent":"v1","%%Name":"","collisionObjectId":null,"eventNum":%d,"eventType":%d,"isDnD":false,"name":"","resourceType":"GMEvent","resourceVersion":"2.0",},\n'
                    % (EVENTS[e][1], EVENTS[e][0]) for e in events)
    t = re.sub(r'"eventList":\[.*?\n  \],', lambda m: '"eventList":[\n' + lines + "  ],", TEMPLATE, flags=re.S)
    t = t.replace("obj_asio_app", name)
    if name != "obj_firmata_app":
        t = t.replace('"persistent":true', '"persistent":false')
    write(f"objects/{name}/{name}.yy", t)

# --- rooms ---
ROOMS = {"rm_firmata_connect": ["obj_firmata_app", "obj_firmata_connect"], "rm_firmata_blink": ["obj_firmata_blink"],
         "rm_firmata_pot": ["obj_firmata_pot"], "rm_firmata_servo": ["obj_firmata_servo"]}
room_t = open(os.path.join(ASIO, "rooms/rm_asio_menu/rm_asio_menu.yy"), encoding="utf-8").read()
inst_line = re.search(r'^ +\{"\$GMRInstance".*$', room_t, flags=re.M).group(0)
for name, objs in ROOMS.items():
    order = insts = ""
    for i, o in enumerate(objs):
        inst = "inst_" + name.upper() + f"_{i}"
        order += '    {"name":"%s","path":"rooms/%s/%s.yy",},\n' % (inst, name, name)
        insts += inst_line.replace("inst_ASIO_MENU_0", inst).replace("obj_asio_app", o) + "\n"
    t = re.sub(r'"instanceCreationOrder":\[.*?\n  \],', lambda m: '"instanceCreationOrder":[\n' + order + "  ],", room_t, flags=re.S)
    t = re.sub(r'"instances":\[\n.*?\n      \]', lambda m: '"instances":[\n' + insts + "      ]", t, flags=re.S)
    write(f"rooms/{name}/{name}.yy", t.replace("rm_asio_menu", name))


# --- the sprite: a small ship, drawn here so that there is nothing to license ---
def png(path, w, h, pixel):
    raw = b"".join(b"\0" + b"".join(bytes(pixel(x, y)) for x in range(w)) for y in range(h))
    def chunk(t, d): return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
    path = os.path.join(OUT, path)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    open(path, "wb").write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def inside(poly, x, y):
    r = False
    for i in range(len(poly)):
        (x1, y1), (x2, y2) = poly[i], poly[i - 1]
        if (y1 > y) != (y2 > y) and x < (x2 - x1) * (y - y1) / (y2 - y1) + x1:
            r = not r
    return r


HULL = [(48, 4), (60, 44), (60, 84), (36, 84), (36, 44)]
WINGS = [(48, 34), (92, 76), (92, 88), (48, 80), (4, 88), (4, 76)]


def ship(x, y):
    hits = [0, 0, 0, 0]  # 4x4 samples: smooth edges
    for sy in range(4):
        for sx in range(4):
            px, py = x + (sx + .5) / 4, y + (sy + .5) / 4
            if (px - 48) ** 2 / 36 + (py - 42) ** 2 / 110 < 1: c = (70, 210, 255)
            elif inside(HULL, px, py): c = (238, 242, 250) if px < 48 else (205, 212, 226)
            elif inside(WINGS, px, py): c = (0, 190, 180) if px < 48 else (0, 160, 155)
            elif abs(px - 48) < 8 and 84 <= py < 92: c = (255, 150, 60)
            else: continue
            hits = [hits[0] + c[0], hits[1] + c[1], hits[2] + c[2], hits[3] + 1]
    n = hits[3]
    return (hits[0] // n, hits[1] // n, hits[2] // n, n * 255 // 16) if n else (0, 0, 0, 0)


FRAME, LAYER = "5b1c1f3a-6f0e-4a56-9d0b-7a3f4a2d1c01", "c2d9a1b4-3e58-4b7f-8a6c-1f0e9d8c7b02"
png(f"sprites/spr_firmata_ship/{FRAME}.png", 96, 96, ship)
os.makedirs(os.path.join(OUT, f"sprites/spr_firmata_ship/layers/{FRAME}"), exist_ok=True)
shutil.copy(os.path.join(OUT, f"sprites/spr_firmata_ship/{FRAME}.png"), os.path.join(OUT, f"sprites/spr_firmata_ship/layers/{FRAME}/{LAYER}.png"))
write("sprites/spr_firmata_ship/spr_firmata_ship.yy", """{
  "$GMSprite":"v2",
  "%%Name":"spr_firmata_ship",
  "bboxMode":0,
  "bbox_bottom":91,
  "bbox_left":4,
  "bbox_right":91,
  "bbox_top":4,
  "collisionKind":1,
  "collisionTolerance":0,
  "DynamicTexturePage":false,
  "edgeFiltering":false,
  "For3D":false,
  "frames":[
    {"$GMSpriteFrame":"v1","%%Name":"%(F)s","name":"%(F)s","resourceType":"GMSpriteFrame","resourceVersion":"2.0",},
  ],
  "gridX":0,
  "gridY":0,
  "height":96,
  "HTile":false,
  "layers":[
    {"$GMImageLayer":"","%%Name":"%(L)s","blendMode":0,"displayName":"default","isLocked":false,"name":"%(L)s","opacity":100.0,"resourceType":"GMImageLayer","resourceVersion":"2.0","visible":true,},
  ],
  "name":"spr_firmata_ship",
  "nineSlice":null,
  "origin":4,
  "parent":{
    "name":"Sprites",
    "path":"folders/Demo/Sprites.yy",
  },
  "preMultiplyAlpha":false,
  "resourceType":"GMSprite",
  "resourceVersion":"2.0",
  "sequence":{
    "$GMSequence":"v1",
    "%%Name":"spr_firmata_ship",
    "autoRecord":true,
    "backdropHeight":768,
    "backdropImageOpacity":0.5,
    "backdropImagePath":"",
    "backdropWidth":1366,
    "backdropXOffset":0.0,
    "backdropYOffset":0.0,
    "events":{
      "$KeyframeStore<MessageEventKeyframe>":"",
      "Keyframes":[],
      "resourceType":"KeyframeStore<MessageEventKeyframe>",
      "resourceVersion":"2.0",
    },
    "eventStubScript":null,
    "eventToFunction":{},
    "length":1.0,
    "lockOrigin":false,
    "moments":{
      "$KeyframeStore<MomentsEventKeyframe>":"",
      "Keyframes":[],
      "resourceType":"KeyframeStore<MomentsEventKeyframe>",
      "resourceVersion":"2.0",
    },
    "name":"spr_firmata_ship",
    "playback":1,
    "playbackSpeed":30.0,
    "playbackSpeedType":0,
    "resourceType":"GMSequence",
    "resourceVersion":"2.0",
    "showBackdrop":true,
    "showBackdropImage":false,
    "timeUnits":1,
    "tracks":[
      {"$GMSpriteFramesTrack":"","builtinName":0,"events":[],"inheritsTrackColour":true,"interpolation":1,"isCreationTrack":false,"keyframes":{"$KeyframeStore<SpriteFrameKeyframe>":"","Keyframes":[
            {"$Keyframe<SpriteFrameKeyframe>":"","Channels":{
                "0":{"$SpriteFrameKeyframe":"","Id":{"name":"%(F)s","path":"sprites/spr_firmata_ship/spr_firmata_ship.yy",},"resourceType":"SpriteFrameKeyframe","resourceVersion":"2.0",},
              },"Disabled":false,"id":"0d5f2c1e-8b7a-4c69-b1d2-3e4f5a6b7c03","IsCreationKey":false,"Key":0.0,"Length":1.0,"resourceType":"Keyframe<SpriteFrameKeyframe>","resourceVersion":"2.0","Stretch":false,},
          ],"resourceType":"KeyframeStore<SpriteFrameKeyframe>","resourceVersion":"2.0",},"modifiers":[],"name":"frames","resourceType":"GMSpriteFramesTrack","resourceVersion":"2.0","spriteId":null,"trackColour":0,"tracks":[],"traits":0,},
    ],
    "visibleRange":null,
    "volume":1.0,
    "xorigin":48,
    "yorigin":48,
  },
  "swatchColours":null,
  "swfPrecision":0.5,
  "textureGroupId":{
    "name":"Default",
    "path":"texturegroups/Default",
  },
  "type":0,
  "VTile":false,
  "width":96,
}""" % {"F": FRAME, "L": LAYER})

# --- the project file ---
t = open(os.path.join(ASIO, "GMAsio.yyp"), encoding="utf-8").read()
t = t.replace('"%Name":"GMAsio",\n  "AudioGroups"', '"%Name":"GMFirmata",\n  "AudioGroups"').replace('"name":"GMAsio",\n  "resources"', '"name":"GMFirmata",\n  "resources"')
folder = lambda n, p: '    {"$GMFolder":"","%%Name":"%s","folderPath":"folders/%s.yy","name":"%s","resourceType":"GMFolder","resourceVersion":"2.0",},\n' % (n, p, n)
t = t.replace(folder("ExtensionCore", "ExtensionCore"), folder("GMFirmata", "GMFirmata") + folder("ExtensionCore", "ExtensionCore"))
t = t.replace(folder("Scripts", "Demo/Scripts"), folder("Scripts", "Demo/Scripts") + folder("Sprites", "Demo/Sprites"))
t = "".join(l for l in t.splitlines(True) if not re.search(r'"name":"(obj_asio|rm_asio|scr_asio)', l))
res = lambda n, kind: '    {"id":{"name":"%s","path":"%s/%s/%s.yy",},},\n' % (n, kind, n, n)
ours = "".join([res(n, "scripts") for n in SCRIPTS] + [res(n, "objects") for n in OBJECTS] + [res(n, "rooms") for n in ROOMS] + [res("spr_firmata_ship", "sprites")])
t = t.replace('  "resources":[\n', '  "resources":[\n' + ours)
t = re.sub(r'"RoomOrderNodes":\[.*?\n  \],', lambda m: '"RoomOrderNodes":[\n' + "".join('    {"roomId":{"name":"%s","path":"rooms/%s/%s.yy",},},\n' % (n, n, n) for n in ROOMS) + "  ],", t, flags=re.S)
assert "obj_asio" not in t and "rm_asio" not in t
write("GMFirmata.yyp", t)

# every .yy must parse once its trailing commas are gone, and every resource must exist
for root, _, files in os.walk(OUT):
    for f in files:
        if f.endswith((".yy", ".yyp")):
            json.loads(re.sub(r",(\s*[}\]])", r"\1", open(os.path.join(root, f), encoding="utf-8").read()))
for path in re.findall(r'"id":\{"name":"[^"]*","path":"([^"]*)"', t):
    assert os.path.exists(os.path.join(OUT, path)), path
print("ok:", len(SCRIPTS), "scripts,", len(OBJECTS), "objects,", len(ROOMS), "rooms")
