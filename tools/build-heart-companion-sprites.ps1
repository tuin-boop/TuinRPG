$ErrorActionPreference='Stop'
$out=Join-Path (Split-Path $PSScriptRoot -Parent) 'src/graphics/HeartCompanion'
# Doom rotations: front, front-left, left, rear-left, back, rear-right, right, front-right.
$directions=@(0,7,6,5,4,3,2,1)
for($i=0;$i -lt 8;$i++){
 $index=$directions[$i]
 $crop='64x128+'+(($index%4)*64)+'+'+([int][Math]::Floor($index/4)*128)
 & magick (Join-Path $out 'Sheet.png') -crop $crop +repage (Join-Path $out ('View'+($i+1)+'.png'))
 if($LASTEXITCODE -ne 0){throw 'Companion extraction failed'}
}
& magick (Join-Path $out 'Hearts.png') -crop 65x58+0+0 +repage (Join-Path $out 'Heart.png')
& magick (Join-Path $out 'Hearts.png') -crop 65x62+0+58 +repage (Join-Path $out 'Burst.png')
