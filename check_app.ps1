Set-Location -Path 'e:\Dropbox\GitHub\SysMaster-Pro\build\windows\x64\runner\Release'
Write-Host '当前目录: ' (Get-Location)
if (Test-Path -Path '.\sysmaster_pro.exe') {
    Write-Host '找到可执行文件，尝试运行...'
    Start-Process -FilePath '.\sysmaster_pro.exe' -Wait -PassThru
} else {
    Write-Host '未找到可执行文件'
    ls -Force
}