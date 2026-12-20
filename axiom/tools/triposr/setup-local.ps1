$ErrorActionPreference = 'Stop'
$taskRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..')).Path
$taskData = Join-Path $taskRoot '.local\triposr'
$taskSource = Join-Path $taskData 'source'
$taskPython = Join-Path $taskData 'venv\Scripts\python.exe'
New-Item -ItemType Directory -Path $taskData -Force | Out-Null
if (-not (Test-Path -LiteralPath $taskPython)) {
    python -m venv (Join-Path $taskData 'venv')
    if ($LASTEXITCODE -ne 0) { throw 'Python environment creation failed.' }
}
if (-not (Test-Path -LiteralPath $taskSource)) {
    git clone https://github.com/VAST-AI-Research/TripoSR.git $taskSource
    if ($LASTEXITCODE -ne 0) { throw 'TripoSR download failed.' }
    git -C $taskSource checkout 107cefdc244c39106fa830359024f6a2f1c78871
    if ($LASTEXITCODE -ne 0) { throw 'TripoSR revision checkout failed.' }
}
& $taskPython -m pip install torch==2.7.1 torchvision==0.22.1 --index-url https://download.pytorch.org/whl/cu128
if ($LASTEXITCODE -ne 0) { throw 'CUDA PyTorch installation failed.' }
& $taskPython -m pip install -r (Join-Path $PSScriptRoot 'requirements.txt')
if ($LASTEXITCODE -ne 0) { throw 'Inference dependency installation failed.' }
& $taskPython -c "import torch; x=torch.ones(4,device='cuda'); print(torch.cuda.get_device_name(), x.sum().item())"
if ($LASTEXITCODE -ne 0) { throw 'GPU check failed.' }
Write-Output 'Local TripoSR setup complete. Start with start-local.ps1.'
