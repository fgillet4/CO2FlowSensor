# Log File paths
$logDir = "C:\Users\Francis\OmegaFlowMeter\FlowMeter_Logs"
$rawLogFile = "$logDir\FlowData_Raw_$(Get-Date -Format 'yyyyMMdd_HHmmss').txt"
$avgLogFile = "$logDir\FlowData_1MinAvg_$(Get-Date -Format 'yyyyMMdd_HHmmss').txt"

# Create log directory
New-Item -ItemType Directory -Force -Path $logDir | Out-Null

# Configure Serial port
$port = New-Object System.IO.Ports.SerialPort COM4,9600,None,8,One
$port.ReadTimeout = 1000

# Averaging variables
$dataPoints = [System.Collections.Generic.List[object]]::new()
$lastAvgTime = $null
$avgInterval = 60  # Seconds between averages

try {
    $port.Open()
    Write-Host "Logging to $rawLogFile and $avgLogFile... (Press Ctrl+C to stop)"
    
    # Write headers
    "Timestamp`tPressure(psia)`tTemp(C)`tVolFlow(mL/min)`tMassFlow(SCCM)`tGas" | Out-File $rawLogFile
    "IntervalEnd`tAvgPressure`tAvgTemp`tAvgVolFlow`tAvgMassFlow`tGas" | Out-File $avgLogFile

    $buffer = ""
    $lastAvgTime = [DateTime]::Now
    
    while ($true) {
        # Read data from port
        $buffer += $port.ReadExisting()
        
        # Process complete lines
        if ($buffer -match "[\r\n]") {
            $lines = $buffer -split "[\r\n]+", 0, "RegexMatch"
            $buffer = $lines[-1]
            
            foreach ($rawData in $lines[0..($lines.Count-2)]) {
                if ($rawData -match '\s*\+([\d.]+)\s*\+([\d.]+)\s*\+([\d.]+)\s*\+([\d.]+)\s*(\w+)') {
                    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss.fff"
                    $pressure = [double]$matches[1]
                    $temp = [double]$matches[2]
                    $volFlow = [double]$matches[3]
                    $massFlow = [double]$matches[4]
                    $gas = $matches[5]
                    
                    # Log raw data
                    $rawLine = "$timestamp`t$pressure`t$temp`t$volFlow`t$massFlow`t$gas"
                    $rawLine | Out-File $rawLogFile -Append
                    
                    # Store for averaging
                    $dataPoints.Add([PSCustomObject]@{
                        Time = [DateTime]::Now
                        Pressure = $pressure
                        Temperature = $temp
                        VolFlow = $volFlow
                        MassFlow = $massFlow
                    })
                }
            }
        }
        
        # Calculate and log 1-minute averages
        $now = [DateTime]::Now
        if (($now - $lastAvgTime).TotalSeconds -ge $avgInterval) {
            if ($dataPoints.Count -gt 0) {
                # Calculate averages
                $avgPressure = ($dataPoints | Measure-Object -Property Pressure -Average).Average
                $avgTemp = ($dataPoints | Measure-Object -Property Temperature -Average).Average
                $avgVolFlow = ($dataPoints | Measure-Object -Property VolFlow -Average).Average
                $avgMassFlow = ($dataPoints | Measure-Object -Property MassFlow -Average).Average
                
                # Log averages
                $avgLine = "$($now.ToString('yyyy-MM-dd HH:mm:ss'))`t" +
                    "$([math]::Round($avgPressure, 4))`t" +
                    "$([math]::Round($avgTemp, 4))`t" +
                    "$([math]::Round($avgVolFlow, 4))`t" +
                    "$([math]::Round($avgMassFlow, 4))`t$gas"
                
                $avgLine | Out-File $avgLogFile -Append
                Write-Host "1-MIN AVG: $avgLine"
                
                # Reset for next interval
                $dataPoints.Clear()
            }
            $lastAvgTime = $now
        }
        
        Start-Sleep -Milliseconds 100
    }
}
catch {
    Write-Host "ERROR: $($_.Exception.Message)"
}
finally {
    if ($port -and $port.IsOpen) { 
        $port.Close()
        Write-Host "Port closed."
    }
    Write-Host "Logging stopped. Data saved to:"
    Write-Host "- Raw data: $rawLogFile"
    Write-Host "- Averages: $avgLogFile"
}