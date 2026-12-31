# 青简单一检查命令：与 git 钩子同一真源（.githooks/pre-commit + .githooks/pre-push）。
# 用法：pwsh scripts/check.ps1    （需要 Git Bash 与 cargo；其他平台直接跑 bash .githooks/pre-commit && bash .githooks/pre-push）
# 绿 = 退出码 0。
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot

# System32 里的 bash.exe 是 WSL 的，跑不了仓库钩子；优先 Git for Windows 的安装位置，
# 其次从 git.exe 推导（<git>\cmd\git.exe -> <git>\bin\bash.exe），PATH 上的 bash 排除 System32。
$bash = $null
foreach ($cand in @("$env:ProgramFiles\Git\bin\bash.exe", "${env:ProgramFiles(x86)}\Git\bin\bash.exe", "$env:LOCALAPPDATA\Programs\Git\bin\bash.exe")) {
  if (Test-Path $cand) { $bash = $cand; break }
}
if (-not $bash) {
  $git = (Get-Command git -ErrorAction SilentlyContinue).Source
  if ($git) {
    $gitRoot = Split-Path -Parent (Split-Path -Parent $git)
    foreach ($cand in @((Join-Path $gitRoot 'bin\bash.exe'), (Join-Path $gitRoot 'usr\bin\bash.exe'))) {
      if (Test-Path $cand) { $bash = $cand; break }
    }
  }
}
if (-not $bash) {
  $onPath = (Get-Command bash -ErrorAction SilentlyContinue).Source
  if ($onPath -and $onPath -notmatch '\\Windows\\System32\\') { $bash = $onPath }
}
if (-not $bash) { Write-Host '找不到 bash：装 Git for Windows 或把 bash 加进 PATH' -ForegroundColor Red; exit 1 }

$cargoBin = Join-Path $HOME '.cargo\bin'
if (Test-Path $cargoBin) { $env:Path = "$cargoBin;$env:Path" }

Push-Location $root
$fail = 0
foreach ($hook in @('pre-commit', 'pre-push')) {
  Write-Host "== bash .githooks/$hook ==" -ForegroundColor Cyan
  & $bash (".githooks/" + $hook)
  $code = $LASTEXITCODE
  if ($code -ne 0) { Write-Host "FAIL: $hook (exit=$code)" -ForegroundColor Red; $fail++ }
}
Pop-Location

if ($fail -eq 0) { Write-Host 'CHECK OK' -ForegroundColor Green; exit 0 }
Write-Host "CHECK FAILED ($fail hook(s))" -ForegroundColor Red; exit 1