# Log File path
$logDir = "C:\Users\Francis\OmegaFlowMeter\FlowMeter_Logs"
$logFile = "$logDir\FlowData_$(Get-Date -Format 'yyyyMMdd_HHmmss').txt"

# Create log directory
New-Item -ItemType Directory -Force -Path $logDir | Out-Null

# Configure Serial port - CHANGED TO 9600 BAUD TO MATCH DEVICE
$port = New-Object System.IO.Ports.SerialPort COM4,9600,None,8,One
$port.ReadTimeout = 1000

$port.Open()
Write-Host "Logging to $logFile... (Press Ctrl+C to stop)"
Write-Output "Timestamp`tPressure(psia)`tTemp(C)`tVolFlow(mL/min)`tMassFlow(SCCM)`tGas" | Out-File $logFile

$buffer = ""
while ($true) {
    $buffer += $port.ReadExisting()
    
    # Improved newline handling
    if ($buffer -match "[\r\n]") {
        $lines = $buffer -split "[\r\n]+", 0, "RegexMatch"
        $buffer = $lines[-1]
        
        foreach ($rawData in $lines[0..($lines.Count-2)]) {
            # UPDATED REGEX TO MATCH ACTUAL DATA FORMAT
            if ($rawData -match '\s*\+([\d.]+)\s*\+([\d.]+)\s*\+([\d.]+)\s*\+([\d.]+)\s*(\w+)') {
                $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss.fff"
                $line = "$timestamp`t$($matches[1])`t$($matches[2])`t$($matches[3])`t$($matches[4])`t$($matches[5])"
                $line | Out-File $logFile -Append
                Write-Host $line
            }
            # Add debug output for unmatched data
            elseif ($rawData.Trim()) {
                Write-Host "NO MATCH: $rawData"
            }
        }
    }
    Start-Sleep -Milliseconds 100
}

$port.Close()
Write-Host "Logging stopped. Data saved to $logFile"