# OMEGA FMA-1600A Flow Meter - macOS Setup

## Overview
Python scripts for reading data from the OMEGA FMA-1600A CO2 Flow Meter on macOS.

## Prerequisites

1. **Install Python 3** (if not already installed):
   ```bash
   brew install python3
   ```

2. **Install VDA Drivers** (Required for USB-to-Serial communication):
   - Download from: https://www.ftdichip.com/Drivers/VCP.htm
   - Install the macOS VCP driver
   - **Restart your Mac** after installation
   - Inside the folder is also the dmg if the link doesnt work

## Setup Virtual Environment (Recommended)

1. **Create virtual environment:**
   ```bash
   cd MacOS
   python3 -m venv venv
   ```

2. **Activate virtual environment:**
   ```bash
   source venv/bin/activate
   ```

3. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

4. **When done, deactivate:**
   ```bash
   deactivate
   ```

## Quick Install (Without Virtual Environment)

```bash
pip3 install -r requirements.txt
```

## Finding Your Device Port

After connecting the sensor via USB, find the port:
```bash
ls /dev/cu.*
```

Look for something like `/dev/cu.usbserial-BG0001LK`

## Configuration

The sensor is configured with:
- **Baud Rate:** 19200
- **Unit ID:** A
- **Data Bits:** 8
- **Parity:** None
- **Stop Bits:** 1

## Available Scripts

### 1. `poll_sensor.py` ⭐ RECOMMENDED
Polls the sensor every second for flow data (display only).

**Usage:**
```bash
python3 poll_sensor.py
```

**Output Format:**
```
A +014.57 +028.46 +00.000 +00.000    CO2
  [Press] [Temp]  [Vol]   [Mass]    [Gas]
```

**To Stop:** Press `Ctrl+C`

### 2. `poll_sensor_save.py` 📊 DATA LOGGING
Polls the sensor and saves data to both text and CSV files in real-time.

**Usage:**
```bash
python3 poll_sensor_save.py
```

**Output Files:**
- `sensor_data/flow_data_raw_YYYYMMDD_HHMMSS.txt` - Raw data with timestamps
- `sensor_data/flow_data_YYYYMMDD_HHMMSS.csv` - Parsed CSV for Excel

**CSV Columns:**
- Timestamp
- Unit_ID
- Pressure_PSIA
- Temperature_C
- Volumetric_Flow_CCM
- Mass_Flow_SCCM
- Gas

**To Stop:** Press `Ctrl+C` (files are saved automatically)

### 3. `read_streaming.py`
Puts the sensor in streaming mode (continuous data output).

**Usage:**
```bash
python3 read_streaming.py
```

### 4. `test_port.py`
Tests serial port connectivity.

**Usage:**
```bash
python3 test_port.py
```

## Important: Taring the Sensor

Before taking measurements, you should "tare" (zero) the sensor:

1. Ensure **NO flow** through the sensor
2. Send the tare command:
   ```bash
   python3 -c "import serial; s = serial.Serial('/dev/cu.usbserial-BG0001LK', 19200); s.write(b'Av\r'); s.close()"
   ```
3. Or use the sensor's menu: `MENU → TARES → TARE FLOW`

## Data Format

The sensor returns data in the format:
```
A +014.57 +028.46 +00.000 +00.000    CO2
│    │       │       │       │        └─ Gas type
│    │       │       │       └────────── Mass flow (SCCM)
│    │       │       └────────────────── Volumetric flow (CCM)
│    │       └────────────────────────── Temperature (°C)
│    └────────────────────────────────── Pressure (PSIA)
└─────────────────────────────────────── Unit ID
```

## Troubleshooting

### "No such file or directory" error
- Check your USB connection
- Verify the port with `ls /dev/cu.*`
- Update the `PORT` variable in the script

### "Permission denied" error
```bash
sudo python3 poll_sensor.py
```

### No response from sensor
1. Verify baud rate is 19200
2. Check that Unit ID is set to 'A' on the device
3. Try restarting the sensor
4. Check USB cable connection

### Sensor not detected after Mac restart
- Reinstall VDA drivers
- Disconnect and reconnect the USB cable
- Check System Preferences → Security & Privacy for blocked drivers

## Serial Commands

You can send commands directly to the sensor:

| Command | Description |
|---------|-------------|
| `A`     | Poll for one reading |
| `Av`    | Tare flow (zero with no flow) |
| `A@=@`  | Enter streaming mode |
| `@@=A`  | Exit streaming mode |
| `Ag8`   | Change gas to Nitrogen (gas #8) |
| `Ag4`   | Change gas to CO2 (gas #4) |

## Additional Resources

- Full manual: `../M3704.pdf`
- OMEGA Support: https://www.omega.com
- Gas list: See manual page 25
- Serial commands: See manual page 18-21

## Notes

- Default gas on startup: CO2
- Units: SCCM (Standard Cubic Centimeters per Minute)
- The sensor updates 1000 times per second internally
- Display updates 10 times per second
