import sys, binascii, hashlib, time
from epd_mono import EPD_2in9_Portrait

class Panel(EPD_2in9_Portrait):
    def ReadBusy(self):
        start = time.ticks_ms()
        while self.busy_pin.value():
            if time.ticks_diff(time.ticks_ms(), start) > 30000:
                raise OSError("panel timeout")
            time.sleep_ms(10)
        time.sleep_ms(20)

def changes(before, after):
    # Separate header and both columns, including inverted mounting.
    boxes = {}
    for i in range(len(after)):
        if before[i] == after[i]:
            continue
        x, a = divmod(i,16)
        key = (x//148, 0 if a<3 else 2 if a>=13 else 1)
        box = boxes.get(key)
        if box is None:
            boxes[key] = [x,x,a,a]
        else:
            box[1] = x
            box[2] = min(a,box[2])
            box[3] = max(a,box[3])
    return list(boxes.values())

panel = None
count = 0
def update(frame):
    global panel, count
    start=time.ticks_ms()
    if panel is not None:
        boxes = changes(panel.buffer, frame)
        if not boxes:
            return 'SKIP'
    # Waveshare 19408 uses a full RAM transfer with a differential waveform.
    if panel is None or count >= 5:
        panel = Panel()
        panel.display_Base(frame)
        count = 0
        mode = 'FULL'
    else:
        panel.display_Partial(frame)
        count += 1
        mode = 'PARTIAL ' + str(boxes)
    panel.buffer[:] = frame
    return 'MONO %s %dms' % (mode, time.ticks_diff(time.ticks_ms(),start))

import os, socket, network, select
from settings import SSID, PASSWORD, KEY

PORT = 48296
def mac(data):
    k = KEY + bytes(32)
    inner = hashlib.sha256(bytes([v ^ 54 for v in k]) + data).digest()
    return hashlib.sha256(bytes([v ^ 92 for v in k]) + inner).digest()

def exact(conn, size):
    b = bytearray()
    while len(b)<size:
        chunk = conn.recv(min(1024,size-len(b)))
        if not chunk:
            raise OSError('closed')
        b.extend(chunk)
    return bytes(b)

import offline, localclock
dashboard=None
shown_minute=None
last_pc = time.ticks_add(time.ticks_ms(),-78000)
last_clock = None
weather = None
stale = False
next_weather = next_sync = time.ticks_ms()

def tick(wlan):
    global last_clock,weather,stale,next_weather,next_sync,panel,shown_minute,dashboard
    now=time.ticks_ms()
    if wlan.isconnected() and time.ticks_diff(now,next_sync)>=0 and (time.gmtime()[0]<2025 or time.time()%60<45):
        ok=localclock.sync()
        next_sync=time.ticks_add(now,21600000 if ok else 180000)
        print('NTP',ok,time.localtime())
    if wlan.isconnected() and time.ticks_diff(now,next_weather)>=0 and 3<=time.time()%60<44 and time.gmtime()[0]>=2025:
        try:
            weather=offline.forecast()
            print('Weather',weather)
            stale=False
        except Exception as err:
            print('Weather error',err)
            stale=True
        next_weather=time.ticks_add(now,180000 if stale else 900000)
    age=time.ticks_diff(time.ticks_ms(),last_pc)
    if 0<=age<90000:
        minute=time.time()//60
        if dashboard is not None and (minute,weather)!=shown_minute:
            print("RTC start",time.localtime())
            print("RTC done",update(localclock.paint(dashboard,minute,weather)))
            shown_minute=(minute,weather)
        return
    dashboard=None
    key=(time.time()//60,weather,stale)
    if key!=last_clock:
        try:
            print('Offline',update(offline.draw(weather,stale)))
            last_clock=key
        except Exception as err:
            print('Screen error',err)
            panel=None

def serve(conn):
    global panel
    global last_pc,last_clock,dashboard,shown_minute
    conn.settimeout(4)
    nonce = os.urandom(16)
    conn.write(nonce + mac(b'panel'+nonce))
    frame = exact(conn,4745)
    if exact(conn,32) != mac(b'image'+nonce+frame):
        return
    try:
        minute=time.time()//60
        result = update(localclock.paint(frame,minute,weather)).encode()
        dashboard=frame
        shown_minute=(minute,weather)
        last_pc=time.ticks_ms()
        last_clock=None
        print('PC',result)
    except Exception:
        panel = None
        raise
    conn.write(mac(b'done'+nonce+result)+result)

def run(wlan):
    tcp = socket.socket()
    udp = socket.socket(socket.AF_INET,socket.SOCK_DGRAM)
    try:
        tcp.setsockopt(socket.SOL_SOCKET,socket.SO_REUSEADDR,1)
        tcp.bind(('0.0.0.0',PORT))
        tcp.listen(2)
        udp.bind(('0.0.0.0',PORT))
        poll = select.poll()
        poll.register(tcp,select.POLLIN)
        poll.register(udp,select.POLLIN)
        print('IP',wlan.ifconfig()[0])
        while wlan.isconnected():
            tick(wlan)
            for event in poll.poll(50):
                if event[0] is udp:
                    q,addr = udp.recvfrom(64)
                    if len(q)==52 and q[:4]==b'INK2' and mac(q[:20])==q[20:]:
                        udp.sendto(mac(b'here'+q[:20]),addr)
                else:
                    conn,addr = tcp.accept()
                    try:
                        serve(conn)
                    except Exception as err:
                        print('Request failed',err)
                    finally:
                        conn.close()
    finally:
        tcp.close()
        udp.close()

wlan=network.WLAN(network.STA_IF)
while True:
    try:
        wlan.active(True)
        if not wlan.isconnected():
            wlan.connect(SSID,PASSWORD)
            for _ in range(600):
                if wlan.isconnected():
                    break
                tick(wlan)
                time.sleep_ms(50)
        if wlan.isconnected():
            run(wlan)
        else:
            print('Wi-Fi status',wlan.status())
            wlan.active(False)
    except Exception as err:
        print('Network retry',err)
    time.sleep(3)





