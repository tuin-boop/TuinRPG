$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$out=Join-Path $root 'src/graphics/Equipment'
New-Item -ItemType Directory -Force -Path $out | Out-Null
foreach($slot in @('Boots','Gloves','Helmets')){
 $sheet=Join-Path $out ($slot+'Sheet.png')
 $indices=if($slot -eq 'Gloves'){@(0,1,2,3,5,10)}else{@(0,1,2,3,5,6)}
 for($i=0;$i -lt 6;$i++){
  $col=$indices[$i]%4;$row=[int][Math]::Floor($indices[$i]/4)
  $crop='64x64+'+($col*64)+'+'+($row*64)
  & magick $sheet -crop $crop +repage (Join-Path $out ($slot+($i+1)+'.png'))
  if($LASTEXITCODE -ne 0){throw 'Equipment extraction failed'}
 }
}
