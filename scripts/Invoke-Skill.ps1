<#
.SYNOPSIS
PowerShell runner for standalone skill repository reb-boq-cost-estimation-norm.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/reb-boq-cost-estimation-norm'
)

$ErrorActionPreference = 'Stop'
$SkillId = '334'
$SkillSlug = 'reb-boq-cost-estimation-norm'
$RepoUrl = 'https://github.com/vbc-official/reb-boq-cost-estimation-norm.git'

$RequiredInputs = @(
    @{ Field = 'Bộ bản vẽ thiết kế thi công'; Detail = 'Bản vẽ kiến trúc, kết cấu, MEP và chỉ dẫn kỹ thuật (Technical Specification) có ghi rõ chủng loại vật liệu, mác bê tông, chủng loại thép.' },
    @{ Field = 'Mục đích lập dự toán'; Detail = 'Dự toán theo định mức nhà nước (vốn đầu tư công) hay dự toán theo giá thị trường/đơn giá tổng hợp (vốn tư nhân).' },
    @{ Field = 'Địa điểm và điều kiện thi công'; Detail = 'Tỉnh/thành phố xây dựng (để áp bảng giá nhân công, ca máy, cước vận chuyển), điều kiện mặt bằng chật hẹp hay thi công ban đêm.' },
    @{ Field = 'Báo giá vật tư, thiết bị đầu vào'; Detail = 'Công bố giá vật liệu liên sở địa phương và báo giá nhà cung cấp cho các vật tư đặc thù không có trong thông báo giá.' }
)
$Checklist = @(
    'Bảng tiên lượng khối lượng (BOQ) chi tiết có bảng diễn giải công thức đo bóc.',
    'Bảng phân tích vật tư, đơn giá chi tiết và tổng hợp dự toán chi phí xây dựng.',
    'Bảng so sánh suất vốn đầu tư/m2 sàn với chuẩn tham chiếu cùng loại công trình.',
    'Danh mục các giả định kỹ thuật và hạng mục tạm tính (Provisional Sums) cần làm rõ.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Lập Bảng tiên lượng khối lượng (BOQ) và dự toán chi phí xây dựng'
            Category = 'Bất động sản, Xây dựng & Đấu thầu'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
