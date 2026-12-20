$ErrorActionPreference = 'Stop'
$taskRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..')).Path
$taskPython = Join-Path $taskRoot '.local\triposr\venv\Scripts\python.exe'
$taskWorker = Join-Path $PSScriptRoot 'worker.py'
$taskLogs = Join-Path $taskRoot '.local\verification'
if (-not (Test-Path -LiteralPath $taskPython)) {
    throw 'TripoSR environment is not installed. See axiom/tools/triposr/README.md.'
}
if (Get-NetTCPConnection -LocalPort 8766 -State Listen -ErrorAction SilentlyContinue) {
    Write-Output 'A local worker is already listening on port 8766.'
    exit 0
}
New-Item -ItemType Directory -Path $taskLogs -Force | Out-Null
$taskProcess = Start-Process -FilePath $taskPython -ArgumentList @('-u', $taskWorker) -WorkingDirectory $taskRoot -WindowStyle Hidden -PassThru -RedirectStandardOutput (Join-Path $taskLogs 'triposr-worker.log') -RedirectStandardError (Join-Path $taskLogs 'triposr-worker-errors.log')
Write-Output "Local TripoSR worker started (process $($taskProcess.Id))."
