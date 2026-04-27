param(
  [switch]$NoOpen
)

$ErrorActionPreference = "Stop"

$appDirectory = Split-Path -Parent $MyInvocation.MyCommand.Path
$port = 8780
$url = "http://127.0.0.1:$port/login.html"

function Test-AppServerRunning {
  try {
    $response = Invoke-WebRequest -UseBasicParsing -Uri "http://127.0.0.1:$port/list.html" -TimeoutSec 2
    return (
      $response.StatusCode -eq 200 -and
      $response.Content.Contains("js/list.js") -and
      $response.Content.Contains("summary-monthly-cost")
    )
  } catch {
    return $false
  }
}

function Test-LocalPortInUse {
  param([int]$Port)

  $client = [System.Net.Sockets.TcpClient]::new()
  try {
    $connect = $client.BeginConnect("127.0.0.1", $Port, $null, $null)
    if (-not $connect.AsyncWaitHandle.WaitOne(300, $false)) {
      return $false
    }

    $client.EndConnect($connect)
    return $true
  } catch {
    return $false
  } finally {
    $client.Close()
  }
}

function Get-PythonCommand {
  $python = Get-Command python -ErrorAction SilentlyContinue
  if ($python) {
    return @{
      FilePath = $python.Source
      Arguments = @("-m", "http.server", "$port", "--bind", "127.0.0.1")
    }
  }

  $pyLauncher = Get-Command py -ErrorAction SilentlyContinue
  if ($pyLauncher) {
    return @{
      FilePath = $pyLauncher.Source
      Arguments = @("-3", "-m", "http.server", "$port", "--bind", "127.0.0.1")
    }
  }

  throw "Python was not found. Install Python or add it to PATH."
}

if (Test-LocalPortInUse -Port $port) {
  if (-not (Test-AppServerRunning)) {
    throw "Port $port is already in use by another application. Stop it, then run start-app.bat again."
  }
} else {
  $pythonCommand = Get-PythonCommand
  Start-Process `
    -FilePath $pythonCommand.FilePath `
    -ArgumentList $pythonCommand.Arguments `
    -WorkingDirectory $appDirectory `
    -WindowStyle Hidden | Out-Null

  Start-Sleep -Milliseconds 800

  if (-not (Test-AppServerRunning)) {
    throw "The local app server did not start correctly."
  }
}

if ($NoOpen) {
  Write-Output $url
} else {
  Start-Process $url
}
