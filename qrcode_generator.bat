@echo off
REM Single-file loop: press ESC to exit, any other key to generate QR

:menu
cls
echo Press ESC to exit, or press any other key to generate a QR code.
REM Use PowerShell to read a single keypress without echo and without beep
powershell -NoProfile -Command " $k = [console]::ReadKey($true); if ($k.Key -eq 'Escape') { exit 0 } else { exit 1 }"
if %ERRORLEVEL%==0 goto :eof

REM Generate QR code (this is the working PowerShell one-liner you confirmed)
powershell -NoProfile -ExecutionPolicy Bypass -Command "Add-Type -AssemblyName System.Windows.Forms; $text = Read-Host 'Enter text or URL to encode'; if([string]::IsNullOrWhiteSpace($text)){ Write-Host 'No text entered. Returning to menu.'; Start-Sleep -Seconds 1; exit }; $dllPath = Join-Path $env:TEMP 'QRCoder.dll'; if(-not (Test-Path $dllPath)){ Write-Host 'Downloading QRCoder DLL...'; $nupkg = Join-Path $env:TEMP 'QRCoder.nupkg'; Invoke-WebRequest 'https://www.nuget.org/api/v2/package/QRCoder/1.7.0' -OutFile $nupkg; Add-Type -AssemblyName System.IO.Compression.FileSystem; [System.IO.Compression.ZipFile]::ExtractToDirectory($nupkg,$env:TEMP); $lib = Get-ChildItem -Path $env:TEMP -Recurse -Filter 'QRCoder.dll' | Select-Object -First 1; Copy-Item $lib.FullName $dllPath -Force; Remove-Item $nupkg -Force }; Add-Type -Path $dllPath; $qrGen = New-Object QRCoder.QRCodeGenerator; $qrData = $qrGen.CreateQrCode($text,[QRCoder.QRCodeGenerator+ECCLevel]::Q); $qr = New-Object QRCoder.QRCode $qrData; $bitmap = $qr.GetGraphic(20); $dialog = New-Object System.Windows.Forms.SaveFileDialog; $dialog.InitialDirectory = [Environment]::GetFolderPath('MyPictures'); $dialog.Filter = 'PNG Files (*.png)|*.png'; $dialog.FileName = ''; if($dialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK){ Write-Host 'No file selected. Returning to menu.'; Start-Sleep -Seconds 1; exit }; $out = $dialog.FileName; $bitmap.Save($out,[System.Drawing.Imaging.ImageFormat]::Png); Write-Host 'Generated QR code saved to:' $out; Start-Sleep -Seconds 2"

goto menu