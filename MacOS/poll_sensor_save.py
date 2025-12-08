#!/usr/bin/env python3

import serial
import time
import csv
from datetime import datetime
import os

PORT = "/dev/cu.usbserial-BG0001LK"
BAUD = 19200
UNIT_ID = "A"

# Create data directory if it doesn't exist
DATA_DIR = "sensor_data"
if not os.path.exists(DATA_DIR):
    os.makedirs(DATA_DIR)

# Generate filenames with timestamp
timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
raw_filename = f"{DATA_DIR}/flow_data_raw_{timestamp}.txt"
csv_filename = f"{DATA_DIR}/flow_data_{timestamp}.csv"

print(f"Attempting to connect to {PORT}...")
try:
    ser = serial.Serial(PORT, BAUD, timeout=1, bytesize=8, parity='N', stopbits=1)
    print(f"Connected to {PORT} at {BAUD} baud")
    print("OMEGA FMA-1600A Flow Meter - Data Logger")
    print("-" * 80)
    print(f"Saving raw data to: {raw_filename}")
    print(f"Saving CSV data to: {csv_filename}")
    print("-" * 80)
    
    ser.reset_input_buffer()
    time.sleep(0.5)
    
    # Open files for writing
    raw_file = open(raw_filename, 'w')
    csv_file = open(csv_filename, 'w', newline='')
    csv_writer = csv.writer(csv_file)
    
    # Write CSV header
    csv_writer.writerow(['Timestamp', 'Unit_ID', 'Pressure_PSIA', 'Temperature_C', 
                         'Volumetric_Flow_CCM', 'Mass_Flow_SCCM', 'Gas'])
    
    print("Starting data collection... (Press Ctrl+C to stop)")
    print("-" * 80)
    
    reading_count = 0
    
    while True:
        # Send unit ID + carriage return to poll the device
        ser.write(f"{UNIT_ID}\r".encode('ascii'))
        
        # Wait for response
        time.sleep(0.2)
        
        if ser.in_waiting > 0:
            raw_data = ser.read(ser.in_waiting)
            
            try:
                line = raw_data.decode('ascii', errors='ignore').strip()
                if line and line.startswith(UNIT_ID):
                    # Get current timestamp
                    current_time = datetime.now().strftime("%Y-%m-%d %H:%M:%S.%f")[:-3]
                    
                    # Save raw data to text file
                    raw_file.write(f"{current_time} | {line}\n")
                    raw_file.flush()  # Ensure data is written immediately
                    
                    # Parse the data
                    # Format: A +014.57 +028.46 +00.000 +00.000    CO2
                    parts = line.split()
                    if len(parts) >= 6:
                        unit_id = parts[0]
                        pressure = parts[1]
                        temperature = parts[2]
                        vol_flow = parts[3]
                        mass_flow = parts[4]
                        gas = parts[5]
                        
                        # Write to CSV
                        csv_writer.writerow([current_time, unit_id, pressure, temperature, 
                                           vol_flow, mass_flow, gas])
                        csv_file.flush()  # Ensure data is written immediately
                        
                        reading_count += 1
                        print(f"[{reading_count:04d}] {current_time} | {line}")
                    else:
                        print(f"Unexpected format: {line}")
                        
            except Exception as e:
                print(f"Error parsing data: {e}")
        else:
            print("No response")
        
        time.sleep(1)
        
except KeyboardInterrupt:
    print("\n" + "=" * 80)
    print("Stopped by user")
    print(f"Total readings collected: {reading_count}")
    print(f"Raw data saved to: {raw_filename}")
    print(f"CSV data saved to: {csv_filename}")
    print("=" * 80)
except Exception as e:
    print(f"\nError: {e}")
    import traceback
    traceback.print_exc()
finally:
    # Close serial port
    if 'ser' in locals() and ser.is_open:
        ser.close()
        print("Serial port closed")
    
    # Close files
    if 'raw_file' in locals():
        raw_file.close()
    if 'csv_file' in locals():
        csv_file.close()
