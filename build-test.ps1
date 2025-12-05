#!/usr/bin/env pwsh
# Test script
# Used to run project's static code analysis and tests

param(
    [switch]$Analyze = $false,  # Whether to run static code analysis
    [switch]$UnitTest = $true,  # Whether to run unit tests
    [switch]$Coverage = $false,  # Whether to generate coverage report
    [string]$TestPattern = "**/*_test.dart"  # Test file match pattern
)

# Define project root directory
$ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Definition

Write-Host "Starting to run project tests..." -ForegroundColor Cyan

# Run static code analysis
if ($Analyze) {
    Write-Host "Running static code analysis..." -ForegroundColor Yellow
    flutter analyze
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Static code analysis passed" -ForegroundColor Green
    } else {
        Write-Host "✗ Static code analysis failed" -ForegroundColor Red
        exit 1
    }
}

# Run unit tests
if ($UnitTest) {
    Write-Host "Running unit tests..." -ForegroundColor Yellow
    
    $TestCommand = "flutter test"
    
    # If a test file match pattern is specified
    if ($TestPattern -ne "**/*_test.dart") {
        $TestCommand += " --test-randomize-ordering-seed random -r expanded $TestPattern"
    } else {
        $TestCommand += " --test-randomize-ordering-seed random -r expanded"
    }
    
    # If coverage report is needed
    if ($Coverage) {
        $TestCommand += " --coverage"
    }
    
    # Execute test command
    Invoke-Expression $TestCommand
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Unit tests passed" -ForegroundColor Green
        
        # If coverage report is generated, show coverage information
        if ($Coverage -and (Test-Path -Path "$ProjectRoot\coverage\lcov.info")) {
            Write-Host "Generating coverage report..." -ForegroundColor Yellow
            # Generate HTML coverage report using lcov tool (if available)
            if (Get-Command "genhtml" -ErrorAction SilentlyContinue) {
                genhtml "$ProjectRoot\coverage\lcov.info" -o "$ProjectRoot\coverage\html"
                if ($LASTEXITCODE -eq 0) {
                    Write-Host "✓ Coverage report generated: $ProjectRoot\coverage\html\index.html" -ForegroundColor Green
                }
            } else {
                Write-Host "⚠ lcov tool not installed, cannot generate HTML coverage report" -ForegroundColor Yellow
            }
        }
    } else {
        Write-Host "✗ Unit tests failed" -ForegroundColor Red
        exit 1
    }
}

Write-Host "Project tests completed!" -ForegroundColor Cyan
