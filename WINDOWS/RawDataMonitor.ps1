# Simple COM Port Monitor
$port = New-Object System.IO.Ports.SerialPort COM4,9600,None,8,One
$port.ReadTimeout = 1000

try {
    $port.Open()
    Write-Host "Raw Data Monitor (COM4, 9600 baud) - Press Ctrl+C to stop"
    Write-Host "=========================================================="
    
    while ($true) {
        $data = $port.ReadExisting()
        if ($data) {
            Write-Host $data -NoNewline
        }
        Start-Sleep -Milliseconds 100
    }
}
finally {
    if ($port.IsOpen) { $port.Close() }
}