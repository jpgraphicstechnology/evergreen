@echo off
setlocal
powershell -NoProfile -Command "$root = [IO.Path]::GetFullPath('%~dp0..'); $target = [IO.Path]::GetFullPath((Join-Path $root 'build')); if ($target -ne ($root + '\build')) { throw 'Unexpected cleanup path' }; if (Test-Path -LiteralPath $target) { if ((Get-Item -LiteralPath $target).Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Refusing to remove a linked build directory' }; Remove-Item -LiteralPath $target -Recurse -Force }"
exit /b %errorlevel%
