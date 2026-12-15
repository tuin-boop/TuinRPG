$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$out=Join-Path $root 'src/graphics/Berserk'
New-Item -ItemType Directory -Force -Path $out | Out-Null
$textures=[System.Collections.Generic.List[string]]::new()
for($i=0;$i -lt 16;$i++){
 $crop='64x64+'+(($i%4)*64)+'+'+([int][Math]::Floor($i/4)*64)
 & magick (Join-Path $out 'BerserkSheet.png') -crop $crop +repage (Join-Path $out ('Berserk'+($i+1)+'.png'))
 if($LASTEXITCODE -ne 0){throw 'Berserk extraction failed'}
 $letter=[char](65+$i)
 $textures.Add("Sprite TBRK${letter}0, 64, 64`n{`n XScale 2.0`n YScale 2.0`n Offset 32, 80`n Patch `"graphics/Berserk/Berserk$($i+1).png`", 0, 0`n}")
}
Set-Content -LiteralPath (Join-Path $root 'src/BerserkTextures.txt') -Value ($textures -join "`n`n")
