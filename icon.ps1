param($Logo,$Out)   # 256x256 icon: only the logo that Steam keeps on your PC (...\Steam\appcache\librarycache\2087450\logo.png)
Add-Type -AssemblyName System.Drawing
$l=[Drawing.Bitmap]::FromFile($Logo); "logo $($l.Width)x$($l.Height)"
$d=New-Object Drawing.Bitmap 256,256,([Drawing.Imaging.PixelFormat]::Format24bppRgb); $g=[Drawing.Graphics]::FromImage($d); $g.InterpolationMode='HighQualityBicubic'
$g.FillRectangle((New-Object Drawing.Drawing2D.LinearGradientBrush (New-Object Drawing.Rectangle 0,0,256,257),([Drawing.Color]::FromArgb(236,110,150)),([Drawing.Color]::FromArgb(96,30,84)),90),0,0,256,256)
$k=[math]::Min(236/$l.Width,200/$l.Height); $w=[int]($l.Width*$k); $h=[int]($l.Height*$k); $g.DrawImage($l,[int]((256-$w)/2),[int]((256-$h)/2),$w,$h); $g.Dispose()
$c=[Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | ? MimeType -eq 'image/jpeg'; $e=New-Object Drawing.Imaging.EncoderParameters 1; $e.Param[0]=New-Object Drawing.Imaging.EncoderParameter ([Drawing.Imaging.Encoder]::Quality),([long]93); $d.Save($Out,$c,$e)
