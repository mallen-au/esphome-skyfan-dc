# SkyFan DC for ESPHome

ESPHome packages for SkyFan DC ceiling fans. The ESP32-C3 five-speed
implementation has been tested on a SKY1203 with light in the Sitting Room.
The ESP8266 D1 Mini package has compiled and run on a
SKY1203. Home Assistant reported speeds 1, 2 and 5 and zero while off.
Full remote, mode and power-restoration tests remain outstanding.

| Hardware | Package | RX / TX | Status LED | Status |
| --- | --- | --- | --- | --- |
| ESP32-C3 DevKitM-1 | `skyfan-esp32-c3.yaml` | GPIO21 / GPIO20 | GPIO8 | Pilot speed and light tests passed |
| ESP8266 D1 Mini | `skyfan-esp8266.yaml` | GPIO3 / GPIO1 | GPIO2 inverted | Initial hardware test passed |

The ESP8266 also uses GPIO4/GPIO5 for I2C, disables serial logging to
avoid interfering with Tuya UART, and enables flash-backed preferences.
Its reset-reason handling differs from the ESP32-C3. A reset reason does
not establish whether the fan controller also lost power.

Keep all device keys outside Git. The old `skyfan.yaml` entry remains a
compatibility alias for existing ESP32-C3 installations. Use the explicitly
named hardware entry for all new configurations.

## Build

Adapt the matching example under `examples/` with your unique hostname,
label and API key reference. ESPHome fetches the package directly from
this public GitHub repository. Select the correct hardware package before
compiling. Versions can be pinned to specific commits for repeatability.
Keep the original encrypted API key when upgrading. Use ESPHome 2026.12.3
with encrypted OTA already offered or required. Run esphome config and
esphome compile against the device YAML before wireless installation.
Never install the ESP32-C3 package on an ESP8266 or vice versa.

## Behaviour

Five speeds use DP3 integers 1 through 5. DP2 selects Normal, Eco or Sleep.
DP1 controls power, DP8 direction and DP22 the timer. Light power, brightness
and colour use DP15, DP16 and DP19. Invalid feedback is ignored. The supported
colour steps are approximately 3000, 4000 and 5000 K. Power is estimated
from model tables. Sleep fan consumption is unknown.

The shared controls report speed zero while off. The Start low preset distinguishes
a plain start (speed 1) from an explicit speed 5. A controller report never
sends a speed back to the fan. DP3 may arrive up to 300 ms before DP1.
The boot guard waits for DP1/3/8/15/16/19 and 150 ms of settling time.
If any are missing at eight seconds, release the guard without replaying
saved settings. Commands during startup may be missed. Only an ESP power-on
reset with a complete report applies saved power preferences.
The base hardware packages omit the regular web server. The examples
also load the optional recovery package for Wi-Fi outages.

## Wi-Fi recovery

Include `components/recovery.yaml` alongside the matching board package,
as shown in both examples. Set `skyfan_fallback_password` in your local
substitutions (or local secrets.yaml) to a strong WPA passphrase of at
least eight characters. Do not commit recovery passwords.

If Wi-Fi remains disconnected for 90 seconds, ESPHome starts its
device-specific access point. Connect to it and open http://192.168.4.1/
to configure Wi-Fi. The captive portal also offers firmware recovery;
therefore anyone who joins the hotspot has access to recovery functions.
The regular web server is still disabled. Normal ESPHome OTA requires
encryption. Update your local Wi-Fi secrets before the next build.

Existing devices can continue using the base package without recovery
until their YAML includes this optional package. Keep the last working
YAML. Confirm fallback operation on both boards before relying on it.

## Acceptance test

1. Record current power, speed, mode and lighting. Save the last working YAML.
2. Validate and compile the first device. Upload only to its existing hostname.
3. Check encrypted OTA, API connectivity and existing Home Assistant entities.
4. Verify remote and Home Assistant in both directions at 20/40/60/80/100%.
   Speed 2 should send DP3=2 and leave Normal selected. Look for echoed writes.
5. Turn off at 100%. Check 0% in HA and Apple Home. Turn on without a speed and check 20%. From off explicitly select 100% and verify speed 5. Check Eco, Sleep, Normal, timer cancellation and light levels and colours.
6. Restart the ESP with the fan running. Check for unexpected output changes
   and compare reported state with the physical device. Test power restore separately.
7. Repeat on the second unit only after the first passes. If needed, reinstall
   the matching saved YAML with its original encryption key.

## Provenance

Adapted from the owner's working configurations and controller logs.
Community references include https://github.com/jeggleston1981/skyfandc,
https://github.com/Jagomeister/ESPHome-SkyFan-DC and
https://github.com/plains203/skyfandc. Review code provenance and permissions
before public distribution. No open-source licence is asserted here.
