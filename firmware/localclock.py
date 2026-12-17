from settings import UTC_OFFSET
import time, socket, struct, machine, os

font={}
with open('glyphs.txt') as f:
    for line in f:
        font[line[:3]]=[int(v) for v in line[4:].strip().split(',')]

def sync():
    # Set the RTC on an integer UTC second using the transmit fraction
    # and half the measured round trip, avoiding truncation to seconds.
    for host in ('time.cloudflare.com','pool.ntp.org'):
        s=socket.socket(socket.AF_INET,socket.SOCK_DGRAM)
        try:
            addr=socket.getaddrinfo(host,123)[0][-1]
            s.settimeout(2)
            packet=bytearray(48)
            packet[0]=0x23
            packet[40:48]=os.urandom(8)
            start=time.ticks_ms()
            s.sendto(packet,addr)
            reply,src=s.recvfrom(128)
            rtt=time.ticks_diff(time.ticks_ms(),start)
            if (len(reply)<48 or reply[0]&7!=4 or reply[0]>>6==3 or
                not 1<=reply[1]<=15 or reply[24:32]!=packet[40:48] or rtt>1000):
                continue
            sec,frac=struct.unpack('>II',reply[40:48])
            epoch=2208988800 if time.gmtime(0)[0]==1970 else 3155673600
            delay=1000-((frac*1000)>>32)-rtt//2
            if delay<10:
                delay+=1000
                sec+=1
            y,m,d,h,mi,ss,wd,_=time.gmtime(sec-epoch+1)
            if not 2025<=y<2100:
                continue
            time.sleep_ms(delay)
            machine.RTC().datetime((y,m,d,wd,h,mi,ss,0))
            return True
        except Exception as e:
            print('NTP error',e)
        finally:
            s.close()
    return False

def paint(packet, minute, weather=None):
    out=bytearray(packet[:4736])
    r1,r2,rot=struct.unpack('<IIB',packet[4736:])
    def label(text,cx,y,size):
        cols=[]
        for c in text:
            bits=font[str(size)+c]
            if c.isdigit():
                pad=(7-len(bits))//2
                cols.extend([0]*pad+bits+[0]*(7-pad-len(bits)))
            else:
                cols.extend(bits)
            cols.append(0)
        start=cx-len(cols)//2
        for i,bits in enumerate(cols):
            for j in range(16):
                if bits & (1<<j):
                    x,v=start+i,y+j
                    if rot:
                        x,v=295-x,127-v
                    pos=x*16+15-v//8
                    if size==13:
                        out[pos]|=1<<(v%8)
                    else:
                        out[pos]&=255^(1<<(v%8))
    t=minute*60
    year,month,d,h,mi,_,wd,_=time.gmtime(t+UTC_OFFSET)
    if year<2025:
        label('NTP',257,0,13)
        return out
    label(('MON','TUE','WED','THU','FRI','SAT','SUN')[wd]+' %02d'%d,123,0,13)
    label('%d:%02d %s'%(h%12 or 12,mi,'PM' if h>=12 else 'AM'),257,0,13)
    today='%04d-%02d-%02d'%(year,month,d)
    temperatures='%d/%dC'%(weather[0],weather[4]) if weather and weather[5]==today else '--/--C'
    label(temperatures,190,0,13)
    unix=t+(946684800 if time.gmtime(0)[0]==2000 else 0)
    for cx,reset in ((74,r1),(222,r2)):
        mins=max(0,(reset-unix+59)//60)
        hours=mins//60
        until='%dd %dh'%(hours//24,hours%24) if hours>=24 else '%dh %dm'%(hours,mins%60)
        label('Resets in '+until,cx,76,12)
    return out




