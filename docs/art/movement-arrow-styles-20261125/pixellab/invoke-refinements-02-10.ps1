$ErrorActionPreference='Stop'
$taskRoot=Split-Path -Parent $MyInvocation.MyCommand.Path
$secret=ConvertTo-SecureString ((Get-Content -LiteralPath 'C:/Users/Aston/.codex/secrets/pixellab.dpapi' -Raw).Trim())
$ptr=[Runtime.InteropServices.Marshal]::SecureStringToBSTR($secret)
try { $env:TASK_PIXELLAB_TOKEN=[Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr); & python (Join-Path $taskRoot 'run_refinements_02_10.py'); if ($LASTEXITCODE -ne 0) { throw 'Inspect receipts before retrying.' } } finally { Remove-Item Env:TASK_PIXELLAB_TOKEN -ErrorAction SilentlyContinue; [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr); $secret.Dispose() }
