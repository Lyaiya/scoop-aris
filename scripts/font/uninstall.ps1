param(
    [Parameter(Mandatory = $true)]
    [string]$Dir,
    [Parameter(Mandatory = $true)]
    [string]$App,
    [switch]$Global,
    [string]$Cmd,
    [string]$Filter = '*.ttf'
)

$fontInstallDir = if ($Global) { "$env:windir\Fonts" } else { "$env:LOCALAPPDATA\Microsoft\Windows\Fonts" }
$registryRoot = if ($Global) { 'HKLM' } else { 'HKCU' }
$registryKey = "${registryRoot}:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts"

Get-ChildItem -LiteralPath $Dir -Filter $Filter -File -Recurse | ForEach-Object {
    $fontType = if ($_.Extension -ieq '.otf') { ' (OpenType)' } else { ' (TrueType)' }
    Remove-ItemProperty -Path $registryKey -Name $_.Name.Replace($_.Extension, $fontType) -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path $fontInstallDir $_.Name) -Force -ErrorAction SilentlyContinue
}

if ($Cmd -eq 'uninstall') {
    Write-Host "The '$App' Font family has been uninstalled and will not be present after restarting your computer." -ForegroundColor Magenta
}
