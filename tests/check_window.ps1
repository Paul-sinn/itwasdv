# v10a U3: 진짜 창 확인 (작은 창 <-> 가로 큰 화면. v11 옆 화면이면 작은 창 480x270·960x540, 기대 크기는 real_window.gd가 Feel.SMALL_CANVAS로 찍음). tests/real_window.gd 를 진짜 창으로 띄우고 Windows 쪽에서 같이 잰다.
# 확인하는 것:
#   - Godot 안 (real_window.gd): 작은 창 1배·2배 자리·크기·테두리 없음·항상 위·투명 아님, 오가기 220번 (작은 창 누르기 → 큰 화면, [작게]),
#     큰 화면 창 모드·전체화면 자리·크기·캔버스 정수배, 창 크기 바꾸기·최소 2배·기억·최대화·최소화, 끌기·자리 저장, 화면 밖 → 오른쪽 아래,
#     Esc·알림 영역 아이콘·오른쪽 클릭·메뉴, 끝내기 → 저장
#   - 25번마다: Windows가 아는 진짜 창 크기·위치·테두리·크기 조절·항상 위 (여기서 Windows에 물어봄)
#   - 전체화면: 모니터 맨 위 2줄이 정말 게임 그림인가 (게임이 그린 줄과 화면을 비교. 전에는 바탕화면이 보였음)
#   - 끝나고: 메모리·GDI·USER·핸들이 늘지 않았나
#   - (v10d) 프레임·CPU: 작은 창 60초·큰 화면 30초 동안 게임이 센 초당 프레임 + 프로세스 CPU 시간 ÷ 지난 시간 (한 코어 기준 %).
#     작은 창 CPU가 -MaxSmallCpu(기본 5%) 넘으면 [실패], 큰 화면은 참고로 찍기만. 작은 창 초당 프레임은 Godot 쪽이 30 ±10%로 봄
# 1~2분쯤 주 모니터가 깜빡인다 (큰 화면이 덮었다 사라짐). 마우스·키보드는 안 건드림 (입력은 게임 안으로만). 돌리는 동안 마우스를 게임 창 위에 두지 말 것.
# 진짜 저장·설정 파일은 안 건드림.
# 듀얼 모니터·화면 배율 125%·150%: Windows 설정을 바꾼 뒤 같은 명령을 다시 돌린다 (맨 위에 모니터·배율이 찍힘).
#
# 실행 (PowerShell):
#   powershell -ExecutionPolicy Bypass -File "<프로젝트>\tests\check_window.ps1"
#   화면을 사진으로 남기려면 끝에 -shots "<빈 폴더>" (25번마다 PNG)
#   오래 켜두기: 끝에 -soakMinutes 120 (위 확인 뒤 작은 창으로 120분, 1분마다 메모리, 10분마다 큰 화면 3초)
#   작은 창 CPU 기준 바꾸기: 끝에 -MaxSmallCpu 3 ([초안] 기본 5%)
param([string]$shots = "", [int]$soakMinutes = 0, [double]$MaxSmallCpu = 5)
$proj = Split-Path -Parent $PSScriptRoot
$G = "C:\Users\PAUL SHIN\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64_console.exe"
# 늘어난 것을 "늘었다"고 볼 기준 (warm -> end, 그 사이 220번 오감). 메모리는 작업 메모리(ws_mb)로 본다
# (private_mb는 그래픽 드라이버가 창 크기에 따라 잡았다 놓는 몫이 섞여서 같은 상태에서도 100MB 넘게 오르내림, v1 실측 → 참고로만)
$MAX_GDI = 2; $MAX_USER = 2; $MAX_HANDLES = 30; $MAX_MEM_MB = 10
# 오래 켜두기 기준 (soak_0 -> soak_end). GDI·USER는 새면 화면이 깨지는 자원이라 엄하게, 메모리는 참고 (v0 기록: 98~472MB 오르내림)
$SOAK_MAX_GDI = 5; $SOAK_MAX_USER = 5; $SOAK_MAX_HANDLES = 100
# 전체화면 맨 위 2줄 비교: 색 차이가 이것보다 크면 다른 점, 다른 점이 이 비율을 넘으면 실패
$TOP_TOLERANCE = 24; $TOP_MAX_DIFF = 0.02
Add-Type @"
using System; using System.Runtime.InteropServices;
public class WindowW32 {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
  [StructLayout(LayoutKind.Sequential)] public struct POINT { public int X, Y; }
  [DllImport("user32.dll")] public static extern bool SetProcessDpiAwarenessContext(IntPtr v);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h, ref POINT p);
  [DllImport("user32.dll")] public static extern int GetWindowLong(IntPtr h, int i);
  [DllImport("user32.dll")] public static extern uint GetGuiResources(IntPtr h, uint flags);
}
"@
[WindowW32]::SetProcessDpiAwarenessContext([IntPtr]::new(-4)) | Out-Null   # 모니터마다 DPI (게임과 같은 진짜 픽셀 좌표)
Add-Type -AssemblyName System.Drawing
if ($shots) { New-Item -ItemType Directory -Force $shots | Out-Null }
function Shot($name, $x, $y, $w, $h, $scale) {
  $bmp = New-Object System.Drawing.Bitmap $w, $h
  $g = [System.Drawing.Graphics]::FromImage($bmp); $g.CopyFromScreen($x, $y, 0, 0, (New-Object System.Drawing.Size $w, $h)); $g.Dispose()
  $out = New-Object System.Drawing.Bitmap ([int]($w * $scale)), ([int]($h * $scale))
  $g2 = [System.Drawing.Graphics]::FromImage($out); $g2.DrawImage($bmp, 0, 0, $out.Width, $out.Height); $g2.Dispose(); $bmp.Dispose()
  $out.Save((Join-Path $shots "$name.png")); $out.Dispose()
}
# 모니터 맨 위 2줄 (x, y = 창 왼쪽 위 Windows 좌표 = 모니터보다 1줄 위) vs 게임이 그린 창 1~2번째 줄 (png). 다른 점 비율
function TopRowsDiff($x, $y, $w, $png) {
  if (-not (Test-Path -LiteralPath $png)) { return 1.0 }
  $game = New-Object System.Drawing.Bitmap $png
  $line = New-Object System.Drawing.Bitmap $w, 2; $gl = [System.Drawing.Graphics]::FromImage($line)
  $gl.CopyFromScreen($x, $y + 1, 0, 0, (New-Object System.Drawing.Size $w, 2)); $gl.Dispose()
  $diff = 0; $total = 0
  for ($ly = 0; $ly -lt 2; $ly++) {
    for ($lx = 0; $lx -lt [math]::Min($w, $game.Width); $lx += 4) {
      $a = $line.GetPixel($lx, $ly); $b = $game.GetPixel($lx, $ly); $total++
      if ([math]::Abs($a.R - $b.R) -gt $TOP_TOLERANCE -or [math]::Abs($a.G - $b.G) -gt $TOP_TOLERANCE -or [math]::Abs($a.B - $b.B) -gt $TOP_TOLERANCE) { $diff++ }
    }
  }
  $line.Dispose(); $game.Dispose()
  if ($total -eq 0) { return 1.0 }
  return $diff / $total
}
$log = Join-Path $env:TEMP "check_window_godot.log"
Remove-Item $log, "$log.err" -ErrorAction SilentlyContinue
$gargs = @("--path", "`"$proj`"", "-s", "tests/real_window.gd")
if ($soakMinutes -gt 0) { $gargs += @("--", "--soak=$soakMinutes") }
# 콘솔용 실행 파일은 진짜 게임을 자식으로 띄운다 → 게임이 찍은 "PID n"으로 진짜 게임을 잰다
$p = Start-Process -FilePath $G -ArgumentList $gargs -RedirectStandardOutput $log -RedirectStandardError "$log.err" -PassThru -WindowStyle Hidden
# 핸들을 먼저 한 번 읽어 둔다: 안 그러면 HasExited로만 기다렸을 때 ExitCode가 비어서(PowerShell 5.1) 다 통과해도 실패로 나옴
$null = $p.Handle
$gp = $null; $done = 0; $samples = @(); $winFails = 0; $winTotal = 0; $summary = ""; $godotFails = @()
$cpuStart = @{}; $cpuRows = @(); $cores = [Environment]::ProcessorCount
$deadline = (Get-Date).AddSeconds(480 + $soakMinutes * 60)   # v10d 프레임·CPU 재기 100초쯤 더
while ((Get-Date) -lt $deadline) {
  Start-Sleep -Milliseconds 40
  $lines = @(if (Test-Path $log) { Get-Content $log -Encoding UTF8 })
  for (; $done -lt $lines.Count; $done++) {
    $l = $lines[$done]
    if ($l -match "^PID (\d+)") { $gp = Get-Process -Id ([int]$Matches[1]) -ErrorAction SilentlyContinue }
    elseif ($l -match "^MONITOR ") { $l }
    elseif ($l -match "^SAMPLE (\S+) (.*)$" -and $gp) {
      $gp.Refresh()
      $samples += [pscustomobject]@{
        tag = $Matches[1]; private_mb = [math]::Round($gp.PrivateMemorySize64 / 1MB, 1); ws_mb = [math]::Round($gp.WorkingSet64 / 1MB, 1)
        gdi = [WindowW32]::GetGuiResources($gp.Handle, 0); user = [WindowW32]::GetGuiResources($gp.Handle, 1); handles = $gp.HandleCount; godot = $Matches[2] }
    }
    elseif ($l -match "^WIN (\S+) (\d+) (\S+) (-?\d+) (-?\d+) (\d+) (\d+) ?(.*)$") {
      $tag = $Matches[1]; $h = [IntPtr]::new([long]$Matches[2]); $what = $Matches[3]
      $x = [int]$Matches[4]; $y = [int]$Matches[5]; $w = [int]$Matches[6]; $hh = [int]$Matches[7]; $png = $Matches[8]
      $r = New-Object WindowW32+RECT; [WindowW32]::GetWindowRect($h, [ref]$r) | Out-Null
      $style = [WindowW32]::GetWindowLong($h, -16); $ex = [WindowW32]::GetWindowLong($h, -20)
      $top = ($ex -band 0x8) -ne 0; $caption = ($style -band 0x00C00000) -eq 0x00C00000; $sizable = ($style -band 0x00040000) -ne 0
      switch ($what) {
        # 작은 창: 테두리 없음 → 창 사각형 = 안쪽. 항상 위
        "small" { $ok = $r.L -eq $x -and $r.T -eq $y -and ($r.R - $r.L) -eq $w -and ($r.B - $r.T) -eq $hh -and $top -and -not $caption -and -not $sizable
                  $seen = "창 ({0},{1}) {2}x{3}, 테두리 {4}, 크기 조절 {5}" -f $r.L, $r.T, ($r.R - $r.L), ($r.B - $r.T), $caption, $sizable }
        # 전체화면 = 테두리 없는 보통 창, 모니터보다 위아래 1픽셀씩 큼 (desktop_window.gd). 모니터 맨 위 2줄 = 게임 그림인가
        "full"  { $ok = $r.L -eq $x -and $r.T -eq $y -and ($r.R - $r.L) -eq $w -and ($r.B - $r.T) -eq $hh -and -not $top -and -not $caption
                  $d = TopRowsDiff $x $y $w $png
                  if ($d -gt $TOP_MAX_DIFF) { $ok = $false }
                  $seen = "창 ({0},{1}) {2}x{3}, 모니터 맨 위 2줄 중 게임 그림과 다른 점 {4:P1}" -f $r.L, $r.T, ($r.R - $r.L), ($r.B - $r.T), $d }
        # 창 모드: 안쪽 자리·크기 = 기대, 테두리·크기 조절 있음, 항상 위 아님
        "window" { $c = New-Object WindowW32+RECT; [WindowW32]::GetClientRect($h, [ref]$c) | Out-Null
                   $pt = New-Object WindowW32+POINT; [WindowW32]::ClientToScreen($h, [ref]$pt) | Out-Null
                   $ok = $pt.X -eq $x -and $pt.Y -eq $y -and $c.R -eq $w -and $c.B -eq $hh -and -not $top -and $caption -and $sizable
                   $seen = "안쪽 ({0},{1}) {2}x{3}, 테두리 {4}, 크기 조절 {5}" -f $pt.X, $pt.Y, $c.R, $c.B, $caption, $sizable }
      }
      if ($shots) {
        if ($what -eq "small") { Shot $tag ($x - 60) ($y - 60) ($w + 120) ($hh + 120) 1.0 }
        elseif ($what -eq "full") { Shot $tag $x $y $w $hh 0.4 }
        else { Shot $tag ($r.L - 20) ($r.T - 20) ($r.R - $r.L + 40) ($r.B - $r.T + 40) 0.5 }
      }
      $winTotal++; if (-not $ok) { $winFails++ }
      "{0} Windows 창 {1,-10} 기대 ({2},{3}) {4}x{5} -> {6}, 항상 위 {7}" -f $(if ($ok) { "[통과]" } else { "[실패]" }), $tag, $x, $y, $w, $hh, $seen, $top
    }
    elseif ($l -match "^CPU (\S+)$" -and $gp) { $gp.Refresh(); $cpuStart[$Matches[1]] = @($gp.TotalProcessorTime.TotalSeconds, (Get-Date)) }
    elseif ($l -match "^CPU_END (\S+) fps=(\S+)" -and $gp -and $cpuStart.ContainsKey($Matches[1])) {
      $tag = $Matches[1]; $fps = $Matches[2]; $c0 = $cpuStart[$tag]; $gp.Refresh()
      $pct = [math]::Round(($gp.TotalProcessorTime.TotalSeconds - $c0[0]) / ((Get-Date) - $c0[1]).TotalSeconds * 100, 2)
      $cpuRows += [pscustomobject]@{ tag = $tag; fps = $fps; cpu = $pct }
      if ($tag -eq "small") {
        "{0} 작은 창 CPU {1}% (한 코어 기준, 기준 {2}% 이하. 작업 관리자 기준 {3}%, 코어 {4}개), 초당 프레임 {5}" -f $(if ($pct -le $MaxSmallCpu) { "[통과]" } else { "[실패]" }), $pct, $MaxSmallCpu, [math]::Round($pct / $cores, 2), $cores, $fps
      } else {
        "[참고] {0} CPU {1}% (한 코어 기준. 작업 관리자 기준 {2}%), 초당 프레임 {3}" -f $tag, $pct, [math]::Round($pct / $cores, 2), $fps
      }
    }
    elseif ($l -match "^\[실패\]|^\[멈춤\]") { $godotFails += $l; $l }
    elseif ($l -match "^확인 \d+개 중") { $summary = $l }
    elseif ($l -match "^---") { $l }
  }
  $p.Refresh()
  if ($p.HasExited -and $done -ge $lines.Count) { break }
}
if (-not $p.HasExited) { "[실패] 시간 안에 안 끝남 -> 끔"; $p.Kill(); if ($gp -and -not $gp.HasExited) { $gp.Kill() } }

""
"메모리·화면 자원 (SAMPLE마다):"
$samples | Format-Table tag, private_mb, ws_mb, gdi, user, handles, godot -AutoSize | Out-String -Width 220
$bad = 0
function Grow($from, $to) {
  [pscustomobject]@{ gdi = $to.gdi - $from.gdi; user = $to.user - $from.user; handles = $to.handles - $from.handles
                     mem = [math]::Round($to.ws_mb - $from.ws_mb, 1); priv = [math]::Round($to.private_mb - $from.private_mb, 1) }
}
$warm = $samples | Where-Object tag -eq "warm"; $end = $samples | Where-Object tag -eq "end"
if ($warm -and $end) {
  $d = Grow $warm $end
  "warm -> end 늘어난 양: GDI {0} (기준 {1} 이하), USER {2} (기준 {3} 이하), 핸들 {4} (기준 {5} 이하), 작업 메모리 {6}MB (기준 {7}MB 이하), private {8}MB (참고)" -f $d.gdi, $MAX_GDI, $d.user, $MAX_USER, $d.handles, $MAX_HANDLES, $d.mem, $MAX_MEM_MB, $d.priv
  if ($d.gdi -gt $MAX_GDI -or $d.user -gt $MAX_USER -or $d.handles -gt $MAX_HANDLES -or $d.mem -gt $MAX_MEM_MB) { "[실패] 오갈수록 늘어남"; $bad++ } else { "[통과] 오가도 늘지 않음" }
} else { "[실패] 메모리를 못 잼 (게임 PID를 못 받음?) 로그: $log"; $bad++ }
if ($soakMinutes -gt 0) {
  $s0 = $samples | Where-Object tag -eq "soak_0"; $s1 = $samples | Where-Object tag -eq "soak_end"
  if ($s0 -and $s1) {
    $d = Grow $s0 $s1
    "오래 켜두기 {0}분 늘어난 양: GDI {1} (기준 {2} 이하), USER {3} (기준 {4} 이하), 핸들 {5} (기준 {6} 이하), 작업 메모리 {7}MB·private {8}MB (참고)" -f $soakMinutes, $d.gdi, $SOAK_MAX_GDI, $d.user, $SOAK_MAX_USER, $d.handles, $SOAK_MAX_HANDLES, $d.mem, $d.priv
    if ($d.gdi -gt $SOAK_MAX_GDI -or $d.user -gt $SOAK_MAX_USER -or $d.handles -gt $SOAK_MAX_HANDLES) { "[실패] 오래 켜두면 늘어남"; $bad++ } else { "[통과] 오래 켜둬도 늘지 않음" }
  } else { "[실패] 오래 켜두기 기록이 없음"; $bad++ }
}
$small = $cpuRows | Where-Object tag -eq "small"
if (-not $small) { "[실패] 작은 창 CPU를 못 잼 (CPU / CPU_END 줄이 없음?)"; $bad++ }
elseif ($small.cpu -gt $MaxSmallCpu) { $bad++ }
"Windows 쪽 창 확인 {0}개 중 {1}개 통과" -f $winTotal, ($winTotal - $winFails)
if ($winTotal -eq 0) { "[실패] Windows 쪽 창 확인을 못 함"; $bad++ }
if ($summary) { "Godot 안 확인: $summary" } else { "[실패] Godot 쪽 결과가 없음. 로그: $log"; $bad++ }
if ($p.ExitCode -ne 0) { "[실패] 게임 종료 코드 [$($p.ExitCode)] (0이어야 함)" }
if ($bad -eq 0 -and $winFails -eq 0 -and $godotFails.Count -eq 0 -and $p.ExitCode -eq 0) { "전부 통과"; exit 0 } else { "실패 있음"; exit 1 }
