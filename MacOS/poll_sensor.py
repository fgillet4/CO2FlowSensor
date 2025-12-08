#!/usr/bin/env python3

import serial
import time

PORT = "/dev/cu.usbserial-BG0001LK"
BAUD = 19200
UNIT_ID = "A"

print(f"Attempting to connect to {PORT}...")
try:
    ser = serial.Serial(PORT, BAUD, timeout=1, bytesize=8, parity='N', stopbits=1)
    print(f"Connected to {PORT} at {BAUD} baud")
    print("OMEGA FMA-1600A Flow Meter - Polling Mode")
    print("-" * 80)
    
    ser.reset_input_buffer()
    time.sleep(0.5)
    
    print("Sending poll command...")
    
    while True:
        # Send unit ID + carriage return to poll the device
        ser.write(f"{UNIT_ID}\r".encode('ascii'))
        
        # Wait for response
        time.sleep(0.2)
        
        if ser.in_waiting > 0:
            raw_data = ser.read(ser.in_waiting)
            
            try:
                line = raw_data.decode('ascii', errors='ignore').strip()
                if line:
                    print(f"Response: {line}")
            except:
                print(f"HEX: {raw_data.hex()}")
        else:
            print("No response")
        
        time.sleep(1)
        
except KeyboardInterrupt:
    print("\n\nStopped by user")
except Exception as e:
    print(f"\nError: {e}")
    import traceback
    traceback.print_exc()
finally:
    if 'ser' in locals() and ser.is_open:
        ser.close()
        print("Serial port closed")
