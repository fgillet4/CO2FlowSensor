Author: Francis Gillet
Date: 12/08/2025
Lab: Liyang's Lignin Lab

Remember to change the file path for that specific machine

To use this flowmeter

Set the ID to be @ on the actualy flowmeter itself, this makes the data comm streaming

Then install the driver from the zip file after that the COM port will show up

run this command in windows powershell 
[System.IO.Ports.SerialPort]::GetPortNames()

to find the correct COM port for the flowmeter

edit the code FlowMeter_Logger.ps1 and put in the correct COM and baud rate, I set it to 9600 on the flowmeter

run StartLogger.bat

it should start logging the flow data, and save the data into a text file