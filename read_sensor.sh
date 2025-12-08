#!/bin/bash

PORT="/dev/tty.usbserial-BG0001LK"
BAUD=9600

echo "Reading from CO2 Flow Sensor on $PORT at $BAUD baud"
echo "Press Ctrl+C to stop"
echo "----------------------------------------"

stty -f $PORT $BAUD cs8 -cstopb -parenb raw -echo

timeout 5 cat $PORT &
CAT_PID=$!

sleep 0.5
echo "Sending query commands..."
echo -e "\r\n" > $PORT
sleep 0.5
echo "Z" > $PORT
sleep 0.5
echo "K 2" > $PORT

wait $CAT_PID 2>/dev/null

echo ""
echo "If no data appeared, the sensor may:"
echo "- Require different initialization commands"
echo "- Use different baud rate (try 19200, 38400, 115200)"
echo "- Need hardware flow control enabled"
