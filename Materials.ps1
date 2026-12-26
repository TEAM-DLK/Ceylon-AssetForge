param([string]$Contact='', [int]$Limit=300)
$ErrorActionPreference='Stop'
[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12
$root=Join-Path $PSScriptRoot 'Assets\CC0'; New-Item -ItemType Directory -Force $root | Out-Null
$ua="CeylonBattleground/6.0 ($Contact; game asset collection)"
function Get-Asset($url,$dest='') {
 $hostName=([uri]$url).Host
 $state=Join-Path $root ($hostName+'.pause')
 if((Test-Path $state) -and ([datetime](Get-Content $state -Raw)) -gt (Get-Date)){throw 'Provider cooldown active'}
 Start-Sleep -Seconds 3
 try { if($dest){if(Test-Path $dest){return}; Invoke-WebRequest -UseBasicParsing -Uri $url -UserAgent $ua -OutFile ($dest+'.part') -TimeoutSec 300; Move-Item ($dest+'.part') $dest -Force } else {Invoke-RestMethod -Uri $url -UserAgent $ua -TimeoutSec 60} }
 catch { $r=$_.Exception.Response; if($r -and [int]$r.StatusCode -in @(403,429,503)){ $until=(Get-Date).AddHours(24); $n=0; $d=[datetimeoffset]::MinValue; $retry=$r.Headers['Retry-After']; if([int]::TryParse($retry,[ref]$n)){if((Get-Date).AddSeconds($n) -gt $until){$until=(Get-Date).AddSeconds($n)}}elseif([datetimeoffset]::TryParse($retry,[ref]$d)){if($d.LocalDateTime -gt $until){$until=$d.LocalDateTime}}; $until.ToString('o') | Set-Content $state }; throw }
}
Write-Host 'Powered by Poly Haven - CC0 assets'
foreach($type in @('textures','models','hdris')) {try {
 $catalog=Get-Asset "https://api.polyhaven.com/assets?type=$type"; $i=0
 foreach($p in $catalog.PSObject.Properties){if($i -ge $Limit){break}; $id=$p.Name; $dir=Join-Path $root "PolyHaven\$type\$id"; New-Item -ItemType Directory -Force $dir | Out-Null; if(Test-Path (Join-Path $dir 'complete.txt')){continue}; $f=Get-Asset "https://api.polyhaven.com/files/$id"; $items=@(); if($type -eq 'hdris'){$items+= $f.hdri.'1k'.hdr}elseif($type -eq 'models'){$items+= $f.gltf.'1k'.gltf}else{foreach($map in $f.PSObject.Properties){$items+= $map.Value.'1k'.jpg; $items+= $map.Value.'1k'.png}}; $saved=0
 foreach($item in $items){if(!$item.url){continue}; $name=[uri]::UnescapeDataString(([uri]$item.url).Segments[-1]); Get-Asset $item.url (Join-Path $dir $name); $saved++; if($item.include){foreach($dep in $item.include.PSObject.Properties){$rel=$dep.Name; if($rel -match '(^[\\/]|\.\.|:)'){continue}; $dest=Join-Path $dir $rel; New-Item -ItemType Directory -Force (Split-Path $dest) | Out-Null; Get-Asset $dep.Value.url $dest}}}; if($saved){"CC0 https://polyhaven.com/a/$id" | Set-Content (Join-Path $dir 'complete.txt'); $i++; Write-Host "$type $i $id"}
 }
}catch{Write-Warning $_.Exception.Message}}
Write-Host 'ambientCG - CC0 materials'
try { $data=Get-Asset "https://ambientcg.com/api/v2/full_json?type=Material&limit=100&include=downloadData"; $i=0; foreach($a in $data.foundAssets){if($i -ge $Limit){break}; $d=$a.downloads.defaultDownloadData; foreach($entry in @($d)){foreach($file in @($entry.downloadFiletype)){foreach($v in @($file.downloads)){if($v.downloadAttribute -eq '1K-JPG' -and $v.downloadLink){$dir=Join-Path $root 'ambientCG'; New-Item -ItemType Directory -Force $dir | Out-Null; Get-Asset $v.downloadLink (Join-Path $dir ($a.assetId+'.zip')); $i++}}}}} }catch{Write-Warning $_.Exception.Message}
