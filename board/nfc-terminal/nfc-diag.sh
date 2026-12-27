#!/bin/sh
#
# NFC Diagnostic Script
# Run this on the target to debug NFC kernel driver and libnfc-nci
#

echo "=== NFC Diagnostic ==="
echo ""

echo "1. Kernel Module Status:"
if lsmod | grep -q nxpnfc; then
    echo "   nxpnfc_i2c module: LOADED"
    lsmod | grep nxpnfc
else
    echo "   nxpnfc_i2c module: NOT LOADED"
    echo "   Try: modprobe nxpnfc_i2c"
fi
echo ""

echo "2. Device Node:"
if [ -c /dev/nxpnfc ]; then
    echo "   /dev/nxpnfc: EXISTS"
    ls -la /dev/nxpnfc
else
    echo "   /dev/nxpnfc: NOT FOUND"
fi
echo ""

echo "3. I2C NFC Device (should show 28 or UU):"
if command -v i2cdetect >/dev/null 2>&1; then
    i2cdetect -y 1 2>/dev/null | grep -E "^20:|^10:"
else
    echo "   i2cdetect not found"
fi
echo ""

echo "4. GPIO Pin Status (controlled by kernel driver):"
if command -v gpioinfo >/dev/null 2>&1; then
    gpioinfo 2>/dev/null | grep -E "line\s+(5|6|7):" || echo "   GPIO 5/6/7 should be claimed by nxpnfc driver"
else
    echo "   gpioinfo not found"
fi
echo ""

echo "5. Kernel Messages (NFC driver):"
dmesg | grep -i "nfc\|i2c_read\|i2c_write" | tail -10
echo ""

echo "6. NFC Application Status (started by nfc-console on tty1):"
APP=nfcDemoApp
[ -x /usr/bin/nfc-lvgl-app ] && APP=nfc-lvgl-app
PID=$(pidof "$APP")
if [ -n "$PID" ]; then
    echo "   $APP: RUNNING (PID $PID)"
else
    echo "   $APP: NOT RUNNING"
fi
echo ""

echo "7. NFC Log (last 10 lines):"
if [ -f /tmp/nfc-lvgl-app.log ]; then
    tail -10 /tmp/nfc-lvgl-app.log
else
    echo "   /tmp/nfc-lvgl-app.log not found (only nfc-lvgl-app writes a log)"
fi
echo ""

echo "8. libnfc-nci Config:"
for conf in /etc/libnfc-nxp.conf /etc/libnfc-nci.conf; do
    if [ -f "$conf" ]; then
        echo "   $conf:"
        grep -E "^(NXP_TRANSPORT|NXP_NFC_DEV_NODE|POLLING_TECH_MASK|HOST_LISTEN_TECH_MASK|NFA_PROPRIETARY_CFG)=" "$conf"
    else
        echo "   $conf not found"
    fi
done
echo ""

echo "=== End of Diagnostic ==="
