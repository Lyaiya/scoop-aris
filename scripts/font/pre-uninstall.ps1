param(
    [Parameter(Mandatory = $true)]
    [string]$Dir,
    [Parameter(Mandatory = $true)]
    [string]$App,
    [switch]$Global,
    [string]$Filter = '*.ttf'
)

$fontInstallDir = if ($Global) { "$env:windir\Fonts" } else { "$env:LOCALAPPDATA\Microsoft\Windows\Fonts" }

Get-ChildItem -LiteralPath $Dir -Filter $Filter -File -Recurse | ForEach-Object {
    $installedFont = Join-Path $fontInstallDir $_.Name
    if (Test-Path -LiteralPath $installedFont) {
        try {
            Rename-Item -LiteralPath $installedFont -NewName $_.Name -ErrorAction Stop
        } catch {
            Write-Host ''
            Write-Host ' Error ' -BackgroundColor DarkRed -ForegroundColor White -NoNewline
            Write-Host ''
            Write-Host " Cannot uninstall '$App' font." -ForegroundColor DarkRed
            Write-Host ''
            Write-Host ' Reason ' -BackgroundColor DarkCyan -ForegroundColor White -NoNewline
            Write-Host ''
            Write-Host " The '$App' font is currently being used by another application," -ForegroundColor DarkCyan
            Write-Host ' so it cannot be deleted.' -ForegroundColor DarkCyan
            Write-Host ''
            Write-Host ' Suggestion ' -BackgroundColor Magenta -ForegroundColor White -NoNewline
            Write-Host ''
            Write-Host " Close all applications that are using '$App' font (e.g. vscode)," -ForegroundColor Magenta
            Write-Host ' and then try again.' -ForegroundColor Magenta
            Write-Host ''
            exit 1
        }
    }
}
