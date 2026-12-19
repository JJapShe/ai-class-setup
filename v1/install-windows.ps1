# AI 1:1 수업 기본 설치 (Windows 10, 11)
#
# 설치하는 것: Orca, Git, Python 3.14, Node.js LTS, 고른 AI 에이전트 하나
# 선택(-Docs): LibreOffice, Pandoc, Poppler (엑셀, 문서 스킬용)
# 이미 있는 프로그램은 건너뛴다. 설치 기록은 %TEMP%\ai-class-setup.log 에 남는다.
#
# 실행: install-windows.bat 더블클릭, 또는
#   powershell -NoProfile -ExecutionPolicy Bypass -File .\install-windows.ps1 [-Agent claude|codex|antigravity|none] [-Docs] [-CheckOnly]
#   -CheckOnly: 아무것도 설치하지 않고 설치 상태와 버전만 보여 준다.

param(
    [ValidateSet('', 'claude', 'codex', 'antigravity', 'none')]
    [string]$Agent = '',
    [switch]$Docs,
    [switch]$CheckOnly
)

$base = @(
    @{ Name = 'Orca';        Id = 'StablyAI.Orca';      Cmd = $null },
    @{ Name = 'Git';         Id = 'Git.Git';            Cmd = 'git' },
    @{ Name = 'Python';      Id = 'Python.Python.3.14'; Cmd = 'python'; Scope = 'user'; MinVersion = '3.10' },
    @{ Name = 'Node.js LTS'; Id = 'OpenJS.NodeJS.LTS';  Cmd = 'node' }
)
$agentPkgs = @{
    claude      = @{ Name = 'Claude Code';     Id = 'Anthropic.ClaudeCode';  Cmd = 'claude' }
    codex       = @{ Name = 'Codex CLI';       Id = 'OpenAI.Codex';          Cmd = 'codex' }
    antigravity = @{ Name = 'Antigravity CLI'; Id = 'Google.AntigravityCLI'; Cmd = 'agy' }
}
$docsPkgs = @(
    @{ Name = 'LibreOffice'; Id = 'TheDocumentFoundation.LibreOffice'; Cmd = $null },
    @{ Name = 'Pandoc';      Id = 'JohnMacFarlane.Pandoc';             Cmd = 'pandoc' },
    @{ Name = 'Poppler';     Id = 'oschwartz10612.Poppler';            Cmd = 'pdftoppm' }
)

function Update-SessionPath {
    # 방금 설치한 프로그램의 경로를 지금 창에도 더한다. 원래 경로는 지우지 않는다.
    $current = $env:Path -split ';'
    $saved = ([Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
              [Environment]::GetEnvironmentVariable('Path', 'User')) -split ';'
    $added = $saved | Where-Object { $_ -and ($current -notcontains $_) }
    if ($added) { $env:Path = (@($current) + @($added)) -join ';' }
}

function Find-Command($name) {
    if (-not $name) { return $null }
    $c = Get-Command $name -ErrorAction SilentlyContinue | Select-Object -First 1
    # Windows가 넣어 둔 가짜 python(스토어 안내용)은 설치된 것으로 치지 않는다.
    if ($c -and $c.Source -like '*\WindowsApps\*') { return $null }
    return $c
}

function Test-Installed($p) {
    $c = Find-Command $p.Cmd
    if ($c -and $p.MinVersion) {
        # 너무 낮은 버전만 있으면 없는 것으로 보고 새로 설치한다.
        $text = (& $c.Source --version 2>&1 | Select-Object -First 1).ToString()
        if ($text -match '(\d+\.\d+)') { return ([version]$Matches[1] -ge [version]$p.MinVersion) }
        return $false
    }
    if ($c) { return $true }
    winget list --id $p.Id --exact --source winget --accept-source-agreements *> $null
    return ($LASTEXITCODE -eq 0)
}

function Get-VersionText($p) {
    $c = Find-Command $p.Cmd
    if (-not $c) { return '설치됨' }
    try { return ((& $c.Source --version 2>&1) | Select-Object -First 1).ToString().Trim() }
    catch { return '설치됨 (버전 확인 실패)' }
}

function Install-Package($p) {
    $wingetArgs = @('install', '--id', $p.Id, '--exact', '--source', 'winget',
                    '--accept-package-agreements', '--accept-source-agreements', '--silent')
    if ($p.Scope) { $wingetArgs += @('--scope', $p.Scope) }
    & winget @wingetArgs
    return $LASTEXITCODE
}

# 시작
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host 'winget(앱 설치 관리자)이 없습니다.' -ForegroundColor Red
    Write-Host 'Microsoft Store에서 "앱 설치 관리자"를 설치하거나 업데이트한 뒤 다시 실행해 주세요.'
    exit 1
}

$log = Join-Path $env:TEMP 'ai-class-setup.log'
Start-Transcript -Path $log -Append | Out-Null

if (-not $CheckOnly -and $Agent -eq '') {
    Write-Host ''
    Write-Host '어떤 AI를 쓰시나요? (유료 계정이 있는 것 하나)'
    Write-Host '  1. Claude (Claude Code)'
    Write-Host '  2. ChatGPT (Codex)'
    Write-Host '  3. Gemini (Antigravity)'
    Write-Host '  4. 아직 모름 (에이전트는 나중에 설치)'
    $choice = Read-Host '번호를 입력하고 Enter'
    $Agent = @{ '1' = 'claude'; '2' = 'codex'; '3' = 'antigravity' }[$choice]
    if (-not $Agent) { $Agent = 'none' }
}

$targets = @() + $base
if ($Agent -and $Agent -ne 'none') { $targets += $agentPkgs[$Agent] }
if ($CheckOnly -and $Agent -eq '') { $targets += $agentPkgs.Values }
if ($Docs) { $targets += $docsPkgs }

$failed = @()
foreach ($p in $targets) {
    if (Test-Installed $p) {
        Write-Host ("[있음] {0}" -f $p.Name) -ForegroundColor Green
        continue
    }
    if ($CheckOnly) {
        Write-Host ("[없음] {0}" -f $p.Name) -ForegroundColor Yellow
        continue
    }
    Write-Host ("[설치] {0} ... 관리자 확인 창이 뜨면 '예'를 눌러 주세요." -f $p.Name) -ForegroundColor Cyan
    $code = Install-Package $p
    Update-SessionPath
    if ($code -ne 0 -and -not (Test-Installed $p)) {
        Write-Host ("[실패] {0} (winget 종료 코드 {1})" -f $p.Name, $code) -ForegroundColor Red
        $failed += $p.Name
    }
}

Update-SessionPath
Write-Host ''
Write-Host '설치 상태'
foreach ($p in $targets) {
    if (Test-Installed $p) { $v = Get-VersionText $p } else { $v = '없음' }
    Write-Host ('  {0,-16} {1}' -f $p.Name, $v)
}

Write-Host ''
if ($failed.Count -gt 0) {
    Write-Host ('설치하지 못한 것: {0}' -f ($failed -join ', ')) -ForegroundColor Red
    Write-Host ('이 창을 사진으로 찍어 강사에게 보내 주세요. 기록 파일: {0}' -f $log)
} elseif (-not $CheckOnly) {
    Write-Host '설치가 끝났습니다. 열려 있는 터미널 창을 모두 닫고 새로 열어 주세요.' -ForegroundColor Green
}

Stop-Transcript | Out-Null
if ($failed.Count -gt 0) { exit 1 }
