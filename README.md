# SkyFan DC for ESPHome

Private ESP32-C3 pilot for the SKY1203 with light. Test one fan at a time.
No ESP8266 support in this revision. Keep all device keys outside Git.

## Build

Copy the repository under an ESPHome configuration directory. Adapt
examples/esp32-c3.yaml with a unique hostname, label and API key reference.
Keep the original encrypted API key when upgrading. Use ESPHome 2026.12.3
with encrypted OTA already offered or required. Run esphome config and
esphome compile against the device YAML before wireless installation.
The supplied private trial files expand the same packages for Device Builder.

## Behaviour

Five speeds use DP3 integers 1 through 5. DP2 selects Normal, Eco or Sleep.
DP1 controls power, DP8 direction and DP22 the timer. Light power, brightness
and colour use DP15, DP16 and DP19. Invalid feedback is ignored. The supported
colour steps are approximately 3000, 4000 and 5000 K. Power is estimated
from model tables. Sleep fan consumption is unknown.

This trial reports speed zero while off. The Start low preset distinguishes
a plain start (speed 1) from an explicit speed 5. A controller report never
sends a speed back to the fan. DP3 may arrive up to 300 ms before DP1.
The boot guard waits for DP1/3/8/15/16/19 and 150 ms of settling time.
If any are missing at eight seconds, release the guard without replaying
saved settings. Commands during startup may be missed. Only an ESP power-on
reset with a complete report applies saved power preferences.
The shared package
omits the web server and fallback hotspot. Keep the previous YAML for recovery.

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
