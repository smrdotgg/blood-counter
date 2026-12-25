$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

$base = 'https://github.com/smrdotgg/blood-counter/releases/latest/download'
$dir = Join-Path $env:LOCALAPPDATA 'Programs\BloodCounter'
$exe = Join-Path $dir 'blood-counter.exe'
$tmp = "$exe.download"

New-Item -ItemType Directory -Force -Path $dir | Out-Null
Invoke-WebRequest -UseBasicParsing "$base/blood-counter.exe" -OutFile $tmp
Invoke-WebRequest -UseBasicParsing "$base/blood-counter.exe.sha256" -OutFile "$tmp.sha256"
$want = (Get-Content "$tmp.sha256" -Raw).Trim()
Remove-Item "$tmp.sha256"
if ((Get-FileHash $tmp -Algorithm SHA256).Hash -ne $want) {
    Remove-Item $tmp
    throw 'Checksum mismatch, nothing was installed.'
}
Move-Item -Force $tmp $exe

$lnk = (New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path ([Environment]::GetFolderPath('Programs')) 'Blood Counter.lnk'))
$lnk.TargetPath = $exe
$lnk.Save()

Write-Host "Installed Blood Counter to $exe"
Start-Process $exe
