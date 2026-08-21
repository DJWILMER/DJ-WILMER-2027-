Add-Type -AssemblyName System.Drawing

function Make-Icon {
  param([int]$Size, [string]$Out, [bool]$Maskable)

  $bmp = New-Object System.Drawing.Bitmap($Size, $Size)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAlias

  $bgBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 11, 16, 48))

  if ($Maskable) {
    $g.FillRectangle($bgBrush, 0, 0, $Size, $Size)
  } else {
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $r = [int]($Size * 0.22)
    $path.AddArc(0, 0, 2 * $r, 2 * $r, 180, 90)
    $path.AddArc($Size - 2 * $r, 0, 2 * $r, 2 * $r, 270, 90)
    $path.AddArc($Size - 2 * $r, $Size - 2 * $r, 2 * $r, 2 * $r, 0, 90)
    $path.AddArc(0, $Size - 2 * $r, 2 * $r, 2 * $r, 90, 90)
    $path.CloseFigure()
    $g.FillPath($bgBrush, $path)
    $path.Dispose()
  }

  $cx = [float]($Size * 0.5)
  $cy = [float]($Size * 0.5)
  $R = if ($Maskable) { $Size * 0.30 } else { $Size * 0.36 }

  $discBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 16, 20, 46))
  $groovePen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 26, 33, 72))
  $goldPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 255, 215, 0), [float]($Size * 0.045))
  $labelBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 255, 215, 0))
  $holeBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 11, 16, 48))

  $discRect = [System.Drawing.RectangleF]::new(($cx - $R), ($cy - $R), (2 * $R), (2 * $R))
  $g.FillEllipse($discBrush, $discRect)

  foreach ($f in @(0.88, 0.76, 0.64)) {
    $gr = $R * $f
    $g.DrawEllipse($groovePen, ($cx - $gr), ($cy - $gr), (2 * $gr), (2 * $gr))
  }

  $g.DrawEllipse($goldPen, $discRect)

  $lr = $R * 0.45
  $labelRect = [System.Drawing.RectangleF]::new(($cx - $lr), ($cy - $lr), (2 * $lr), (2 * $lr))
  $g.FillEllipse($labelBrush, $labelRect)

  $hr = $R * 0.08
  $g.FillEllipse($holeBrush, ($cx - $hr), ($cy - $hr), (2 * $hr), (2 * $hr))

  $fontSize = [float]($lr * 1.05)
  $font = New-Object System.Drawing.Font('Arial', $fontSize, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
  $textBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 11, 16, 48))
  $fmt = New-Object System.Drawing.StringFormat
  $fmt.Alignment = [System.Drawing.StringAlignment]::Center
  $fmt.LineAlignment = [System.Drawing.StringAlignment]::Center
  $textRect = [System.Drawing.RectangleF]::new(($cx - $lr), ($cy - $lr), (2 * $lr), (2 * $lr))
  $g.DrawString('DJW', $font, $textBrush, $textRect, $fmt)

  $bmp.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose()
  $bmp.Dispose()
  Write-Output "OK $Out"
}

$dir = Join-Path $PSScriptRoot '..\icons'
Make-Icon -Size 512 -Out (Join-Path $dir 'icon-512.png') -Maskable $false
Make-Icon -Size 192 -Out (Join-Path $dir 'icon-192.png') -Maskable $false
Make-Icon -Size 180 -Out (Join-Path $dir 'apple-touch-icon.png') -Maskable $true
Make-Icon -Size 64 -Out (Join-Path $dir 'favicon.png') -Maskable $false
Make-Icon -Size 512 -Out (Join-Path $dir 'icon-maskable-512.png') -Maskable $true
