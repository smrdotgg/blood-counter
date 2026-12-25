$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

$url = 'https://github.com/smrdotgg/blood-counter/releases/latest/download/blood-counter-windows-x64.zip'
$dir = Join-Path $env:LOCALAPPDATA 'Programs\BloodCounter'
$exe = Join-Path $dir 'blood-counter.exe'
$zip = Join-Path $env:TEMP 'blood-counter-windows-x64.zip'

Invoke-WebRequest -UseBasicParsing $url -OutFile $zip
Invoke-WebRequest -UseBasicParsing "$url.sha256" -OutFile "$zip.sha256"
if ((Get-FileHash $zip -Algorithm SHA256).Hash -ne (Get-Content "$zip.sha256" -Raw).Trim()) {
    throw 'Checksum mismatch, nothing was installed.'
}

Get-Process blood-counter -ErrorAction SilentlyContinue | Stop-Process -PassThru | Wait-Process
Expand-Archive -Force $zip $dir
Remove-Item $zip, "$zip.sha256"

$lnk = (New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path ([Environment]::GetFolderPath('Programs')) 'Blood Counter.lnk'))
$lnk.TargetPath = $exe
$lnk.Save()

Write-Host "Installed Blood Counter to $exe"
Start-Process $exe
