from settings import UTC_OFFSET, LOCATION, LATITUDE, LONGITUDE, TIMEZONE
import time, network, ntptime, requests, gc, framebuf

def sync():
    for host in ('time.cloudflare.com','pool.ntp.org'):
        try:
            ntptime.host = host
            ntptime.timeout = 3
            ntptime.settime()
            return True
        except Exception as e:
            print('NTP',e)
    return False

def forecast():
    gc.collect()
    url='https://api.open-meteo.com/v1/forecast?latitude={}&longitude={}&current=temperature_2m,weather_code,relative_humidity_2m,wind_speed_10m&daily=temperature_2m_max&timezone={}&forecast_days=1'.format(LATITUDE, LONGITUDE, TIMEZONE.replace('/', '%2F'))
    res=requests.get(url,timeout=7)
    try:
        if res.status_code != 200:
            raise OSError(res.status_code)
        data=res.json()
        c=data['current']
        daily=data['daily']
        high=round(daily['temperature_2m_max'][0])
        code=c['weather_code']
        condition=('Clear','Mostly clear','Partly cloudy','Overcast')[code] if code<4 else 'Fog' if code<50 else 'Drizzle' if code<60 else 'Rain' if code<70 else 'Snow' if code<80 else 'Showers' if code<95 else 'Storms'
        return (
            round(c['temperature_2m']), condition, c['relative_humidity_2m'],
            round(c['wind_speed_10m']), high, daily['time'][0],
        )
    finally:
        res.close()

def draw(weather, stale=False):
    y,m,d,h,minute,_,wd,_=time.localtime(time.time()+UTC_OFFSET)
    out=bytearray(b'\xff'*4736)
    def rect(x,y,w,h):
        for i in range(x,x+w):
            for j in range(y,y+h):
                out[i*16+15-j//8] &= 255 ^ (1<<(j%8))
    def label(s,cx,y,n=1):
        width=8*len(s)
        mask=framebuf.FrameBuffer(bytearray(width),width,8,framebuf.MONO_HLSB)
        mask.text(s,0,0,1)
        for i in range(width):
            for j in range(8):
                if mask.pixel(i,j):
                    rect(cx-width*n//2+i*n,y+j*n,n,n)
    label(LOCATION,66,5)
    if y>=2025:
        day=('MON','TUE','WED','THU','FRI','SAT','SUN')[wd]
        month='JAN FEB MAR APR MAY JUN JUL AUG SEP OCT NOV DEC'.split()[m-1]
        label('%s %02d %s'%(day,d,month),242,5)
        label('%d:%02d'%(h%12 or 12,minute),121,29,5)
        label('PM' if h>=12 else 'AM',253,43,2)
    else:
        label('Syncing time',148,39,2)
    rect(0,18,296,1)
    rect(0,75,296,1)
    if weather:
        temp,desc,rh,wind,high,day=weather
        label('%dC %s'%(temp,desc),148,82,2)
        label('Humidity %d%%   Wind %d km/h'%(rh,wind),148,101)
    else:
        label('Weather unavailable',148,91)
    label('PC OFFLINE   /   '+('CACHED' if stale else 'Open-Meteo'),148,117)
    return out



