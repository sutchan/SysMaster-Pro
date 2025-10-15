$content = Get-Content -Path "lib/utils/base_config_manager.dart"
for ($i = 99; $i -le 109; $i++) {
    Write-Host "$($i+1): $($content[$i])"
}