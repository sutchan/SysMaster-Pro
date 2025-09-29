# SysMaster Pro 安装包构建脚本
# 需要: PowerShell 7+, .NET 6.0 SDK, WiX Toolset

param (
    [string]$Configuration = "Release",
    [string]$OutputDir = ".\dist",
    [string]$Version = "1.0.0"
)

# 1. 清理输出目录
if (Test-Path $OutputDir) {
    Remove-Item $OutputDir -Recurse -Force
}
New-Item -ItemType Directory -Path $OutputDir | Out-Null

# 2. 发布应用程序
dotnet publish -c $Configuration -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true `
    -p:PublishTrimmed=true -p:SelfContained=false -r win-x64 `
    -p:Version=$Version -o "$OutputDir\app"

# 3. 检查WiX工具集是否安装
$wixPath = "$env:WIX\bin"
if (-not (Test-Path $wixPath)) {
    Write-Error "WiX Toolset未安装，请从 https://wixtoolset.org/ 下载安装"
    exit 1
}

# 4. 创建WiX安装包
$productName = "SysMaster Pro"
$manufacturer = "SysMaster Team"
$upgradeCode = "{47C8D8F2-6F9A-4E63-8C2D-8F3E7A8B9C10}" # 产品升级GUID

# 生成WiX项目文件
$wxsContent = @"
<?xml version='1.0' encoding='UTF-8'?>
<Wix xmlns='http://schemas.microsoft.com/wix/2006/wi'>
    <Product Id='*' Name='$productName' Version='$Version' Manufacturer='$manufacturer' UpgradeCode='$upgradeCode'>
        <Package InstallerVersion='200' Compressed='yes' InstallScope='perMachine' />
        <MajorUpgrade DowngradeErrorMessage='已安装更高版本，无法继续安装。' />
        <MediaTemplate EmbedCab='yes' />

        <Feature Id='ProductFeature' Title='$productName' Level='1'>
            <ComponentGroupRef Id='ProductComponents' />
        </Feature>
    </Product>

    <Fragment>
        <Directory Id='TARGETDIR' Name='SourceDir'>
            <Directory Id='ProgramFilesFolder'>
                <Directory Id='INSTALLFOLDER' Name='$productName'>
                    <Directory Id='languages' Name='languages' />
                </Directory>
            </Directory>
            <Directory Id='ProgramMenuFolder'>
                <Directory Id='ApplicationProgramsFolder' Name='$productName' />
            </Directory>
        </Directory>
    </Fragment>

    <Fragment>
        <ComponentGroup Id='ProductComponents' Directory='INSTALLFOLDER'>
            <Component Id='ApplicationFiles' Guid='{F3E2D1A7-B8C9-4F56-9E7A-8D6C5B4A3F2E}'>
                <File Id='SysMasterPro.exe' Source='$OutputDir\app\SysMasterPro.exe' KeyPath='yes' />
                <File Id='config.json' Source='$OutputDir\app\config.json' />
                <CreateFolder Directory='INSTALLFOLDER' />
                <CreateFolder Directory='languages' />
                <File Id='strings.pot' Source='languages\strings.pot' Name='strings.pot' DiskId='1' />
                <File Id='strings.en.po' Source='languages\strings.en.po' Name='strings.en.po' DiskId='1' />
            </Component>
            <Component Id='ApplicationShortcut' Guid='{A4B5C6D7-E8F9-4A3B-8C9D-7E6F5D4C3B2A}'>
                <Shortcut Id='ApplicationStartMenuShortcut' Directory='ApplicationProgramsFolder' 
                          Name='$productName' Description='系统管理与优化工具' 
                          Target='[INSTALLFOLDER]SysMasterPro.exe' WorkingDirectory='INSTALLFOLDER' />
                <RemoveFolder Id='ApplicationProgramsFolder' On='uninstall' />
                <RegistryValue Root='HKCU' Key='Software\$manufacturer\$productName' 
                              Name='installed' Type='integer' Value='1' KeyPath='yes' />
            </Component>
        </ComponentGroup>
    </Fragment>
</Wix>
"@

Set-Content -Path "$OutputDir\installer.wxs" -Value $wxsContent

# 5. 构建MSI安装包
& "$wixPath\candle.exe" "$OutputDir\installer.wxs" -out "$OutputDir\installer.wixobj"
& "$wixPath\light.exe" "$OutputDir\installer.wixobj" -out "$OutputDir\SysMasterPro_$Version.msi"

Write-Host "安装包构建完成: $OutputDir\SysMasterPro_$Version.msi" -ForegroundColor Green