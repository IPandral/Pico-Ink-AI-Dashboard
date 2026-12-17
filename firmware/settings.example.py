SSID = "YOUR_WIFI_NAME"
PASSWORD = "YOUR_WIFI_PASSWORD"
# Use a short display label, up to 15 ASCII characters.
LOCATION = "PERTH / AWST"
LATITUDE = -31.95
LONGITUDE = 115.86
TIMEZONE = "Australia/Perth"
UTC_OFFSET = 8 * 3600
with open("pair.bin", "rb") as key_file:
    KEY = key_file.read()
if len(KEY) != 32:
    raise ValueError("Expected a 32-byte pairing key")
