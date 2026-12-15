$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$out=Join-Path $root 'src/graphics/Spheres'
New-Item -ItemType Directory -Force -Path $out | Out-Null
# Select 20 distinct icons from the user's two 4x4 sheets.
$cells=@(2,16,5,6,1,9,0,10,21,8,23,4,18,3,7,26,11,14,12,15)
$textures=[System.Collections.Generic.List[string]]::new()
for($i=0;$i -lt $cells.Count;$i++){
 $sheet=Join-Path $out ('SphereSheet'+(1+[int][Math]::Floor($cells[$i]/16))+'.png')
 $cell=$cells[$i]%16
 $crop='64x64+'+(($cell%4)*64)+'+'+([int][Math]::Floor($cell/4)*64)
 & magick $sheet -crop $crop +repage (Join-Path $out ('Sphere'+($i+1)+'.png'))
 if($LASTEXITCODE -ne 0){throw 'Sphere extraction failed'}
 $letter=[char](65+$i)
 $textures.Add("Sprite TSPH${letter}0, 64, 64`n{`n XScale 2.0`n YScale 2.0`n Offset 32, 80`n Patch `"graphics/Spheres/Sphere$($i+1).png`", 0, 0`n}")
}
Set-Content -LiteralPath (Join-Path $root 'src/SphereTextures.txt') -Value ($textures -join "`n`n")
