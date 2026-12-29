# 加载oh-my-posh
oh-my-posh init pwsh --config "C:\Users\Administrator.SKY-20260423YID\AppData\Local\Programs\oh-my-posh\M365Princess.omp.json" | Invoke-Expression

# alias
## 自定义一些快捷别名
function star {
    Set-Location 'E:\trunc_03_spy\src\star'
}
function clientconf {
    Set-Location 'E:\trunc_03_spy\exe\resources\level\inventory'
}
function serverconf {
    Set-Location 'E:\trunc_03_spy\exe\server\config'
}
function cn {
    Set-Location 'E:\trunc_03_spy\exe\resources\strings\zh_cn'
}
function ui {
    Set-Location 'E:\trunc_03_spy\exe\resources\media\ui\music_t'
}
function exe {
    Set-Location 'E:\trunc_03_spy\exe'
}
function nvimconfig {
    Set-Location 'C:\Users\Administrator.SKY-20260423YID\AppData\Local\nvim\lua'
}
function .. { Set-Location .. }
function ... { Set-Location ../.. }
function .... { Set-Location ../../.. }

# svn relate
# 用 nvim 左右对比 SVN 修改：左侧 BASE（只读），右侧工作副本；多个文件各占一个 tab
# 用法：svnvd                 对比当前目录下所有已修改(M)文件
#       svnvd a.cpp b.h       只对比指定文件
function svnvd {
    param([Parameter(ValueFromRemainingArguments = $true)][string[]]$Paths)
    if (-not $Paths) {
        $Paths = svn status -q | Where-Object { $_ -match '^M' } | ForEach-Object { $_.Substring(8).Trim() }
    }
    if (-not $Paths) {
        Write-Host '没有已修改的文件'
        return
    }
    $tmp = Join-Path $env:TEMP ('svnvd_' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $tmp | Out-Null
    $esc = { param($f) ($f -replace '\\', '/') -replace ' ', '\ ' }
    $vim = @()
    $i = 0
    foreach ($p in $Paths) {
        $work = (Resolve-Path -LiteralPath $p).Path
        $base = Join-Path $tmp ('{0}_{1}.BASE{2}' -f $i, [IO.Path]::GetFileNameWithoutExtension($work), [IO.Path]::GetExtension($work))
        svn export -q -r BASE $work $base --force
        if ($LASTEXITCODE -ne 0) { continue }
        if ($i -gt 0) { $vim += 'tabnew' }
        $vim += 'edit ' + (& $esc $work)
        $vim += 'vertical leftabove diffsplit ' + (& $esc $base)
        $vim += 'setlocal nomodifiable readonly'
        $vim += 'wincmd l'
        $i++
    }
    if ($i -gt 0) {
        $vim += 'tabfirst'
        $script = Join-Path $tmp 'session.vim'
        Set-Content -LiteralPath $script -Value $vim -Encoding utf8
        nvim -S $script
    }
    Remove-Item -LiteralPath $tmp -Recurse -Force
}

# 分支跳转：主支 E:\trunc；带参数走 E:\trunc_<NN>（9 -> 09）
function Get-BranchRoot {
    param([string]$Branch)
    if ([string]::IsNullOrWhiteSpace($Branch)) { return 'E:\trunc' }
    if ($Branch -notmatch '^\d{1,2}$') { throw '分支号应为数字（如 9、11），不传参数为主支' }
    return 'E:\trunc_{0:D2}' -f [int]$Branch
}
function Set-BranchPath {
    param([string]$Branch, [string]$Relative)
    Set-Location -LiteralPath (Join-Path (Get-BranchRoot $Branch) $Relative)
}
function tostar { param([string]$Branch) Set-BranchPath $Branch 'src\star' }
function toexe { param([string]$Branch) Set-BranchPath $Branch 'exe' }
function toconfig { param([string]$Branch) Set-BranchPath $Branch 'exe\server\config' }


if (Test-Path -LiteralPath "$env:LOCALAPPDATA\PowerShell\Microsoft.PowerShell_profile.local.ps1") {
    . "$env:LOCALAPPDATA\PowerShell\Microsoft.PowerShell_profile.local.ps1"
}

# 退出 Codex 后关闭 Win32 按键上报，避免影响同一终端里的 nvim 和 CodeBuddy。
function codex {
    try {
        & codex.ps1 @args
    } finally {
        [Console]::Write("`e[?9001l")
    }
}
