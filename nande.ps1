[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [ValidateSet("start", "up", "stop", "down", "restart", "status", "ps", "logs", "health", "urls", "help")]
    [string]$Command = "start",

    [Parameter(Position = 1)]
    [string]$Service,

    [switch]$NoBuild
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path

$ServiceDefinitions = @(
    @{
        Name = "Dev Dashboard"
        Compose = "dev_dashboard"
        UrlKey = "DEV_DASHBOARD_URL"
        DefaultUrl = "http://127.0.0.1:8101"
        HealthPath = "/healthz/"
    },
    @{
        Name = "Knowledge System"
        Compose = "knowledge_system"
        UrlKey = "KNOWLEDGE_SYSTEM_URL"
        DefaultUrl = "http://127.0.0.1:8102"
        HealthPath = "/healthz/"
    },
    @{
        Name = "Knowledge Base"
        Compose = "knowledge_base"
        UrlKey = "KNOWLEDGE_BASE_URL"
        DefaultUrl = "http://127.0.0.1:8103"
        HealthPath = "/healthz/"
    },
    @{
        Name = "Team Task Manager"
        Compose = "team_task_manager"
        UrlKey = "TEAM_TASK_MANAGER_URL"
        DefaultUrl = "http://127.0.0.1:8104"
        HealthPath = "/healthz/"
    }
)

function Write-Step {
    param([string]$Message)
    Write-Host "==> $Message" -ForegroundColor Cyan
}

function Write-Ok {
    param([string]$Message)
    Write-Host "[ok] $Message" -ForegroundColor Green
}

function Write-Fail {
    param([string]$Message)
    Write-Host "[fail] $Message" -ForegroundColor Red
}

function Invoke-Compose {
    param([string[]]$ComposeArgs)
    & docker compose @ComposeArgs
    if ($LASTEXITCODE -ne 0) {
        throw "docker compose $($ComposeArgs -join ' ') failed with exit code $LASTEXITCODE"
    }
}

function Assert-DockerReady {
    if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
        throw "Docker CLI was not found. Install Docker Desktop and restart this terminal."
    }

    & docker info *> $null
    if ($LASTEXITCODE -ne 0) {
        throw "Docker is not running. Start Docker Desktop and retry."
    }
}

function Ensure-EnvFile {
    $envPath = Join-Path $Root ".env"
    $examplePath = Join-Path $Root ".env.example"

    if (-not (Test-Path $envPath)) {
        if (-not (Test-Path $examplePath)) {
            throw ".env is missing and .env.example was not found."
        }

        Copy-Item -LiteralPath $examplePath -Destination $envPath
        Write-Ok "Created .env from .env.example"
    }
}

function Get-EnvMap {
    $envPath = Join-Path $Root ".env"
    $map = @{}

    if (-not (Test-Path $envPath)) {
        return $map
    }

    foreach ($line in Get-Content -LiteralPath $envPath) {
        $trimmed = $line.Trim()
        if ($trimmed.Length -eq 0 -or $trimmed.StartsWith("#") -or -not $trimmed.Contains("=")) {
            continue
        }

        $parts = $trimmed.Split("=", 2)
        $key = $parts[0].Trim()
        $value = $parts[1].Trim().Trim('"').Trim("'")

        if ($key.Length -gt 0) {
            $map[$key] = $value
        }
    }

    return $map
}

function Get-ServiceUrl {
    param(
        [hashtable]$ServiceDefinition,
        [hashtable]$EnvMap
    )

    $key = $ServiceDefinition.UrlKey
    if ($EnvMap.ContainsKey($key) -and $EnvMap[$key]) {
        return $EnvMap[$key].TrimEnd("/")
    }

    return $ServiceDefinition.DefaultUrl
}

function Test-ServiceHealth {
    param(
        [hashtable]$ServiceDefinition,
        [hashtable]$EnvMap
    )

    $baseUrl = Get-ServiceUrl -ServiceDefinition $ServiceDefinition -EnvMap $EnvMap
    $healthUrl = "$baseUrl$($ServiceDefinition.HealthPath)"

    try {
        $response = Invoke-WebRequest -Uri $healthUrl -UseBasicParsing -TimeoutSec 5
        return @{
            Ok = ($response.StatusCode -ge 200 -and $response.StatusCode -lt 300)
            Url = $healthUrl
            Status = $response.StatusCode
            Error = $null
        }
    }
    catch {
        return @{
            Ok = $false
            Url = $healthUrl
            Status = $null
            Error = $_.Exception.Message
        }
    }
}

function Show-Urls {
    $envMap = Get-EnvMap
    Write-Host ""
    Write-Host "NANDE Ecosystem URLs:" -ForegroundColor Cyan

    foreach ($definition in $ServiceDefinitions) {
        $url = Get-ServiceUrl -ServiceDefinition $definition -EnvMap $envMap
        Write-Host ("  {0,-18} {1}" -f $definition.Name, $url)
    }
}

function Test-AllHealth {
    param([switch]$Quiet)

    $envMap = Get-EnvMap
    $allOk = $true

    foreach ($definition in $ServiceDefinitions) {
        $result = Test-ServiceHealth -ServiceDefinition $definition -EnvMap $envMap
        if ($result.Ok) {
            if (-not $Quiet) {
                Write-Ok "$($definition.Name) $($result.Url)"
            }
        }
        else {
            $allOk = $false
            if (-not $Quiet) {
                $detail = if ($result.Status) { "HTTP $($result.Status)" } else { $result.Error }
                Write-Fail "$($definition.Name) $($result.Url) $detail"
            }
        }
    }

    return $allOk
}

function Wait-AllHealth {
    param([int]$TimeoutSeconds = 180)

    Write-Step "Waiting for service health checks"
    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)

    while ((Get-Date) -lt $deadline) {
        if (Test-AllHealth -Quiet) {
            Test-AllHealth | Out-Null
            return
        }

        Start-Sleep -Seconds 3
    }

    Test-AllHealth | Out-Null
    throw "Timed out waiting for all services to become healthy."
}

function Start-Ecosystem {
    Assert-DockerReady
    Ensure-EnvFile

    $args = @("up", "-d")
    if (-not $NoBuild) {
        $args += "--build"
    }

    Write-Step "Starting NANDE Ecosystem"
    Invoke-Compose -ComposeArgs $args
    Wait-AllHealth
    Show-Urls
}

function Stop-Ecosystem {
    Assert-DockerReady
    Write-Step "Stopping NANDE Ecosystem"
    Invoke-Compose -ComposeArgs @("down")
}

function Show-Help {
    Write-Host @"
NANDE local orchestrator

Usage:
  .\nande                 Start everything in the background and wait for health
  .\nande start           Same as default
  .\nande start -NoBuild  Start without rebuilding images
  .\nande stop            Stop containers
  .\nande restart         Stop, then start
  .\nande status          Show compose status
  .\nande health          Check service health endpoints
  .\nande urls            Print local service URLs
  .\nande logs            Follow all logs
  .\nande logs <service>  Follow logs for one compose service

Compose services:
  postgres, dev_dashboard, knowledge_system, knowledge_base, team_task_manager
"@
}

try {
    Set-Location -LiteralPath $Root

    switch ($Command) {
        { $_ -in @("start", "up") } {
            Start-Ecosystem
            break
        }
        { $_ -in @("stop", "down") } {
            Stop-Ecosystem
            break
        }
        "restart" {
            Stop-Ecosystem
            Start-Ecosystem
            break
        }
        { $_ -in @("status", "ps") } {
            Assert-DockerReady
            Invoke-Compose -ComposeArgs @("ps")
            break
        }
        "logs" {
            Assert-DockerReady
            $args = @("logs", "-f", "--tail=120")
            if ($Service) {
                $args += $Service
            }
            Invoke-Compose -ComposeArgs $args
            break
        }
        "health" {
            $ok = Test-AllHealth
            if (-not $ok) {
                exit 1
            }
            break
        }
        "urls" {
            Show-Urls
            break
        }
        "help" {
            Show-Help
            break
        }
    }
}
catch {
    Write-Fail $_.Exception.Message
    exit 1
}
