$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$sheet=Join-Path $root 'src/graphics/TuinJohnMerchantSheet.png'
$out=Join-Path $root 'src/graphics/JohnMerchant'
New-Item -ItemType Directory -Force -Path $out | Out-Null
# Doom: front, front-left, left, rear-left, back, rear-right, right, front-right.
# The supplied sheet repeats the right-facing front diagonal. Derive its partner.
# Use the clearly readable rear-left frame and its mirror for a coherent rear pair.
$frames=@(
    @{Crop='64x128+0+0';Flip=$false},
    @{Crop='64x128+64+0';Flip=$true},
    @{Crop='64x128+128+128';Flip=$false},
    @{Crop='64x128+64+128';Flip=$false},
    @{Crop='64x128+0+128';Flip=$false},
    @{Crop='64x128+64+128';Flip=$true},
    @{Crop='64x128+128+0';Flip=$false},
    @{Crop='64x128+64+0';Flip=$false}
)
for($i=0;$i -lt 8;$i++){
    $args=@($sheet,'-crop',$frames[$i].Crop,'+repage')
    if($frames[$i].Flip){$args+='-flop'}
    $args+=Join-Path $out ('A'+($i+1)+'.png')
    & magick @args
    if($LASTEXITCODE -ne 0){throw 'John sprite extraction failed'}
}
